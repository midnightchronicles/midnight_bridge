local notify = {}

function notify.Show(data)
    exports.solaire_notify:Notify({
        type = data.type or 'info',
        title = data.title,
        message = data.description or '',
        duration = data.duration or 3000,
        position = data.position or 'top-right',
    })
end

return notify
