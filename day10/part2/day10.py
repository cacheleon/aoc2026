import sys
import heapq
from collections import deque
from math import prod

dirs = ((-1, 0), (1, 0), (0, -1), (0, 1))

def maze(g, start):
  idx = {start: 0}
  cells = [start]
  q = deque([start])
  while q:
    r, c = q.popleft()
    for dr, dc in dirs:
      n = (r + dr, c + dc)
      if g[n[0]][n[1]] != '#' and n not in idx:
        idx[n] = len(cells)
        cells.append(n)
        q.append(n)

  nxt = [[idx.get((r + dr, c + dc), i) for i, (r, c) in enumerate(cells)] for dr, dc in dirs]

  goal = next(i for i, (r, c) in enumerate(cells) if g[r][c] == 'S')
  dist = [-1] * len(cells)
  dist[goal] = 0
  q = deque([goal])
  while q:
    x = q.popleft()
    for d in range(4):
      y = nxt[d][x]
      if dist[y] == -1:
        dist[y] = dist[x] + 1
        q.append(y)
  return nxt, dist

def solve(region):
  g = region.splitlines()
  robots = [(r, c) for r, l in enumerate(g) for c, ch in enumerate(l) if ch == '@']
  mazes = [maze(g, rb) for rb in robots]
  k = len(mazes)

  def h(s):
    return max(mazes[i][1][s[i]] for i in range(k))

  start = (0,) * k
  best = {start: 0}
  pq = [(h(start), 0, start)]
  while pq:
    f, steps, s = heapq.heappop(pq)
    if steps > best[s]:
      continue
    if f == steps:
      return steps
    for d in range(4):
      n = tuple(mazes[i][0][d][s[i]] for i in range(k))
      if steps + 1 < best.get(n, 1 << 60):
        best[n] = steps + 1
        heapq.heappush(pq, (steps + 1 + h(n), steps + 1, n))

text = open(sys.argv[1] if len(sys.argv) > 1 else "input.txt").read()
answers = [solve(r) for r in text.strip().split("\n\n")]
print(answers)
print(prod(answers))
