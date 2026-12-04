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
for rowA = 1, #grid - 1 do
  for colA = 1, (#grid[rowA] - 1) do
    if (grid[rowA][colA] == hash_byte) then
      -- corner1 = rowA, colA
      -- now find all of the valid "Knight Moves" (LxW) from rowA, colA
      -- such that moving LxW 4 times completes an in-bounds circuit on the grid
      for moveL = 1, #grid - colA do
        for moveW = 0, #grid - rowA do
          if moveL + moveW <= #grid then
            -- move right L, down W
            colB = colA + moveL
            rowB = rowA + moveW
            -- move down L, left W
            rowC = rowB + moveL
            colC = colB - moveW
            -- move left L, up W
            colD = colC - moveL
            rowD = rowC - moveW

            if (grid[rowB] ~= nil and grid[rowB][colB] == hash_byte)
                and (grid[rowC] ~= nil and grid[rowC][colC] == hash_byte)
                and (grid[rowD] ~= nil and grid[rowD][colD] == hash_byte) then
              print(string.format('found a square across: (%i, %i), (%i, %i), (%i, %i), (%i, %i)', rowA, colA, rowB, colB, rowC, colC, rowD, colD))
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
