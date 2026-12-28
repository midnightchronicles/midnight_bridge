-- Built from the qbcore progressbar Progress / isDoingSomething exports.
local bar = exports.progressbar
local progress = {}

local function qbProp(prop)
    prop = type(prop) == 'table' and prop or {}
    return {
        model = prop.model,
        bone = prop.bone,
        coords = prop.pos or prop.coords,
        rotation = prop.rot or prop.rotation,
    }
end

local function qbAnim(anim)
    anim = type(anim) == 'table' and anim or {}
    if anim.scenario then
        return { task = anim.scenario }
    end
    return {
        animDict = anim.dict or anim.animDict,
        anim = anim.clip or anim.anim,
        flags = anim.flag or anim.flags or 49,
    }
end

local function qbPayload(data)
    local disable = data.disable or {}
    local props = data.prop
    local first, second
    if type(props) == 'table' and props.model then
        first = props
    elseif type(props) == 'table' then
        first = props[1]
        second = props[2]
    end
    return {
        name = data.name or data.label or 'midnight_progress',
        duration = tonumber(data.duration) or 0,
        label = data.label or data.description or '',
        useWhileDead = data.useWhileDead == true,
        canCancel = data.canCancel ~= false,
        controlDisables = {
            disableMovement = disable.move == true,
            disableCarMovement = disable.car == true,
            disableMouse = disable.mouse == true,
            disableCombat = disable.combat == true,
        },
        animation = qbAnim(data.anim),
        prop = qbProp(first),
        propTwo = qbProp(second),
    }
end

function progress.Open(data)
    if type(data) ~= 'table' then
        return false
    end
    local done = promise.new()
    bar:Progress(qbPayload(data), function(cancelled)
        done:resolve(cancelled ~= true)
    end)
    return Citizen.Await(done) == true
end

function progress.Circle(data)
    return progress.Open(data)
end

function progress.Active()
    if bar.isDoingSomething then
        return bar:isDoingSomething() == true
    end
    return false
end

function progress.Cancel()
end

function progress.SkillCheck(difficulty, inputs)
    if lib and lib.skillCheck then
        return lib.skillCheck(difficulty, inputs) == true
    end
    return false
end

function progress.SkillCheckActive()
    return lib and lib.skillCheckActive and lib.skillCheckActive() == true or false
end

function progress.CancelSkillCheck()
    if lib and lib.cancelSkillCheck then
        lib.cancelSkillCheck()
    end
end

return progress
