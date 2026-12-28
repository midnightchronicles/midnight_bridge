local qb = exports['qb-target']
local target = {}

function target.RemoveZone(zoneId)
    qb:RemoveZone(zoneId)
end

function target.AddBoxZone(payload)
    local size = payload.size or vector3(1.5, 1.5, 2.0)
    local coords = payload.coords
    qb:AddBoxZone(payload.name, coords, size.x, size.y, {
        name = payload.name,
        heading = payload.rotation or payload.heading or 0,
        debugPoly = payload.debug or Config.Debug,
        minZ = coords.z - (size.z * 0.5),
        maxZ = coords.z + (size.z * 0.5),
    }, {
        options = TargetUtil.qbOptions(payload.options, payload),
        distance = TargetUtil.distance(payload.options),
    })
    return payload.name
end

function target.AddSphereZone(payload)
    qb:AddCircleZone(payload.name, payload.coords, payload.radius or 1.0, {
        name = payload.name,
        debugPoly = payload.debug or Config.Debug,
    }, {
        options = TargetUtil.qbOptions(payload.options, payload),
        distance = TargetUtil.distance(payload.options),
    })
    return payload.name
end

function target.AddLocalEntity(entities, options)
    qb:AddTargetEntity(entities, {
        options = TargetUtil.qbOptions(options),
        distance = TargetUtil.distance(options),
    })
end

function target.RemoveLocalEntity(entities, optionNames)
    qb:RemoveTargetEntity(entities, TargetUtil.optionNames(optionNames))
end

function target.AddEntity(netIds, options)
    target.AddLocalEntity(TargetUtil.netEntities(netIds), options)
end

function target.RemoveEntity(netIds, optionNames)
    target.RemoveLocalEntity(TargetUtil.netEntities(netIds), optionNames)
end

function target.AddGlobalPed(options)
    qb:AddGlobalPed({ options = TargetUtil.qbOptions(options), distance = TargetUtil.distance(options) })
end

function target.RemoveGlobalPed(optionNames)
    qb:RemoveGlobalPed(TargetUtil.optionNames(optionNames))
end

function target.AddGlobalPlayer(options)
    qb:AddGlobalPlayer({ options = TargetUtil.qbOptions(options), distance = TargetUtil.distance(options) })
end

function target.RemoveGlobalPlayer(optionNames)
    qb:RemoveGlobalPlayer(TargetUtil.optionNames(optionNames))
end

function target.AddGlobalVehicle(options)
    qb:AddGlobalVehicle({ options = TargetUtil.qbOptions(options), distance = TargetUtil.distance(options) })
end

function target.RemoveGlobalVehicle(optionNames)
    qb:RemoveGlobalVehicle(TargetUtil.optionNames(optionNames))
end

function target.AddModel(models, options)
    qb:AddTargetModel(models, { options = TargetUtil.qbOptions(options), distance = TargetUtil.distance(options) })
end

function target.RemoveModel(models, optionNames)
    qb:RemoveTargetModel(models, TargetUtil.optionNames(optionNames))
end

function target.DisableTargeting(disable)
    qb:AllowTargeting(not disable)
end

return target
