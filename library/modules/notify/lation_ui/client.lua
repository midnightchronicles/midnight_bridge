local notify = {}

function notify.Show(data)
    exports.lation_ui:notify({
        title = data.title,
        message = data.description,
        type = data.type or 'inform',
        duration = data.duration or 3000,
        position = data.position or 'top-right',
    })
end

return notify
