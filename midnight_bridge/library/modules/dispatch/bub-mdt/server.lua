dispatch = {}

function dispatch.SendAlert(src, _, coords, data, blip)
    TriggerClientEvent('midnight_bridge:client:bubDispatch', src, {
        coords = coords,
        data = data or {},
        blip = blip or {},
    })
    return true
end

return dispatch
