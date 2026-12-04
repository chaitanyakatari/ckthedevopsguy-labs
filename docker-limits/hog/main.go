// hog: a tiny load generator for the limits lab.
//   hog mem N    allocate N MiB, 10 MiB at a time (every page written), print the total, then wait
//   hog cpu N    do N million loop iterations on one core, print how long it took
//   hog spin S   spin on one core for S seconds, print how many million iterations it managed
package main

import (
	"fmt"
	"os"
	"strconv"
	"time"
)

var sink uint64

func work(n uint64) {
	x := sink
	for i := uint64(0); i < n; i++ {
		x = x*6364136223846793005 + 1442695040888963407
	}
	sink = x
}

func main() {
	if len(os.Args) != 3 {
		fmt.Println("usage: hog mem|cpu|spin N")
		os.Exit(2)
	}
	n, err := strconv.Atoi(os.Args[2])
	if err != nil || n <= 0 {
		fmt.Println("hog: N must be a positive number")
		os.Exit(2)
	}
	switch os.Args[1] {
	case "mem":
		var keep [][]byte
		for total := 10; total <= n; total += 10 {
			b := make([]byte, 10<<20)
			for i := 0; i < len(b); i += 4096 {
				b[i] = 1
			}
			keep = append(keep, b)
			fmt.Printf("hog: allocated %d MiB\n", total)
			time.Sleep(200 * time.Millisecond)
		}
		fmt.Println("hog: holding it")
		for {
			time.Sleep(time.Hour)
			_ = keep
		}
	case "cpu":
		start := time.Now()
		work(uint64(n) * 1000000)
		fmt.Printf("hog: %d million loops in %.1f s\n", n, time.Since(start).Seconds())
	case "spin":
		end := time.Now().Add(time.Duration(n) * time.Second)
		m := 0
		for time.Now().Before(end) {
			work(1000000)
			m++
		}
		fmt.Printf("hog: %d million loops in %d s\n", m, n)
	default:
		fmt.Println("usage: hog mem|cpu|spin N")
		os.Exit(2)
	}
}
