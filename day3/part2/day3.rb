lines = STDIN.readlines(chomp: true)
grid = lines.map(&:chars)

ans = 0

def hashAt(grid, r, c)
  r >= 0 && c >= 0 && grid.dig(r, c) == "#"
end

grid.each_with_index do |row, i|
  row.each_with_index do |col, j|
    if col == "#" # col is top left corner of square always so we just find any "top right" and rest is ez
      (i...grid.length).each do |k|
        (j + 1...row.length).each do |l|
          if grid[k][l] == "#"
            difx = k - i
            dify = l - j

            if hashAt(grid, i + dify, j - difx) && hashAt(grid, i + dify + difx, j + dify - difx) # normal dig can wrap around
              ans += 1
            end
          end
        end
      end
    end
=begin
    if col == "#"
      (j + 1...row.length).each do |k|
        ahead = row[k]
        if ahead == "#"
          dif = k - j
          if grid.dig(i + dif, j) == "#" && grid.dig(i + dif, k) == "#"
            ans += 1
          end 
        end
      end
    end
=end
  end
end

puts ans

