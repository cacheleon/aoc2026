local eqs = {}
for line in io.lines("input.txt") do
	local n, x, y, f
	n, x, y = string.match(line, "^(%u+) is at ([%+%-]?%d+),([%+%-]?%d+)$")
	if n then
		eqs[#eqs + 1] = { kind = "at", n = n, x = tonumber(x), y = tonumber(y) }
	else
		n, x, y, f = string.match(line, "^(%u+) is ([%+%-]%d+),([%+%-]%d+) from (%u+)$")
		if n then
			eqs[#eqs + 1] = { kind = "from", n = n, x = tonumber(x), y = tonumber(y), from = f }
		else
			local a, b
			n, a, b = string.match(line, "^(%u+) is between (%u+) and (%u+)$")
			if n then
				eqs[#eqs + 1] = { kind = "between", n = n, a = a, b = b }
			end
		end
	end
end

local function names(x)
	if x.kind == "at" then
		return { x.n }
	end
	if x.kind == "from" then
		return { x.n, x.from }
	end
	return { x.n, x.a, x.b }
end

-- keep only x connected equations and number columns
local uses = {}
for i, q in ipairs(eqs) do
	for _, nm in ipairs(names(q)) do
		uses[nm] = uses[nm] or {}
		table.insert(uses[nm], i)
	end
end

local ncols, head = 0, 1
local col, picked, my_eqs = {}, {}, {}
local seen, queue = { X = true }, { "X" }
while head <= #queue do
	local nm = queue[head]
	head = head + 1
	ncols = ncols + 1
	col[nm] = ncols

	for _, i in ipairs(uses[nm] or {}) do
		if not picked[i] then
			picked[i] = true
			my_eqs[#my_eqs + 1] = eqs[i]
			for _, o in ipairs(names(eqs[i])) do
				if not seen[o] then
					seen[o] = true
					queue[#queue + 1] = o
				end
			end
		end
	end
end

print(#my_eqs .. " equations, " .. ncols .. " unknowns")

-- matrix time :3
local function build(axis)
	local mat = {}

	for r, q in ipairs(my_eqs) do
		local row = {}

		for c = 1, ncols + 1 do
			row[c] = 0
		end

		if q.kind == "at" then
			row[col[q.n]] = row[col[q.n]] + 1
			row[ncols + 1] = q[axis]
		elseif q.kind == "from" then
			row[col[q.n]] = row[col[q.n]] + 1
			row[col[q.from]] = row[col[q.from]] - 1
			row[ncols + 1] = q[axis]
		else
			row[col[q.n]] = row[col[q.n]] + 2
			row[col[q.a]] = row[col[q.a]] - 1
			row[col[q.b]] = row[col[q.b]] - 1
		end
		mat[r] = row
	end

	return mat
end

-- gaussian elimination

local EPS = 1e-9

local function solve(mat, target)
	local m, n = #mat, ncols
	local pivot_row = {} -- col, row holding its pivot
	local r = 1

	for c = 1, n do
		if r > m then
			break
		end

		local best = r
		for i = r + 1, m do
			if math.abs(mat[i][c]) > math.abs(mat[best][c]) then
				best = i
			end
		end

		if math.abs(mat[best][c]) > EPS then
			mat[r], mat[best] = mat[best], mat[r]

			--scale pivot row
			local p = mat[r][c]
			for j = c, n + 1 do
				mat[r][j] = mat[r][j] / p
			end

			for i = 1, m do
				if i ~= r then
					local f = mat[i][c]
					if math.abs(f) > EPS then
						for j = c, n + 1 do
							mat[i][j] = mat[i][j] - f * mat[r][j]
						end
					end
				end
			end

			pivot_row[c] = r
			r = r + 1
		end
	end

	local t = col[target]
	local pr = pivot_row[t]

	return mat[pr][n + 1]
end

local x = solve(build("x"), "X")
local y = solve(build("y"), "X")
print(math.floor(x + 0.5) .. "," .. math.floor(y + 0.5))
