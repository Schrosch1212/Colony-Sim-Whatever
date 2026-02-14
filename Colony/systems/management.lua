--////// M A N A G E M E N T //////--
local M = {}

local resources = nil
local workers = nil
local structures = nil

M.spawnTimer = 0
M.spawnInterval = 5
M.starterWorkerSpawned = false

function M.init(resourcesModule, workersModule, structuresModule)
    resources = resourcesModule
    workers = workersModule
    structures = structuresModule
end

function M.update(dt)
    if not resources or not workers then return end
    
    -- Spawn starter worker
    if not M.starterWorkerSpawned then
        workers.spawn(400, 300)
        M.starterWorkerSpawned = true
    end
    
    -- Spawn resources over time
    M.spawnTimer = M.spawnTimer + dt
    if M.spawnTimer >= M.spawnInterval then
        M.spawnTimer = 0
        resources.spawn()
    end
end

return M
