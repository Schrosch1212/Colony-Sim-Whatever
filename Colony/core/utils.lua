--////// U T I L I T I E S   M O D U L E //////--
-- Responsibility: Reusable helper functions
-- Does NOT: Game logic, state management

local M = {}

--////// M A T H //////--

function M.distance(x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    return math.sqrt(dx * dx + dy * dy)
end

function M.moveTowards(entity, tx, ty, speed, dt)
    local dx, dy = tx - entity.x, ty - entity.y
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 1 then return true end
    local step = speed * dt
    if step >= d then
        entity.x, entity.y = tx, ty
        return true
    else
        entity.x = entity.x + (dx / d) * step
        entity.y = entity.y + (dy / d) * step
        return false
    end
end

function M.randomPosition(margin)
    margin = margin or 50
    return {
        x = math.random(margin, love.graphics.getWidth() - margin),
        y = math.random(margin, love.graphics.getHeight() - margin)
    }
end

--////// T A B L E //////--

function M.findInList(list, predicate)
    for _, item in ipairs(list) do
        if predicate(item) then
            return item
        end
    end
    return nil
end

function M.findNearest(list, x, y, filter)
    local best, bestDist = nil, math.huge
    for _, item in ipairs(list) do
        if not filter or filter(item) then
            local d = M.distance(x, y, item.x, item.y)
            if d < bestDist then
                bestDist, best = d, item
            end
        end
    end
    return best, bestDist
end

function M.countWhere(list, predicate)
    local count = 0
    for _, item in ipairs(list) do
        if predicate(item) then
            count = count + 1
        end
    end
    return count
end

function M.sumWhere(list, getValue, predicate)
    local total = 0
    for _, item in ipairs(list) do
        if not predicate or predicate(item) then
            total = total + (getValue(item) or 0)
        end
    end
    return total
end

--////// R E S O U R C E   H E L P E R S //////--

function M.normalizeResourceType(resType)
    if resType == "tree" then return "wood" end
    return resType
end

return M