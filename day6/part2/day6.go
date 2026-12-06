package main

import (
	"fmt"
	"os"
	"math"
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

	var corners []int
	for v, nb := range adj {
		if len(nb) == 2 {
			corners = append(corners, v)
		}
	}
	
	bfs := func(start int) map[int]int {
		dist := map[int]int{start: 0}
		queue := []int{start}
		for len(queue) > 0 {
			x := queue[0]
			queue = queue[1:]

			for u := range adj[x] {
				if _, ok := dist[u]; !ok {
					dist[u] = dist[x] + 1
					queue = append(queue, u)
				}
			}
		}
		return dist
	}

	n := int(math.Round(math.Sqrt(float64(len(adj)))))

	d1 := bfs(corners[0])
	other := -1
	for _, k := range corners {
		if d1[k] == n-1 {
			other = k
			break
		}
	}

	d2 := bfs(other)

	pos := func(v int) (int, int) {
		row := (d1[v] + d2[v] - (n - 1)) / 2
		col := (d1[v] - d2[v] + (n - 1)) / 2
		return row, col
	}

	// real coordinates
	p1x, p1y := 47, 30
	p2x, p2y := 29, 59
	p3x, p3y := 56, 35
	target := 2026

	r1, c1 := pos(1)
	r2, c2 := pos(2)
	r3, c3 := pos(3)

	// p2 - p1 = a * u + b * v, p3 - p1 = c * u + d * v
	a, b := r2 - r1, c2 - c1
	c, d := r3 - r1, c3 - c1
	det := a * d - b * c

	e2x, e2y := p2x - p1x, p2y - p1y
	e3x, e3y := p3x - p1x, p3y - p1y

	ux := (d * e2x - b * e3x) / det
	uy := (d * e2y - b * e3y) / det
	vx := (a * e3x - c * e2x) / det
	vy := (a * e3y - c * e2y) / det

	rt, ct := pos(target)
	x := p1x + (rt - r1) * ux + (ct - c1) * vx
	y := p1y + (rt - r1) * uy + (ct - c1) * vy

	fmt.Printf("%d,%d\n", x, y)
}
