-- Thin ox_target bridge: method names follow ox_target's own export list.
local ox = exports.ox_target
local target = {}

local calls = {
    RemoveZone = 'removeZone',
    AddBoxZone = 'addBoxZone',
    AddSphereZone = 'addSphereZone',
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
    DisableTargeting = 'disableTargeting',
}

for method, exportName in pairs(calls) do
    target[method] = function(...)
        return ox[exportName](ox, ...)
    end
end

return target
