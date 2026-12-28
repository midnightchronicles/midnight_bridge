local sleepless = exports.sleepless_interact
local target = {}

function target.RemoveZone(zoneId)
    sleepless:removeCoords(zoneId)
end

local function addAtCoords(payload)
    payload = payload or {}
    return sleepless:addCoords(payload.coords, payload.options)
end

target.AddBoxZone = addAtCoords
target.AddSphereZone = addAtCoords

local entityCalls = {
    AddLocalEntity = 'addLocalEntity',
    RemoveLocalEntity = 'removeLocalEntity',
    AddEntity = 'addEntity',
    RemoveEntity = 'removeEntity',
    AddGlobalPed = 'addGlobalPed',
    RemoveGlobalPed = 'removeGlobalPed',
    AddGlobalPlayer = 'addGlobalPlayer',
    RemoveGlobalPlayer = 'removeGlobalPlayer',
    AddGlobalVehicle = 'addGlobalVehicle',
    RemoveGlobalVehicle = 'removeGlobalVehicle',
    AddModel = 'addModel',
    RemoveModel = 'removeModel',
}

for method, exportName in pairs(entityCalls) do
    target[method] = function(...)
        return sleepless[exportName](sleepless, ...)
    end
end

function target.DisableTargeting(disable)
    sleepless:disableInteract(disable == true)
end

return target
