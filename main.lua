local map     = require("map")
local items   = require("items")
local snake   = require("snake")
local enemies = require("enemies")
local ui      = require("ui")

local gameState = "playing"  -- "playing", "dead", "won"

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    items.initLevel()
    snake.init()
    enemies.init()
    -- Place goal tile
    map.setTile(map.goalX, map.goalY, 5)
end

function love.update(dt)
    if gameState == "playing" then
        snake.update(dt)
        enemies.update(dt)

        if not snake.alive then
            gameState = "dead"
        elseif snake.won then
            gameState = "won"
        end
    end
end

function love.keypressed(key)
    if gameState == "playing" then
        if key == "up"    or key == "w" then snake.setDir(0, -1) end
        if key == "down"  or key == "s" then snake.setDir(0,  1) end
        if key == "left"  or key == "a" then snake.setDir(-1, 0) end
        if key == "right" or key == "d" then snake.setDir(1,  0) end
        if key == "q" then
            -- Drop tail item
            local tail = snake.segments[#snake.segments]
            if tail and tail.itype then
                items.dropAt(tail.x, tail.y, tail.itype)
                if tail.itype == "key" then snake.keys = math.max(0, snake.keys-1) end
                if tail.itype == "armor" then snake.hasArmor = false end
                table.remove(snake.segments)
                snake.showMessage("Dropped " .. tail.itype)
            end
        end
    end

    if key == "r" then
        gameState = "playing"
        map.doorOpen = false
        map.setTile(map.doorX+1, map.doorY+1, 3)
        items.initLevel()
        snake.init()
        enemies.init()
        map.setTile(map.goalX, map.goalY, 5)
    end

    if key == "escape" then love.event.quit() end
end

function love.draw()
    love.graphics.clear(0.08, 0.08, 0.1)

    map.draw()
    items.draw()
    enemies.draw()
    snake.draw()
    ui.draw()

    if gameState == "dead" then
        love.graphics.setColor(0,0,0,0.6)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
        love.graphics.setColor(1, 0.3, 0.3)
        love.graphics.print("YOU DIED\nPress R to restart", 240, 180)
    elseif gameState == "won" then
        love.graphics.setColor(0,0,0,0.6)
        love.graphics.rectangle("fill", 0, 0, love.graphics.getWidth(), love.graphics.getHeight())
        love.graphics.setColor(0.3, 1, 0.5)
        love.graphics.print("YOU WIN!\nPress R to play again", 230, 180)
    end
end
