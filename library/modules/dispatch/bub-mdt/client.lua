RegisterNetEvent('midnight_bridge:client:bubDispatch', function(payload)
    if GetInvokingResource() then
        return
    end
    payload = payload or {}
    local data = payload.data or {}
    local blip = payload.blip or {}
    local coords = payload.coords or GetEntityCoords(PlayerPedId())
    exports['bub-mdt']:CustomAlert({
        code = data.code or '10-80',
        offense = data.description or data.title,
        coords = coords,
        info = { label = data.code or '10-80', icon = data.icon or 'fas fa-question' },
        blip = blip.sprite or 1,
        isEmergency = data.priority == 1,
        blipCoords = coords,
    })
end)

return {}
