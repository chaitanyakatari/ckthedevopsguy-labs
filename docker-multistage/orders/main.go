package main

import (
	"fmt"
	"net/http"
)

func main() {
	http.HandleFunc("/orders", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintln(w, `[{"id":1,"item":"keyboard"},{"id":2,"item":"monitor"}]`)
	})
	fmt.Println("orders-api listening on :8080")
	http.ListenAndServe(":8080", nil)
}
