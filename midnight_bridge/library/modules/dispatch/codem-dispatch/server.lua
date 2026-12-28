dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data)
    data = data or {}
    exports['codem-dispatch']:CustomDispatch({
        type = data.type or data.code or 'call',
        header = data.title or MidnightDispatch.text(data),
        text = MidnightDispatch.text(data),
        code = data.code,
        job = jobs,
        coords = coords,
    })
    return true
end

return dispatch
