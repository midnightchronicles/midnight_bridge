local notify = {}

function notify.Show(data)
    exports['pNotify']:SendNotification({
        title = data.title,
        text = data.description or '',
        type = data.type or 'inform',
        timeout = data.duration or 3000,
        layout = data.position or 'centerRight',
    })
end

return notify
