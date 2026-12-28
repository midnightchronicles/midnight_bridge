local notify = {}

function notify.Show(data)
    lib.notify({
        title = data.title,
        description = data.description,
        type = data.type or 'inform',
        duration = data.duration or 3000,
        position = data.position,
        icon = data.icon,
    })
end

return notify
