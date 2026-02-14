--////// W O R K E R   F I N D E R S //////--
local M = {}

local utils = require 'core.utils'

local resources = nil
local structures = nil
local goals = nil

function M.init(resourcesModule, structuresModule, goalsModule)
    resources = resourcesModule
    structures = structuresModule
    goals = goalsModule
end

-- Find warehouse to deposit to
function M.warehouse(worker)
    if not structures then return nil end
    return utils.findNearest(structures.list, worker.x, worker.y, function(s)
        return s.type == "warehouse" and s.complete
    end)
end

-- Find planned structure that needs building
function M.planned(worker)
    if not structures then return nil end
    return utils.findNearest(structures.planned, worker.x, worker.y)
end

-- Find resource to gather
function M.resource(worker)
    if not resources or not goals then return nil end
    local allowed = goals.getAllowedResources()
    
    return resources.findNearest(worker.x, worker.y, function(r)
        for _, rtype in ipairs(allowed) do
            if r.type == rtype then return true end
        end
        return false
    end)
end

-- Find place to put new structure
function M.placeStructure(stype)
    if not structures then return nil end
    -- Simple placement: random location away from others
    local maxAttempts = 20
    for _ = 1, maxAttempts do
        local pos = utils.randomPosition(100)
        local tooClose = false
        for _, s in ipairs(structures.list) do
            if utils.distance(pos.x, pos.y, s.x, s.y) < 100 then
                tooClose = true
                break
            end
        end
        for _, p in ipairs(structures.planned) do
            if utils.distance(pos.x, pos.y, p.x, p.y) < 100 then
                tooClose = true
                break
            end
        end
        if not tooClose then
            return pos
        end
    end
    return utils.randomPosition(100)
end

return M
