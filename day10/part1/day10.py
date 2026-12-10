import sys
from functools import cache
from collections import deque
from itertools import permutations
from math import prod

INF = 10**9 + 7
dirs = ((1, 0), (-1, 0), (0, 1), (0, -1))

def bfs(g, start):
    dist = {start: 0}
    q = deque([start])
    while q:
        r, c = q.popleft()
        for dr, dc in dirs:
            next = (r + dr, c + dc)
            if 0 <= next[0] < len(g) and 0 <= next[1] < len(g[next[0]]) and g[next[0]][next[1]] != '#' and next not in dist:
                dist[next] = dist[(r, c)] + 1
                q.append(next)
    return dist

def solve(region):
    g = region.splitlines()
    robots = [(r, c) for r, l in enumerate(g) for c, ch in enumerate(l) if ch == '@']
    shelters = [(r, c) for r, l in enumerate(g) for c, ch in enumerate(l) if ch == 'S']
    cost = [[bfs(g, rb).get(s, INF) for s in shelters] for rb in robots]

    @cache
    def best(i, used):
        if i == len(robots):
            return 0
        return min(cost[i][s] + best(i + 1, used | 1 << s)
               for s in range(len(shelters)) if not used >> s & 1)

    return best(0, 0)

text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
answers = [solve(r) for r in text.strip().split("\n\n")]
print(answers)
print(prod(answers))
