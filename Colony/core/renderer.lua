--////// R E N D E R E R //////--
local M = {}

-- Sprites (loaded on init)
M.sprites = {}

-- Invert shader for black silhouettes
local invertShader = nil

function M.init()
    -- Load sprites
    M.sprites.worker = love.graphics.newImage("assets/settler.png")
    M.sprites.tree = love.graphics.newImage("assets/tree.png")
    
    -- Create invert shader to turn black silhouettes white/colored
    invertShader = love.graphics.newShader([[
        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
            vec4 pixel = Texel(tex, tc);
            // Invert RGB, keep alpha
            vec3 inverted = vec3(1.0) - pixel.rgb;
            // Apply tint color
            return vec4(inverted * color.rgb, pixel.a * color.a);
        }
    ]])
end

-- Config format: { shape = "circle"/"rectangle"/"sprite", etc }
M.configs = {
    worker = {
        shape = "sprite",
        sprite = "worker",
        scale = 0.5,
        colors = {
            idle = { 1, 1, 1 },
            moving = { 0.8, 0.9, 1 },
            working = { 0.5, 1, 0.5 },
            depositing = { 0.5, 0.8, 1 },
            movingToBuild = { 1, 0.8, 0.4 },
            building = { 1, 0.7, 0.3 },
            roaming = { 0.7, 0.7, 1 }
        },
        defaultColor = { 1, 1, 1 }
    },
    resource = {
        shape = "sprite",
        sprites = {
            tree = "tree"
        },
        scale = 0.6,
        colors = {
            tree = { 0.4, 1, 0.5 },
            stone = { 0.7, 0.7, 0.7 },
            food = { 1, 0.9, 0.4 }
        },
        defaultColor = { 0.5, 0.5, 0.5 },
        fallbackShape = "circle",
        fallbackRadius = 15
    },
    structure = {
        shape = "rectangle",
        tileSize = 40,
        colors = {
            warehouse = { 0.7, 0.7, 0.2 },
            house = { 0.5, 0.3, 0.1 },
            hall = { 0.3, 0.3, 0.7 }
        },
        defaultColor = { 0.5, 0.5, 0.5 }
    }
}

-- Draw single entity
function M.drawEntity(entity, configName, colorKey)
    local cfg = M.configs[configName]
    if not cfg then return end
    
    local color = cfg.colors[colorKey] or cfg.defaultColor
    love.graphics.setColor(color)
    
    if cfg.shape == "sprite" then
        -- Get the right sprite
        local spriteName = cfg.sprite or (cfg.sprites and cfg.sprites[colorKey])
        local sprite = spriteName and M.sprites[spriteName]
        
        if sprite then
            love.graphics.setShader(invertShader)
            local scale = cfg.scale or 1
            local w, h = sprite:getDimensions()
            love.graphics.draw(sprite, entity.x, entity.y, 0, scale, scale, w/2, h/2)
            love.graphics.setShader()
        elseif cfg.fallbackShape == "circle" then
            love.graphics.circle("fill", entity.x, entity.y, cfg.fallbackRadius or 10)
        end
    elseif cfg.shape == "circle" then
        love.graphics.circle("fill", entity.x, entity.y, cfg.radius)
    elseif cfg.shape == "rectangle" then
        local w = (entity.w or 1) * cfg.tileSize
        local h = (entity.h or 1) * cfg.tileSize
        love.graphics.rectangle("fill", entity.x - w/2, entity.y - h/2, w, h)
    end
end

-- Draw list of entities
function M.drawList(entities, configName, getColorKey)
    for _, e in ipairs(entities) do
        local key = getColorKey and getColorKey(e) or e.state or e.type
        M.drawEntity(e, configName, key)
    end
end

return M
