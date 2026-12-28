dispatch = {}

function dispatch.SendAlert(src, jobs, coords, data, blip)
    data = data or {}
    blip = blip or {}
    TriggerClientEvent('midnight_bridge:client:qsDispatch', src, {
        jobs = jobs,
        coords = coords,
        data = data,
        blip = blip,
    })
    return true
end

return dispatch
