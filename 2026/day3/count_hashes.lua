#!/usr/bin/env lua

-- initial test script to get a feel for things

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

count = 0
for row = 1, #grid do
  for col = 1, #grid[row] do
    if grid[row][col] == hash_byte then
      count = count + 1
    end
  end
end

print('found ' .. count .. ' hashes')
