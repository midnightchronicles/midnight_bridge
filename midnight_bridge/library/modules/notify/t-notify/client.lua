local notify = {}

function notify.Show(data)
    exports['t-notify']:Alert({
        title = data.title,
        style = data.type or 'inform',
        message = data.description or '',
        duration = data.duration or 3000,
    })
end

return notify
