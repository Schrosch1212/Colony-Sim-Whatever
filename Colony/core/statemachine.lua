--////// S T A T E   M A C H I N E   M O D U L E //////--
-- Responsibility: Reusable state machine for any entity
-- Does NOT: Game logic, entity-specific behavior

local M = {}

--////// C R E A T E //////--

function M.new(config)
    local sm = {
        handlers = config.handlers or {},
        transitions = config.transitions or {},
        colors = config.colors or {},
        defaultColor = config.defaultColor or { 1, 1, 1 },
        onEnter = config.onEnter or {},
        onExit = config.onExit or {}
    }
    return sm
end

--////// S T A T E   C H A N G E //////--

function M.setState(sm, entity, newState, target, task)
    local oldState = entity.state
    
    -- Call onExit for old state
    if oldState and sm.onExit[oldState] then
        sm.onExit[oldState](entity)
    end
    
    -- Set new state
    entity.state = newState
    entity.target = target
    entity.task = task
    
    -- Call onEnter for new state
    if sm.onEnter[newState] then
        sm.onEnter[newState](entity)
    end
end

--////// U P D A T E //////--

function M.update(sm, entity, dt, context)
    local handler = sm.handlers[entity.state]
    if handler then
        return handler(entity, dt, context)
    end
end

--////// B A T C H   U P D A T E //////--

function M.updateAll(sm, entities, dt, context, priorityCheck)
    for _, entity in ipairs(entities) do
        -- Run priority check first (returns true if it handled the entity)
        local handled = priorityCheck and priorityCheck(entity, context)
        if not handled then
            M.update(sm, entity, dt, context)
        end
    end
end

--////// C O L O R //////--

function M.getColor(sm, state)
    return sm.colors[state] or sm.defaultColor
end

--////// T R A N S I T I O N   H E L P E R S //////--

-- Check if transition is allowed
function M.canTransition(sm, fromState, toState)
    if not sm.transitions or not sm.transitions[fromState] then
        return true -- No restrictions defined
    end
    local allowed = sm.transitions[fromState]
    for _, state in ipairs(allowed) do
        if state == toState then return true end
    end
    return false
end

-- Safe state change with transition check
function M.trySetState(sm, entity, newState, target, task)
    if M.canTransition(sm, entity.state, newState) then
        M.setState(sm, entity, newState, target, task)
        return true
    end
    return false
end

--////// T I M E R   H E L P E R S //////--

-- Generic timer check (returns true when timer completes)
function M.tickTimer(entity, timerName, durationName, dt)
    entity[timerName] = (entity[timerName] or 0) + dt
    if entity[timerName] >= (entity[durationName] or 1) then
        entity[timerName] = 0
        return true
    end
    return false
end

-- Reset a timer
function M.resetTimer(entity, timerName)
    entity[timerName] = 0
end

return M