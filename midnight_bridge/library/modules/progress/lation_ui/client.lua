-- Built from lation_ui progress docs: progressBar / progressCircle / progressActive / cancelProgress.
local ui = exports.lation_ui
local progress = {}

local function xyz(value)
    if type(value) ~= 'table' and type(value) ~= 'vector3' then
        return nil
    end
    local x = value.x or value[1]
    local y = value.y or value[2]
    local z = value.z or value[3]
    if x == nil or y == nil or z == nil then
        return nil
    end
    return { x = x + 0.0, y = y + 0.0, z = z + 0.0 }
end

local function oneProp(prop)
    if type(prop) ~= 'table' or not prop.model then
        return nil
    end
    return {
        model = prop.model,
        bone = prop.bone,
        pos = xyz(prop.pos) or { x = 0.0, y = 0.0, z = 0.0 },
        rot = xyz(prop.rot) or { x = 0.0, y = 0.0, z = 0.0 },
        rotOrder = prop.rotOrder,
    }
end

local function propsOf(prop)
    if type(prop) ~= 'table' then
        return nil
    end
    if prop.model then
        return oneProp(prop)
    end
    local list = {}
    for i = 1, #prop do
        local item = oneProp(prop[i])
        if item then
            list[#list + 1] = item
        end
    end
    return #list > 0 and list or nil
end

local function payload(data)
    data = data or {}
    local anim = data.anim
    if type(anim) == 'table' and anim.scenario and not anim.dict then
        anim = { scenario = anim.scenario, playEnter = anim.playEnter }
    end
    return {
        duration = tonumber(data.duration) or 0,
        label = data.label or data.title,
        description = data.description,
        icon = data.icon,
        iconColor = data.iconColor,
        iconAnimation = data.iconAnimation,
        color = data.color,
        steps = data.steps,
        canCancel = data.canCancel,
        useWhileDead = data.useWhileDead,
        allowRagdoll = data.allowRagdoll,
        allowCuffed = data.allowCuffed,
        allowFalling = data.allowFalling,
        allowSwimming = data.allowSwimming,
        anim = anim,
        prop = propsOf(data.prop),
        disable = data.disable,
    }
end

function progress.Open(data)
    if type(data) ~= 'table' then
        return false
    end
    return ui:progressBar(payload(data)) == true
end

function progress.Circle(data)
    if type(data) ~= 'table' then
        return false
    end
    if ui.progressCircle then
        return ui:progressCircle(payload(data)) == true
    end
    return progress.Open(data)
end

function progress.Active()
    return ui:progressActive() == true
end

function progress.Cancel()
    ui:cancelProgress()
end

function progress.SkillCheck(difficulty, inputs)
    if GetResourceState('midnight_ui') == 'started' then
        return exports.midnight_ui:skillCheck(difficulty, inputs) == true
    end
    if lib and lib.skillCheck then
        return lib.skillCheck(difficulty, inputs) == true
    end
    return false
end

function progress.SkillCheckActive()
    if GetResourceState('midnight_ui') == 'started' then
        return exports.midnight_ui:skillCheckActive() == true
    end
    return lib and lib.skillCheckActive and lib.skillCheckActive() == true or false
end

function progress.CancelSkillCheck()
    if GetResourceState('midnight_ui') == 'started' then
        exports.midnight_ui:cancelSkillCheck()
        return
    end
    if lib and lib.cancelSkillCheck then
        lib.cancelSkillCheck()
    end
end

return progress
