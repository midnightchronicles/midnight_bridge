-- Built from wasabi_uikit ProgressBar(data, type) docs.
local kit = exports.wasabi_uikit
local progress = {}
local busy = false

local function wasabiPayload(data)
    local disable = data.disable or {}
    local anim = data.anim
    if type(anim) == 'table' and anim.scenario and not anim.dict then
        anim = { scenario = anim.scenario }
    elseif type(anim) == 'table' then
        anim = { dict = anim.dict, clip = anim.clip }
    else
        anim = nil
    end
    local prop = data.prop
    if type(prop) == 'table' and prop[1] then
        prop = prop[1]
    end
    return {
        label = data.label or data.description or 'Progress',
        duration = tonumber(data.duration) or 0,
        icon = data.icon,
        useWhileDead = data.useWhileDead == true,
        allowCuffed = data.allowCuffed == true,
        allowRagdoll = data.allowRagdoll == true,
        allowFalling = data.allowFalling == true,
        disable = {
            move = disable.move == true,
            car = disable.car == true,
            combat = disable.combat == true,
            mouse = disable.mouse == true,
        },
        anim = anim,
        prop = prop,
    }
end

local function run(data, kind)
    if type(data) ~= 'table' then
        return false
    end
    busy = true
    local ok = kit:ProgressBar(wasabiPayload(data), kind)
    busy = false
    return ok == true
end

function progress.Open(data)
    return run(data, 'bar')
end

function progress.Circle(data)
    return run(data, 'circle')
end

function progress.Active()
    return busy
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
