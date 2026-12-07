local instr = {}

for line in io.lines("input.txt") do
	local name_, x_, y_, from_
	name_, x_, y_ = string.match(line, "^(%u+) is at ([%+%-]?%d+),([%+%-]?%d+)$")
	if name_ ~= nil then
		instr[name_] = { kind = "is", x = tonumber(x_), y = tonumber(y_) }
	else
		name_, x_, y_, from_ = string.match(line, "^(%u+) is ([%+%-]%d+),([%+%-]%d+) from (%u+)$")
		if name_ ~= nil then
			instr[name_] = { kind = "is_from", x = tonumber(x_), y = tonumber(y_), from = from_ }
		else
			name_, x_, y_ = string.match(line, "^(%u+) is between (%u+) and (%u+)$")
			if name_ ~= nil then
				instr[name_] = { kind = "is_between", a = x_, b = y_ }
			end
		end
	end
end

local cache = {}

local function where(name)
	if cache[name] then
		return cache[name].x, cache[name].y
	end

	local r = instr[name]
	local x, y

	if r.kind == "is" then
		x = r.x
		y = r.y
	elseif r.kind == "is_from" then
		local fx, fy = where(r.from)
		x = fx + r.x
		y = fy + r.y
	else
		local x1, y1 = where(r.a)
		local x2, y2 = where(r.b)
		x = (x1 + x2) // 2
		y = (y1 + y2) // 2
	end

	cache[name] = { x = x, y = y }
	return x, y
end

local x, y = where("SHOVEL")
print(x .. "," .. y)
