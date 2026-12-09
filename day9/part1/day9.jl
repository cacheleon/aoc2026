const shapes = Dict('|' => (1, 3), '-' => (2, 4), 'F' => (3, 2), '7' => (3, 4), 'L' => (1, 2), 'J' => (1, 4))
const cost = Dict((1, 3) => 2, (2, 4) => 3, (2, 3) => 5, (3, 4) => 7, (1, 2) => 11, (1, 4) => 13)

function solve(g)
  H, W = size(g)
  N = H * W
  rc(i) = ((i - 1) ÷ W + 1, (i - 1) % W + 1)

  # ed[d, i] = edge id, 0 if border, dirs: up right down left
  ed = zeros(Int, 4, N)
  E = 0
  for r in 1:H, c in 1:W
    i = (r - 1) * W + c
    if c < W
      E += 1
      ed[2, i] = ed[4, i+1] = E
    end
    if r < H
      E += 1
      ed[3, i] = ed[1, i+W] = E
    end
  end
  tiles = [i for i in 1:N if g[rc(i)...] != '#']

  st = zeros(Int8, E)   # 0 unknown, 1 on, -1 off
  for i in 1:N
    t = g[rc(i)...]
    t == '.' && continue
    for d in 1:4
      e = ed[d, i]
      e == 0 && continue
      st[e] == 0 && (st[e] = haskey(shapes, t) && d in shapes[t] ? 1 : -1)
    end
  end

  ch = true
  while ch
    ch = false
    for i in tiles
      on = off = 0
      for d in 1:4
        v = ed[d, i] == 0 ? -1 : st[ed[d, i]]
        v == 1 && (on += 1)
        v == -1 && (off += 1)
      end
      on == 2 || off == 2 || continue
      for d in 1:4
        e = ed[d, i]
        if e != 0 && st[e] == 0
          st[e] = on == 2 ? -1 : 1
          ch = true
        end
      end
    end
  end

  ans = 0
  for i in tiles
    r, c = rc(i)
    on = [d for d in 1:4 if ed[d, i] != 0 && st[ed[d, i]] == 1]
    length(on) == 2 || continue
    ans += cost[(on[1], on[2])] * (r + 1000 * (c - 1))
  end
  ans
end

lines = filter(!isempty, strip.(readlines(isempty(ARGS) ? "input.txt" : ARGS[1])))
println(solve(permutedims(reduce(hcat, collect.(lines)))))
