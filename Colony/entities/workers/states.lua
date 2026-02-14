--////// W O R K E R   S T A T E S //////--
local M = {}

local utils = require 'core.utils'

local resources = nil
local structures = nil
local inventory = nil
local goals = nil
local finders = nil

function M.init(resourcesModule, structuresModule, inventoryModule, goalsModule, findersModule)
    resources = resourcesModule
    structures = structuresModule
    inventory = inventoryModule
    goals = goalsModule
    finders = findersModule
end

-- Simple state setter
local function setState(worker, newState)
    worker.state = newState
    worker.stateTimer = 0
end

-- Check priorities and switch state if needed
local function checkPriorities(worker)
    local goal = goals and goals.getCurrent()
    if not goal then return false end
    
    -- If we have enough resources for goal and no one is building
    if worker.carried >= goal.amountNeeded then
        local planned = finders.planned(worker)
        if not planned then
            -- Plan new structure
            local pos = finders.placeStructure(goal.structure)
            if pos then
                structures.planStructure(goal.structure, pos.x, pos.y)
            end
        end
        planned = finders.planned(worker)
        if planned then
            worker.target = planned
            setState(worker, "movingToBuild")
            return true
        end
    end
    return false
end

-- State handlers
function M.onIdle(worker, dt)
    if checkPriorities(worker) then return end
    
    -- Look for resource
    local res = finders.resource(worker)
    if res then
        worker.target = res
        setState(worker, "moving")
    else
        -- Roam if nothing to do
        worker.roamTarget = utils.randomPosition(50)
        setState(worker, "roaming")
    end
end

function M.onMoving(worker, dt)
    if not worker.target then
        setState(worker, "idle")
        return
    end
    
    local arrived = utils.moveTowards(worker, worker.target.x, worker.target.y, worker.speed, dt)
    
    if arrived then
        setState(worker, "working")
    end
end

function M.onWorking(worker, dt)
    if not worker.target or not worker.target.hp then
        setState(worker, "idle")
        return
    end
    
    worker.stateTimer = (worker.stateTimer or 0) + dt
    if worker.stateTimer >= 0.5 then
        worker.stateTimer = 0
        local depleted = resources.damage(worker.target, 1)
        worker.carried = worker.carried + 1
        worker.carriedType = utils.normalizeResourceType(worker.target.type)
        
        if depleted or worker.carried >= worker.carryCapacity then
            worker.target = nil
            -- Check if we should build or deposit
            if checkPriorities(worker) then return end
            
            local warehouse = finders.warehouse(worker)
            if warehouse then
                worker.target = warehouse
                setState(worker, "depositing")
            else
                setState(worker, "idle")
            end
        end
    end
end

function M.onDepositing(worker, dt)
    if not worker.target then
        setState(worker, "idle")
        return
    end
    
    local arrived = utils.moveTowards(worker, worker.target.x, worker.target.y, worker.speed, dt)
    
    if arrived then
        if inventory and worker.carriedType then
            inventory.add(worker.carriedType, worker.carried)
        end
        worker.carried = 0
        worker.carriedType = nil
        worker.target = nil
        setState(worker, "idle")
    end
end

function M.onMovingToBuild(worker, dt)
    if not worker.target then
        setState(worker, "idle")
        return
    end
    
    local arrived = utils.moveTowards(worker, worker.target.x, worker.target.y, worker.speed, dt)
    
    if arrived then
        setState(worker, "building")
    end
end

function M.onBuilding(worker, dt)
    if not worker.target or not worker.target.buildProgress then
        setState(worker, "idle")
        return
    end
    
    worker.target.buildProgress = worker.target.buildProgress + dt
    
    if worker.target.buildProgress >= worker.target.buildTime then
        structures.completePlanned(worker.target)
        worker.carried = 0
        worker.carriedType = nil
        worker.target = nil
        setState(worker, "idle")
    end
end

function M.onRoaming(worker, dt)
    if not worker.roamTarget then
        setState(worker, "idle")
        return
    end
    
    local arrived = utils.moveTowards(worker, worker.roamTarget.x, worker.roamTarget.y, worker.speed * 0.5, dt)
    
    worker.stateTimer = (worker.stateTimer or 0) + dt
    if arrived or worker.stateTimer > 3 then
        worker.roamTarget = nil
        setState(worker, "idle")
    end
end

-- Export handlers
M.handlers = {
    idle = M.onIdle,
    moving = M.onMoving,
    working = M.onWorking,
    depositing = M.onDepositing,
    movingToBuild = M.onMovingToBuild,
    building = M.onBuilding,
    roaming = M.onRoaming
}

return M
