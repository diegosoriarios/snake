local grid = {}

grid.TILE = 32  -- tile size in pixels

function grid.toPixel(tx, ty)
    return tx * grid.TILE, ty * grid.TILE
end

function grid.toTile(px, py)
    return math.floor(px / grid.TILE), math.floor(py / grid.TILE)
end

return grid
