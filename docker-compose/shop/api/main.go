package main

import (
	"bufio"
	"fmt"
	"log"
	"net"
	"net/http"
	"os"
	"os/signal"
	"strings"
	"syscall"
	"time"
)

const version = "1"

func incr(addr string) (string, error) {
	c, err := net.DialTimeout("tcp", addr, 2*time.Second)
	if err != nil {
		return "", err
	}
	defer c.Close()
	c.SetDeadline(time.Now().Add(2 * time.Second))
	fmt.Fprint(c, "INCR hits\r\n")
	line, err := bufio.NewReader(c).ReadString('\n')
	if err != nil {
		return "", err
	}
	return strings.TrimPrefix(strings.TrimSpace(line), ":"), nil
}

func main() {
	log.SetFlags(0)
	addr := os.Getenv("REDIS_HOST") + ":6379"
	env := os.Getenv("APP_ENV")
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		hits, err := incr(addr)
		if err != nil {
			log.Printf("redis error: %v", err)
			w.WriteHeader(http.StatusInternalServerError)
			fmt.Fprintf(w, "{\"error\":%q}\n", err.Error())
			return
		}
		log.Printf("GET %s hits=%s", r.URL.Path, hits)
		fmt.Fprintf(w, "{\"service\":\"api\",\"version\":%q,\"env\":%q,\"hits\":%s}\n",
			version, env, hits)
	})
	go func() {
		s := make(chan os.Signal, 1)
		signal.Notify(s, syscall.SIGTERM, syscall.SIGINT)
		<-s
		os.Exit(0)
	}()
	log.Printf("listening on :8080, redis at %s", addr)
	log.Fatal(http.ListenAndServe(":8080", nil))
}
