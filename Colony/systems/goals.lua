--////// G O A L S //////--
local M = {}

local structures = nil
local inventory = nil

function M.init(structuresModule, inventoryModule)
    structures = structuresModule
    inventory = inventoryModule
end

-- Returns current goal: { type, structure, resourceNeeded, amountNeeded }
function M.getCurrent()
    if not structures then return nil end
    
    -- 1. Need warehouse first
    if not structures.hasWarehouse() then
        return {
            type = "build",
            structure = "warehouse",
            resourceNeeded = "wood",
            amountNeeded = structures.defs.warehouse.cost.wood
        }
    end
    
    -- 2. Need houses for more workers
    local capacity = structures.getWorkerCapacity()
    local housesNeeded = math.max(0, 3 - capacity)
    if housesNeeded > 0 then
        return {
            type = "build",
            structure = "house",
            resourceNeeded = "wood",
            amountNeeded = structures.defs.house.cost.wood
        }
    end
    
    -- 3. Upgrade warehouse (hall)
    return {
        type = "build",
        structure = "hall",
        resourceNeeded = "wood",
        amountNeeded = structures.defs.hall.cost.wood
    }
end

-- What resources workers are allowed to gather
function M.getAllowedResources()
    if not structures or not structures.hasWarehouse() then
        return { "tree" }  -- Only wood when no warehouse
    end
    return { "tree", "stone", "food" }
end

return M
