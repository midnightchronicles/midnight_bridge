local notify = {}

function notify.Show(data)
    exports.midnight_ui:notify({
        title = data.title,
        description = data.description,
        type = data.type or 'inform',
        duration = data.duration or 3500,
        position = data.position,
        icon = data.icon,
        iconColor = data.iconColor,
        id = data.id,
        actions = data.actions,
        keys = data.keys,
        onAction = data.onAction,
    })
end

return notify
