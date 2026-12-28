-- Built from ZSX_UIV2 ProgressBar(icon, text, duration, onComplete, onCancel, canCancel, disableControls, anim, prop1, prop2).
local zsx = exports['ZSX_UIV2']
local progress = {}
local busy = false

local function zsxProp(prop)
    if type(prop) ~= 'table' or not prop.model then
        return nil
    end
    return {
        model = prop.model,
        bone = prop.bone,
        pos = prop.pos or prop.coords,
        rot = prop.rot or prop.rotation,
    }
end

local function zsxAnim(anim)
    if type(anim) ~= 'table' or not anim.dict or not anim.clip then
        return nil
    end
    return {
        dict = anim.dict,
        clip = anim.clip,
        flag = anim.flag,
        blendIn = anim.blendIn,
        blendOut = anim.blendOut,
        duration = anim.duration,
        playbackRate = anim.playbackRate,
        lockX = anim.lockX,
        lockY = anim.lockY,
        lockZ = anim.lockZ,
    }
end

function progress.Open(data)
    if type(data) ~= 'table' then
        return false
    end
    local disable = data.disable or {}
    local props = data.prop
    local first, second
    if type(props) == 'table' and props.model then
        first = props
    elseif type(props) == 'table' then
        first, second = props[1], props[2]
    end

    local done = promise.new()
    busy = true
    zsx:ProgressBar(
        data.icon or 'fas fa-circle-notch',
        data.label or data.description or '',
        tonumber(data.duration) or 0,
        function()
            busy = false
            done:resolve(true)
        end,
        function()
            busy = false
            done:resolve(false)
        end,
        data.canCancel ~= false,
        {
            disable_mouse = disable.mouse == true,
            disable_walk = disable.move == true,
            disable_driving = disable.car == true,
            disable_combat = disable.combat == true,
        },
        zsxAnim(data.anim),
        zsxProp(first),
        zsxProp(second)
    )
    return Citizen.Await(done) == true
end

function progress.Circle(data)
    return progress.Open(data)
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
