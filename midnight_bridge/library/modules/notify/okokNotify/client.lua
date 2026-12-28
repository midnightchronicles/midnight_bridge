local notify = {}

function notify.Show(data)
    exports['okokNotify']:Alert(data.title, data.description or '', data.duration or 3000, data.type or 'inform', false)
end

return notify
