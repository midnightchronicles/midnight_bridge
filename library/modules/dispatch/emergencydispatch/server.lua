dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data)
    job = jobs and jobs[1] or 'police'
    TriggerEvent('emergencydispatch:emergencycall:new', job, data and (data.description or data.title) or 'Alert', coords, true)
    return true
end

return dispatch
