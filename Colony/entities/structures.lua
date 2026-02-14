--////// S T R U C T U R E S //////--
local M = {}

local utils = require 'core.utils'
local renderer = require 'core.renderer'

M.list = {}
M.planned = {}

M.defs = {
    warehouse = { cost = { wood = 5 }, w = 2, h = 2, buildTime = 3 },
    house = { cost = { wood = 10 }, w = 1, h = 1, buildTime = 5 },
    hall = { cost = { wood = 150 }, w = 3, h = 3, buildTime = 10 }
}

function M.place(stype, x, y)
    local def = M.defs[stype]
    if not def then return nil end
    
    local structure = {
        type = stype,
        x = x,
        y = y,
        w = def.w,
        h = def.h,
        complete = true
    }
    table.insert(M.list, structure)
    return structure
end

function M.planStructure(stype, x, y)
    local def = M.defs[stype]
    if not def then return nil end
    
    local planned = {
        type = stype,
        x = x,
        y = y,
        w = def.w,
        h = def.h,
        buildProgress = 0,
        buildTime = def.buildTime,
        complete = false
    }
    table.insert(M.planned, planned)
    return planned
end

function M.completePlanned(planned)
    for i, p in ipairs(M.planned) do
        if p == planned then
            table.remove(M.planned, i)
            break
        end
    end
    return M.place(planned.type, planned.x, planned.y)
end

function M.hasWarehouse()
    for _, s in ipairs(M.list) do
        if s.type == "warehouse" and s.complete then
            return true
        end
    end
    return false
end

function M.getWorkerCapacity()
    local capacity = 1  -- Starter worker
    for _, s in ipairs(M.list) do
        if s.type == "house" and s.complete then
            capacity = capacity + 2
        end
    end
    return capacity
end

function M.draw()
    -- Draw completed structures
    renderer.drawList(M.list, "structure", function(s) return s.type end)
    
    -- Draw planned structures with transparency
    for _, p in ipairs(M.planned) do
        local cfg = renderer.configs.structure
        local color = cfg.colors[p.type] or cfg.defaultColor
        love.graphics.setColor(color[1], color[2], color[3], 0.5)
        local w = (p.w or 1) * cfg.tileSize
        local h = (p.h or 1) * cfg.tileSize
        love.graphics.rectangle("fill", p.x - w/2, p.y - h/2, w, h)
        
        -- Progress bar
        love.graphics.setColor(0, 1, 0, 0.8)
        local progress = p.buildProgress / p.buildTime
        love.graphics.rectangle("fill", p.x - w/2, p.y + h/2 + 5, w * progress, 5)
    end
end

return M
