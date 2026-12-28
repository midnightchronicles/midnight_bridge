dispatch = {}

function dispatch.SendAlert(_, jobs, coords, data, blip)
    data = data or {}
    mark = MidnightDispatch.blip(blip, data)
    seconds = MidnightDispatch.seconds(data, blip, 180)
    for i = 1, #jobs do
        exports['lb-tablet']:AddDispatch({
            priority = data.priority or 'medium',
            code = data.code or 'CALL',
            title = data.title or MidnightDispatch.text(data),
            description = data.description or data.title or '',
            location = {
                label = mark.text or '',
                coords = { x = coords.x, y = coords.y },
            },
            time = seconds,
            job = jobs[i],
            blip = {
                sprite = mark.sprite,
                color = mark.color,
                size = mark.scale,
                label = mark.text,
            },
        })
    end
    return true
end

return dispatch
