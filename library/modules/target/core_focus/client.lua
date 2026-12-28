local focus = exports.core_focus
local target = {}

function target.RemoveZone(zoneId)
    focus:RemoveZone(zoneId)
end

function target.AddBoxZone(payload)
    local size = payload.size or vector3(1.5, 1.5, 2.0)
    local coords = payload.coords
    local options = TargetUtil.focusOptions(payload.options)
    focus:AddBoxZone(payload.name, coords, size.x, size.y, {
        name = payload.name,
        heading = payload.rotation or payload.heading or 0,
        debugPoly = payload.debug or Config.Debug,
        minZ = coords.z - (size.z * 0.5),
        maxZ = coords.z + (size.z * 0.5),
    }, {
        options = options,
        distance = TargetUtil.distance(options),
    })
    return payload.name
end

function target.AddSphereZone(payload)
    local options = TargetUtil.focusOptions(payload.options)
    focus:AddSphereZone(payload.name, payload.coords, payload.radius or 1.0, {
        debugPoly = payload.debug or Config.Debug,
    }, {
        options = options,
        distance = TargetUtil.distance(options),
    })
    return payload.name
end

function target.AddLocalEntity(entities, options)
    local converted = TargetUtil.focusOptions(options)
    focus:AddTargetEntity(entities, {
        options = converted,
        distance = TargetUtil.distance(converted),
    })
end

function target.RemoveLocalEntity(entities, optionNames)
    focus:RemoveTargetEntity(entities, TargetUtil.optionNames(optionNames))
end

function target.AddEntity(netIds, options)
    target.AddLocalEntity(TargetUtil.netEntities(netIds), options)
end

function target.RemoveEntity(netIds, optionNames)
    target.RemoveLocalEntity(TargetUtil.netEntities(netIds), optionNames)
end

function target.AddGlobalPed(options)
    local converted = TargetUtil.focusOptions(options)
    focus:AddGlobalPed({ options = converted, distance = TargetUtil.distance(converted) })
end

function target.RemoveGlobalPed(optionNames)
    focus:RemoveGlobalPed(TargetUtil.optionNames(optionNames))
end

function target.AddGlobalPlayer(options)
    local converted = TargetUtil.focusOptions(options)
    focus:AddGlobalPlayer({ options = converted, distance = TargetUtil.distance(converted) })
end

function target.RemoveGlobalPlayer(optionNames)
    focus:RemoveGlobalPlayer(TargetUtil.optionNames(optionNames))
end

function target.AddGlobalVehicle(options)
    local converted = TargetUtil.focusOptions(options)
    focus:AddGlobalVehicle({ options = converted, distance = TargetUtil.distance(converted) })
end

function target.RemoveGlobalVehicle(optionNames)
    focus:RemoveGlobalVehicle(TargetUtil.optionNames(optionNames))
end

function target.AddModel(models, options)
    local converted = TargetUtil.focusOptions(options)
    focus:AddTargetModel(models, { options = converted, distance = TargetUtil.distance(converted) })
end

function target.RemoveModel(models, optionNames)
    focus:RemoveTargetModel(models, TargetUtil.optionNames(optionNames))
end

return target
