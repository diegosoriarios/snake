local grid  = require("grid")
local snake = require("snake")

local enemies = {}

enemies.list = {}

local ENEMY_INTERVAL = 0.6

function enemies.init()
    enemies.list = {
        { x=10, y=7, dx=0, dy=-1, timer=0 },  -- patrols vertically
        { x=16, y=3, dx=1, dy=0,  timer=0 },  -- patrols horizontally
    }
end

local function tryMove(e)
    local nx = e.x + e.dx
    local ny = e.y + e.dy
    -- Bounce off walls
    if not (require("map").isWalkable(nx, ny)) then
        e.dx, e.dy = -e.dx, -e.dy
        nx = e.x + e.dx
        ny = e.y + e.dy
    end
    e.x = nx
    e.y = ny
end

function enemies.update(dt)
    for _, e in ipairs(enemies.list) do
        e.timer = e.timer + dt
        if e.timer >= ENEMY_INTERVAL then
            e.timer = 0
            tryMove(e)

            -- Check collision with snake segments
            for i, seg in ipairs(snake.segments) do
                if seg.x == e.x and seg.y == e.y then
                    snake.cutAt(i)
                    break
                end
            end
        end
    end
end

function enemies.draw()
    local s = grid.TILE
    for _, e in ipairs(enemies.list) do
        local px = (e.x-1)*s
        local py = (e.y-1)*s
        love.graphics.setColor(0.9, 0.2, 0.2)
        love.graphics.rectangle("fill", px+4, py+4, s-8, s-8)
        love.graphics.setColor(1, 0.6, 0)
        love.graphics.print("!", px+12, py+7)
    end
end

return enemies
