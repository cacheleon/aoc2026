package main

import (
	"fmt"
	"os"
	"bufio"
	"strings"
	"strconv"
)

func main() {
	f, _ := os.Open("input.txt")
	adj := map[int]map[int]bool{}

	add := func(a, b int) {
		if adj[a] == nil {
			adj[a] = map[int]bool{}
		}
		adj[a][b] = true
	}

	sc := bufio.NewScanner(f)
	for sc.Scan() {
		line := sc.Text()
		line = strings.TrimSpace(line)

		if line == "" {
			continue
		}

		id, rest, _ := strings.Cut(line, "-")
		con := strings.Split(rest, ",")

		for _, s := range con {
			b, _ := strconv.Atoi(s)
			a, _ := strconv.Atoi(id)
			add(a, b)
			add(b, a)
		}
	}

	alive := map[int]bool{}
	for v := range adj {
		alive[v] = true
	}

	for len(alive) > 1 {
		var edge []int

		for v := range alive {
			deg := 0

			for u := range adj[v] {
				if alive[u] {
					deg++
				}
			}

			if deg < 4 {
				edge = append(edge, v)
			}
		}

		for _, v := range edge {
			delete(alive, v)
		}
	}

	fmt.Println(alive)
}
