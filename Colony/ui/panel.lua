--////// U I //////--
local M = {}

local colors = require 'config.colors'
local inventory = nil

M.panelWidth = 200
M.panelX = 0
M.panelOpen = false
M.panelSpeed = 500

M.selectedResource = "wood"
M.resourceTypes = { "wood", "stone", "food" }

function M.init(inventoryModule)
    inventory = inventoryModule
    M.panelX = -M.panelWidth
end

function M.update(dt)
    local targetX = M.panelOpen and 0 or -M.panelWidth
    if M.panelX < targetX then
        M.panelX = math.min(M.panelX + M.panelSpeed * dt, targetX)
    elseif M.panelX > targetX then
        M.panelX = math.max(M.panelX - M.panelSpeed * dt, targetX)
    end
end

function M.draw()
    local screenH = love.graphics.getHeight()
    
    -- Panel background
    local c = colors.ui.panel
    love.graphics.setColor(c[1], c[2], c[3], c[4])
    love.graphics.rectangle("fill", M.panelX, 0, M.panelWidth, screenH)
    
    -- Panel content
    if M.panelX > -M.panelWidth + 10 then
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("Resources", M.panelX + 15, 15)
        
        -- Resource buttons
        local y = 50
        for _, rtype in ipairs(M.resourceTypes) do
            local btnColor = (M.selectedResource == rtype) and colors.ui.buttonActive or colors.ui.button
            love.graphics.setColor(btnColor)
            love.graphics.rectangle("fill", M.panelX + 15, y, 170, 30, 5, 5)
            
            love.graphics.setColor(1, 1, 1)
            local amount = inventory and inventory.get(rtype) or 0
            love.graphics.print(rtype .. ": " .. amount, M.panelX + 25, y + 7)
            y = y + 40
        end
    end
    
    -- Toggle button
    local btnX = M.panelX + M.panelWidth
    local btnY = screenH / 2 - 30
    love.graphics.setColor(colors.ui.button)
    love.graphics.rectangle("fill", btnX, btnY, 30, 60, 5, 5)
    
    love.graphics.setColor(1, 1, 1)
    local arrow = M.panelOpen and "<" or ">"
    love.graphics.print(arrow, btnX + 10, btnY + 22)
end

function M.mousepressed(x, y, button)
    if button ~= 1 then return false end
    
    local screenH = love.graphics.getHeight()
    local btnX = M.panelX + M.panelWidth
    local btnY = screenH / 2 - 30
    
    -- Toggle button
    if x >= btnX and x <= btnX + 30 and y >= btnY and y <= btnY + 60 then
        M.panelOpen = not M.panelOpen
        return true
    end
    
    -- Resource buttons
    if M.panelOpen and x >= M.panelX + 15 and x <= M.panelX + 185 then
        local btnY = 50
        for _, rtype in ipairs(M.resourceTypes) do
            if y >= btnY and y <= btnY + 30 then
                M.selectedResource = rtype
                return true
            end
            btnY = btnY + 40
        end
    end
    
    return false
end

return M
