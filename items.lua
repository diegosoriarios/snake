local grid = require("grid")
local items = {}

-- Item type definitions
items.TYPES = {
    mass    = { color = {0.4, 0.8, 0.4}, label = "M" },
    key     = { color = {1.0, 0.9, 0.1}, label = "K" },
    armor   = { color = {0.5, 0.7, 1.0}, label = "A" },
}

-- Pickups in the world (static spawns)
items.pickups = {}

-- Dropped items (scattered after cut)
items.dropped = {}

function items.spawnPickup(tx, ty, itype)
    table.insert(items.pickups, { x = tx, y = ty, itype = itype })
end

function items.initLevel()
    items.pickups = {}
    items.dropped = {}
    -- Room 1: mass pickups to teach length
    items.spawnPickup(3, 2, "mass")
    items.spawnPickup(4, 2, "key")
    items.spawnPickup(3, 4, "mass")
    -- Key pickup (behind the pit area)
    items.spawnPickup(9, 2, "mass")
    items.spawnPickup(9, 4, "mass")
    -- Armor pickup
    items.spawnPickup(14, 2, "armor")
    items.spawnPickup(15, 4, "mass")
end

function items.checkPickup(tx, ty)
    for i, p in ipairs(items.pickups) do
        if p.x == tx and p.y == ty then
            table.remove(items.pickups, i)
            return p.itype
        end
    end
    return nil
end

function items.checkDropped(tx, ty)
    for i, d in ipairs(items.dropped) do
        if d.x == tx and d.y == ty then
            table.remove(items.dropped, i)
            return d.itype
        end
    end
    return nil
end

function items.dropAt(tx, ty, itype)
    -- Try to place at tx,ty or nearby free tile
    table.insert(items.dropped, { x = tx, y = ty, itype = itype })
end

function items.draw()
    local s = grid.TILE
    -- Draw static pickups
    for _, p in ipairs(items.pickups) do
        local def = items.TYPES[p.itype]
        local px, py = (p.x-1)*s, (p.y-1)*s
        love.graphics.setColor(def.color)
        love.graphics.rectangle("fill", px+8, py+8, s-16, s-16)
        love.graphics.setColor(1,1,1)
        love.graphics.print(def.label, px+11, py+9)
    end
    -- Draw dropped items (slightly different look)
    for _, d in ipairs(items.dropped) do
        local def = items.TYPES[d.itype]
        local px, py = (d.x-1)*s, (d.y-1)*s
        love.graphics.setColor(def.color[1]*0.7, def.color[2]*0.7, def.color[3]*0.7)
        love.graphics.rectangle("fill", px+10, py+10, s-20, s-20)
        love.graphics.setColor(1,1,0.5)
        love.graphics.print(def.label, px+12, py+11)
    end
end

return items
