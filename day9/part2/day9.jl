const shapes = Dict('|' => (1, 3), '-' => (2, 4), 'F' => (3, 2), '7' => (3, 4), 'L' => (1, 2), 'J' => (1, 4))
const cost = Dict((1, 3) => 2, (2, 4) => 3, (2, 3) => 5, (3, 4) => 7, (1, 2) => 11, (1, 4) => 13)

function root(p, x)
  while p[x] != x
    p[x] = p[p[x]]
    x = p[x]
  end
  x
end

function solve(g)
  H, W = size(g)
  N = H * W
  rc(i) = ((i - 1) ÷ W + 1, (i - 1) % W + 1)

  # ed[d, i] = edge id, 0 if border, dirs: up right down left
  ed = zeros(Int, 4, N)
  ends = Tuple{Int,Int}[]
  for r in 1:H, c in 1:W
    i = (r - 1) * W + c
    if c < W
      push!(ends, (i, i + 1))
      ed[2, i] = ed[4, i+1] = length(ends)
    end
    if r < H
      push!(ends, (i, i + W))
      ed[3, i] = ed[1, i+W] = length(ends)
    end
  end
  E = length(ends)
  tiles = [i for i in 1:N if g[rc(i)...] != '#']
  n = length(tiles)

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

  function step!(st)
    while true
      ch = false
      for i in tiles
        on = off = 0
        for d in 1:4
          v = ed[d, i] == 0 ? -1 : st[ed[d, i]]
          v == 1 && (on += 1)
          v == -1 && (off += 1)
        end
        (on > 2 || off > 2) && return false
        on == 2 || off == 2 || continue
        for d in 1:4
          e = ed[d, i]
          if e != 0 && st[e] == 0
            st[e] = on == 2 ? -1 : 1
            ch = true
          end
        end
      end

      p = collect(1:N); sz = ones(Int, N)
      for e in 1:E
        st[e] == 1 || continue
        a, b = root(p, ends[e][1]), root(p, ends[e][2])
        if a == b
          sz[a] == n || return false
        else
          p[a] = b; sz[b] += sz[a]
        end
      end
      for e in 1:E
        st[e] == 0 || continue
        a = root(p, ends[e][1])
        if a == root(p, ends[e][2]) && sz[a] != n
          st[e] = -1
          ch = true
        end
      end
      ch || return true
    end
  end

  function go(st)
    step!(st) || return nothing
    e = findfirst(==(0), st)
    e === nothing && return st
    for v in (1, -1)
      s = copy(st); s[e] = v
      r = go(s)
      r === nothing || return r
    end
    nothing
  end

  res = go(st)
  ans = 0
  for i in tiles
    r, c = rc(i)
    on = [d for d in 1:4 if ed[d, i] != 0 && res[ed[d, i]] == 1]
    ans += cost[(on[1], on[2])] * (r + 1000 * (c - 1))
  end
  ans
end

lines = filter(!isempty, strip.(readlines(isempty(ARGS) ? "input.txt" : ARGS[1])))
println(solve(permutedims(reduce(hcat, collect.(lines)))))
