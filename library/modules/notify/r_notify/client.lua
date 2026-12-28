local notify = {}

function notify.Show(data)
    exports.r_notify:notify({
        title = data.title,
        content = data.description or '',
        type = data.type or 'inform',
        duration = data.duration or 3000,
        position = data.position or 'top-right',
    })
end

return notify
