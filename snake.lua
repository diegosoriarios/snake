local grid  = require("grid")
local map   = require("map")
local items = require("items")

local snake = {}

local MOVE_INTERVAL = 0.18  -- seconds per step

snake.segments   = {}   -- list of {x, y, itype} (itype=nil for plain body)
snake.dir        = {x=1, y=0}
snake.nextDir    = {x=1, y=0}
snake.timer      = 0
snake.alive      = true
snake.won        = false
snake.keys       = 0
snake.hasArmor   = false  -- true if any armor segment exists
snake.flashTimer = 0      -- for hit flash effect
snake.message    = ""
snake.msgTimer   = 0

function snake.init()
    snake.segments = {
        {x=2, y=4, itype=nil},
        {x=1, y=4, itype=nil},
    }
    snake.dir      = {x=1, y=0}
    snake.nextDir  = {x=1, y=0}
    snake.timer    = 0
    snake.alive    = true
    snake.won      = false
    snake.keys     = 0
    snake.hasArmor = false
    snake.flashTimer = 0
    snake.message  = ""
    snake.msgTimer = 0
end

function snake.setDir(dx, dy)
    -- Prevent reversing
    if dx == -snake.dir.x and dy == -snake.dir.y then return end
    snake.nextDir = {x=dx, y=dy}
end

function snake.getHead()
    return snake.segments[1]
end

function snake.length()
    return #snake.segments
end

-- Count how many pit tiles the snake currently covers
local function pitCoverage(newHead)
    local count = 0
    -- Check new head position
    if map.isPit(newHead.x, newHead.y) then count = count + 1 end
    -- Check existing segments (excluding tail which will move)
    for i = 1, #snake.segments - 1 do
        if map.isPit(snake.segments[i].x, snake.segments[i].y) then
            count = count + 1
        end
    end
    return count
end

function snake.update(dt)
    if not snake.alive or snake.won then return end

    -- Message timer
    if snake.msgTimer > 0 then
        snake.msgTimer = snake.msgTimer - dt
        if snake.msgTimer <= 0 then snake.message = "" end
    end

    snake.flashTimer = math.max(0, snake.flashTimer - dt)

    snake.timer = snake.timer + dt
    if snake.timer < MOVE_INTERVAL then return end
    snake.timer = 0

    snake.dir = snake.nextDir

    local head = snake.getHead()
    local nx = head.x + snake.dir.x
    local ny = head.y + snake.dir.y

    -- Wall collision
    if not map.isWalkable(nx, ny) then
        -- Check if it's a locked door
        if map.isDoor(nx, ny) then
            if snake.keys > 0 then
                snake.keys = snake.keys - 1
                map.openDoor()
                snake.showMessage("Door unlocked!")
            else
                snake.showMessage("Need a key!")
            end
        end
        return
    end

    -- Pit logic: check if snake is long enough to bridge
    local newHead = {x=nx, y=ny, itype=nil}
    if map.isPit(nx, ny) then
        local covered = pitCoverage(newHead)
        -- Count total pit tiles in the crossing path
        -- Simple rule: snake must be longer than the number of pit tiles it would cover
        if snake.length() < covered + 2 then
            snake.showMessage("Too short to cross!")
            return
        end
    end

    -- Move: add new head
    table.insert(snake.segments, 1, newHead)

    -- Check pickup at new head position
    local picked = items.checkPickup(nx, ny)
    if picked == nil then
        picked = items.checkDropped(nx, ny)
    end

    if picked then
        -- Grow: don't remove tail
        snake.segments[1].itype = picked
        if picked == "key" then
            snake.keys = snake.keys + 1
            snake.showMessage("Got a key!")
        elseif picked == "armor" then
            snake.hasArmor = true
            snake.showMessage("Armor equipped!")
        else
            snake.showMessage("+" .. picked)
        end
    else
        -- Normal move: remove tail
        table.remove(snake.segments)
    end

    -- Goal check
    if map.isGoal(nx, ny) then
        snake.won = true
    end
end

function snake.showMessage(msg)
    snake.message = msg
    snake.msgTimer = 2.0
end

-- Called when an enemy hits segment index i
function snake.cutAt(index)
    if index <= 1 then
        -- Head hit = death
        snake.alive = false
        return
    end

    -- Check armor
    if snake.hasArmor then
        -- Find and remove one armor segment
        for i, seg in ipairs(snake.segments) do
            if seg.itype == "armor" then
                table.remove(snake.segments, i)
                snake.hasArmor = false
                snake.showMessage("Armor absorbed the hit!")
                snake.flashTimer = 0.3
                return
            end
        end
    end

    -- Drop everything from index onward
    for i = index, #snake.segments do
        local seg = snake.segments[i]
        if seg.itype then
            items.dropAt(seg.x, seg.y, seg.itype)
        end
    end

    -- Trim snake
    for i = #snake.segments, index, -1 do
        table.remove(snake.segments, i)
    end

    snake.flashTimer = 0.5
    snake.showMessage("Cut! Items dropped!")
end

function snake.draw()
    local s = grid.TILE
    local flash = snake.flashTimer > 0

    for i, seg in ipairs(snake.segments) do
        local px = (seg.x-1) * s
        local py = (seg.y-1) * s

        -- Color by type
        if i == 1 then
            -- Head
            if flash then
                love.graphics.setColor(1, 0.3, 0.3)
            else
                love.graphics.setColor(0.2, 0.9, 0.4)
            end
            love.graphics.rectangle("fill", px+2, py+2, s-4, s-4)
            -- Eyes
            love.graphics.setColor(0,0,0)
            love.graphics.rectangle("fill", px+8, py+8, 4, 4)
            love.graphics.rectangle("fill", px+20, py+8, 4, 4)
        else
            -- Body segment
            local def = seg.itype and items.TYPES[seg.itype]
            if def then
                love.graphics.setColor(def.color)
            else
                if flash then
                    love.graphics.setColor(0.8, 0.3, 0.3)
                else
                    love.graphics.setColor(0.15, 0.65, 0.3)
                end
            end
            love.graphics.rectangle("fill", px+4, py+4, s-8, s-8)
            if def then
                love.graphics.setColor(1,1,1)
                love.graphics.print(def.label, px+11, py+9)
            end
        end
    end
end

return snake
