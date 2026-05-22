local items = require("items")
local snake = require("snake")

local ui = {}

function ui.draw()
    local sw = love.graphics.getWidth()

    -- Background bar at bottom
    love.graphics.setColor(0, 0, 0, 0.7)
    love.graphics.rectangle("fill", 0, love.graphics.getHeight()-48, sw, 48)

    -- Body strip (segment order left to right)
    local segSize = 24
    local startX  = 8
    local stripY  = love.graphics.getHeight() - 40

    love.graphics.setColor(1, 1, 1)
    love.graphics.print("BODY:", startX, stripY + 4)
    startX = startX + 48

    for i, seg in ipairs(snake.segments) do
        local def = seg.itype and items.TYPES[seg.itype]
        if def then
            love.graphics.setColor(def.color)
        else
            love.graphics.setColor(0.2, 0.6, 0.3)
        end
        love.graphics.rectangle("fill", startX + (i-1)*(segSize+2), stripY, segSize, segSize)
        if def then
            love.graphics.setColor(0,0,0)
            love.graphics.print(def.label, startX + (i-1)*(segSize+2)+7, stripY+5)
        end
    end

    -- Keys
    love.graphics.setColor(1, 0.9, 0.1)
    love.graphics.print("Keys: " .. snake.keys, sw - 120, stripY + 4)

    -- Length
    love.graphics.setColor(0.7, 1, 0.7)
    love.graphics.print("Len: " .. snake.length(), sw - 220, stripY + 4)

    -- Message
    if snake.message ~= "" then
        love.graphics.setColor(1, 1, 0.3)
        love.graphics.print(snake.message, sw/2 - 60, love.graphics.getHeight() - 80)
    end

    -- Objective hint
    love.graphics.setColor(0.7, 0.7, 1)
    local obj = "Find the key and unlock the door!"
    if snake.keys > 0 then obj = "Key in hand — reach the door!" end
    if map and map.doorOpen then obj = "Door open — reach the goal!" end
    love.graphics.print(obj, 8, 8)
end

return ui
