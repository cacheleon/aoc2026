lines = STDIN.readlines(chomp: true)
grid = lines.map(&:chars)

ans = 0

grid.each_with_index do |row, i|
  row.each_with_index do |col, j|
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
  end
end

puts ans
