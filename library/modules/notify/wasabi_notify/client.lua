local notify = {}

function notify.Show(data)
    exports.wasabi_notify:notify(data.type or 'inform', data.description or '', data.duration or 3000, data.title)
end

return notify
