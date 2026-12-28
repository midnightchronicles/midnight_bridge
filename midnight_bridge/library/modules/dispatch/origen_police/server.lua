dispatch = {}

function dispatch.alertFor(job, coords, data)
    data = data or {}
    return {
        coords = coords,
        title = data.title or data.code or MidnightDispatch.text(data),
        type = data.type or data.alertType or 'GENERAL',
        message = MidnightDispatch.text(data),
        job = job,
        metadata = data.metadata,
    }
end

function dispatch.SendAlert(_, jobs, coords, data)
    jobs = jobs or {}
    for index = 1, #jobs do
        exports['origen_police']:SendAlert(dispatch.alertFor(jobs[index], coords, data))
    end
    return true
end

return dispatch
