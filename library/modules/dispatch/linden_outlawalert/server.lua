dispatch = {}

function dispatch.SendAlert(src, jobs, coords, data)
    TriggerClientEvent('midnight_bridge:client:lindenDispatch', src, {
        jobs = jobs,
        coords = coords,
        data = data or {},
    })
    return true
end

return dispatch
