--//  C O D E N A M E   S E T T L E R S  //--


--// R E Q U I S I T E S //--

-- Entities
local resources  = require 'entities.resources'
local structures = require 'entities.structures'
local workers    = require 'entities.workers'

-- Systems
local inventory  = require 'systems.inventory'
local goals      = require 'systems.goals'
local management = require 'systems.management'

-- UI
local ui         = require 'ui.panel'

-- Core
local renderer   = require 'core.renderer'


--////// L O V E 2 D  F U N C T I O N S ////

--// L O A D

function love.load()
    love.window.setTitle("Colony")
    love.window.setMode(800, 600)

    math.randomseed(os.time())

    -- Initialize renderer (loads sprites)
    renderer.init()
    
    -- Initialize systems with dependencies
    inventory.init(structures)
    goals.init(structures, inventory)
    workers.init(resources, structures, inventory, goals)
    management.init(resources, workers, structures)
    ui.init(inventory)
    
    -- Spawn initial resources
    for i = 1, 10 do
        resources.spawn()
    end
end

--////// U P D A T E

function love.update(dt)
    workers.updateAll(dt)
    management.update(dt)
    ui.update(dt)
end

--////// D R A W

function love.draw()
    resources.draw()
    structures.draw()
    workers.draw()
    inventory.draw()
    ui.draw()
end

--////// M O U S E  E V E N T S

function love.mousepressed(x, y, button, istouch, presses)
    -- UI click handling first
    if ui.mousepressed and ui.mousepressed(x, y, button) then
        return
    end

    if button == 1 then -- Left mouse button
        resources.spawn(ui.selectedResource or "tree", x, y)
    elseif button == 2 then -- Right mouse button
        workers.spawn(x, y)
    end
end