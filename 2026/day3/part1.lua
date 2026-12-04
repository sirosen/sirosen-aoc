#!/usr/bin/env lua

grid = {}

hash_byte = string.byte("#", 1)

-- remember, everything is 1-indexed...
row = 1
for line in io.lines() do
  grid[row] = {}
  for col = 1, #line do
    grid[row][col] = line:byte(col)
  end
  row = row + 1
end

squares = 0
for rowA = 1, #grid do
  for colA = 1, (#grid[rowA] - 1) do
    if grid[rowA][colA] == hash_byte then
      for colB = colA + 1, #grid[rowA] do
        if grid[rowA][colB] == hash_byte then
          side_length = colB - colA

          rowB = rowA + side_length
          if rowB <= #grid then
            if (grid[rowB][colA] == hash_byte) and (grid[rowB][colB] == hash_byte) then
              print(string.format('found a square across: (%i, %i), (%i, %i)', rowA, colA, rowB, colB))
              squares = squares + 1
            end
          end
        end
      end
    end
  end
end

print('---')
print('found ' .. squares .. ' squares')
