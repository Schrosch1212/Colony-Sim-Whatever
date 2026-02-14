--////// W O R K E R S //////--
local M = {}

local utils = require 'core.utils'
local renderer = require 'core.renderer'
local states = require 'entities.workers.states'
local finders = require 'entities.workers.finders'

local resources = nil
local structures = nil
local inventory = nil
local goals = nil

M.list = {}

function M.init(resourcesModule, structuresModule, inventoryModule, goalsModule)
    resources = resourcesModule
    structures = structuresModule
    inventory = inventoryModule
    goals = goalsModule
    
    -- Initialize submodules
    finders.init(resources, structures, goals)
    states.init(resources, structures, inventory, goals, finders)
end

function M.spawn(x, y)
    local worker = {
        x = x or 400,
        y = y or 300,
        speed = 80,
        state = "idle",
        stateTimer = 0,
        target = nil,
        carried = 0,
        carriedType = nil,
        carryCapacity = 10
    }
    table.insert(M.list, worker)
    return worker
end

function M.updateAll(dt)
    for _, worker in ipairs(M.list) do
        local handler = states.handlers[worker.state]
        if handler then
            handler(worker, dt)
        end
    end
end

function M.draw()
    renderer.drawList(M.list, "worker", function(w) return w.state end)
    
    -- Draw carried amount
    love.graphics.setColor(1, 1, 1)
    for _, w in ipairs(M.list) do
        if w.carried > 0 then
            love.graphics.print(w.carried, w.x + 12, w.y - 5)
        end
    end
end

-- Helper functions for goals
function M.getTotalCarried()
    return utils.sumWhere(M.list, function(w) return w.carried end)
end

function M.getTotalAvailable(rtype)
    local inInventory = inventory and inventory.get(rtype) or 0
    local carried = utils.sumWhere(M.list, function(w) return w.carried end, function(w)
        return w.carriedType == rtype
    end)
    return inInventory + carried
end

function M.canAffordStructure(stype)
    if not structures then return false end
    local def = structures.defs[stype]
    if not def then return false end
    
    for rtype, amount in pairs(def.cost) do
        if M.getTotalAvailable(rtype) < amount then
            return false
        end
    end
    return true
end

return M
