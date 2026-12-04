package main

import (
	"bufio"
	"bytes"
	"encoding/binary"
	"errors"
	"io"
	"log"
	"net"
	"os"
	"os/signal"
	"syscall"
	"time"
)

func send(c net.Conn, t byte, body []byte) {
	m := []byte{}
	if t != 0 {
		m = append(m, t)
	}
	m = binary.BigEndian.AppendUint32(m, uint32(4+len(body)))
	c.Write(append(m, body...))
}

func query(addr, sql string) (string, error) {
	c, err := net.DialTimeout("tcp", addr, 2*time.Second)
	if err != nil {
		return "", err
	}
	defer c.Close()
	c.SetDeadline(time.Now().Add(3 * time.Second))
	start := binary.BigEndian.AppendUint32(nil, 196608)
	send(c, 0, append(start, "user\x00postgres\x00database\x00postgres\x00\x00"...))
	r := bufio.NewReader(c)
	asked, val := false, ""
	for {
		t, err := r.ReadByte()
		if err != nil {
			return "", err
		}
		var n uint32
		if err := binary.Read(r, binary.BigEndian, &n); err != nil {
			return "", err
		}
		body := make([]byte, n-4)
		if _, err := io.ReadFull(r, body); err != nil {
			return "", err
		}
		switch t {
		case 'R':
			if binary.BigEndian.Uint32(body[:4]) != 0 {
				return "", errors.New("only trust auth is supported")
			}
		case 'E':
			for _, f := range bytes.Split(body, []byte{0}) {
				if len(f) > 1 && f[0] == 'M' {
					return "", errors.New(string(f[1:]))
				}
			}
			return "", errors.New("server error")
		case 'D':
			l := binary.BigEndian.Uint32(body[2:6])
			val = string(body[6 : 6+l])
		case 'Z':
			if asked {
				return val, nil
			}
			send(c, 'Q', append([]byte(sql), 0))
			asked = true
		}
	}
}

func main() {
	log.SetFlags(0)
	addr := os.Getenv("DB_ADDR")
	v, err := query(addr, "show server_version")
	if len(os.Args) > 1 && os.Args[1] == "-check" {
		if err != nil {
			log.Fatalf("db not reachable: %v", err)
		}
		log.Printf("db ok")
		return
	}
	log.Printf("api: connecting to %s", addr)
	if err != nil {
		log.Printf("api: failed: %v", err)
		log.Fatalf("api: exiting, code 1")
	}
	log.Printf("api: connected, postgres %s", v)
	s := make(chan os.Signal, 1)
	signal.Notify(s, syscall.SIGTERM, syscall.SIGINT)
	<-s
	log.Printf("api: stopping")
}
