local grid = require("grid")
local map = {}

-- Tile types
-- 0 = floor
-- 1 = wall
-- 2 = pit
-- 3 = door (locked)
-- 4 = door (open)
-- 5 = goal

-- Tutorial map: 20 wide x 15 tall
map.width  = 20
map.height = 15

map.tiles = {
--   1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 1
    {1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1}, -- 2
    {1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1}, -- 3
    {1, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1}, -- 4  door at col 7
    {1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1}, -- 5
    {1, 0, 0, 0, 0, 0, 1, 2, 2, 2, 2, 2, 1, 0, 0, 0, 0, 0, 0, 1}, -- 6  pit row
    {1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1}, -- 7
    {1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 1}, -- 8
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 9
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 10
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 11
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 12
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 13
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 14
    {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}, -- 15
}

-- Door position (col 7, row 4 → 0-indexed: x=6, y=3)
map.doorX = 6
map.doorY = 3
map.doorOpen = false

-- Goal position
map.goalX = 18
map.goalY = 3

function map.getTile(tx, ty)
    if ty < 1 or ty > map.height or tx < 1 or tx > map.width then
        return 1 -- treat out of bounds as wall
    end
    return map.tiles[ty][tx]
end

function map.setTile(tx, ty, val)
    if ty >= 1 and ty <= map.height and tx >= 1 and tx <= map.width then
        map.tiles[ty][tx] = val
    end
end

function map.isWalkable(tx, ty)
    local t = map.getTile(tx, ty)
    return t == 0 or t == 4 or t == 5
end

function map.isPit(tx, ty)
    return map.getTile(tx, ty) == 2
end

function map.isDoor(tx, ty)
    return map.getTile(tx, ty) == 3
end

function map.isGoal(tx, ty)
    return map.getTile(tx, ty) == 5
end

function map.openDoor()
    map.doorOpen = true
    map.setTile(map.doorX + 1, map.doorY + 1, 4) -- +1 because lua tables are 1-indexed
end

function map.draw()
    for ty = 1, map.height do
        for tx = 1, map.width do
            local tile = map.tiles[ty][tx]
            local px, py = (tx-1) * grid.TILE, (ty-1) * grid.TILE
            local s = grid.TILE

            if tile == 1 then
                love.graphics.setColor(0.25, 0.25, 0.3)
                love.graphics.rectangle("fill", px, py, s, s)
            elseif tile == 0 then
                love.graphics.setColor(0.15, 0.15, 0.18)
                love.graphics.rectangle("fill", px, py, s, s)
            elseif tile == 2 then
                love.graphics.setColor(0.05, 0.05, 0.1)
                love.graphics.rectangle("fill", px, py, s, s)
                love.graphics.setColor(0.1, 0.1, 0.2)
                love.graphics.rectangle("line", px+2, py+2, s-4, s-4)
            elseif tile == 3 then
                love.graphics.setColor(0.7, 0.4, 0.1)
                love.graphics.rectangle("fill", px, py, s, s)
                love.graphics.setColor(1, 0.8, 0.2)
                love.graphics.rectangle("line", px+4, py+4, s-8, s-8)
            elseif tile == 4 then
                love.graphics.setColor(0.15, 0.15, 0.18)
                love.graphics.rectangle("fill", px, py, s, s)
            elseif tile == 5 then
                love.graphics.setColor(0.1, 0.6, 0.3)
                love.graphics.rectangle("fill", px, py, s, s)
                love.graphics.setColor(0.3, 1, 0.5)
                love.graphics.rectangle("line", px+4, py+4, s-8, s-8)
            end
        end
    end
end

return map
