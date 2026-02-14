--////// I N V E N T O R Y //////--
local M = {}

local structures = nil

M.resources = {
    wood = 0,
    stone = 0,
    food = 0
}

function M.init(structuresModule)
    structures = structuresModule
end

function M.add(rtype, amount)
    if not structures or not structures.hasWarehouse() then
        return false
    end
    M.resources[rtype] = (M.resources[rtype] or 0) + (amount or 1)
    return true
end

function M.remove(rtype, amount)
    amount = amount or 1
    if (M.resources[rtype] or 0) >= amount then
        M.resources[rtype] = M.resources[rtype] - amount
        return true
    end
    return false
end

function M.get(rtype)
    return M.resources[rtype] or 0
end

M.maxCapacity = {
    wood = 100,
    stone = 100,
    food = 100
}

function M.getMax(rtype)
    return M.maxCapacity[rtype] or 100
end

function M.draw()
    love.graphics.setColor(1, 1, 1)
    local x, y = 10, 10
    
    if not structures or not structures.hasWarehouse() then
        love.graphics.print("No Warehouse - Build one first!", x, y)
        return
    end
    
    love.graphics.print("=== Resources ===", x, y)
    y = y + 20
    
    local order = { "wood", "stone", "food" }
    for _, rtype in ipairs(order) do
        local amount = M.resources[rtype] or 0
        local max = M.maxCapacity[rtype] or 100
        love.graphics.print(rtype .. ": " .. amount .. " / " .. max, x, y)
        y = y + 18
    end
end

return M
