--////// R E S O U R C E S //////--
local M = {}

local utils = require 'core.utils'
local renderer = require 'core.renderer'

M.list = {}

local resourceTypes = { "tree", "stone", "food" }
local defaultHP = { tree = 4, stone = 6, gold = 8, food = 3 }

function M.spawn(rtype, x, y)
    rtype = rtype or resourceTypes[math.random(#resourceTypes)]
    if not x or not y then
        local pos = utils.randomPosition(50)
        x, y = pos.x, pos.y
    end
    
    local res = {
        type = rtype,
        x = x,
        y = y,
        hp = defaultHP[rtype] or 4
    }
    table.insert(M.list, res)
    return res
end

function M.findNearest(x, y, filter)
    return utils.findNearest(M.list, x, y, filter)
end

function M.damage(resource, amount)
    resource.hp = resource.hp - (amount or 1)
    if resource.hp <= 0 then
        for i, r in ipairs(M.list) do
            if r == resource then
                table.remove(M.list, i)
                return true  -- Resource depleted
            end
        end
    end
    return false
end

function M.draw()
    renderer.drawList(M.list, "resource", function(r) return r.type end)
end

return M
