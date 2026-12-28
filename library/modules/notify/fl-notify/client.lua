local notify = {}
local typeMap = {
    error = 1,
    success = 2,
    inform = 3,
    info = 3,
    warning = 3,
}

function notify.Show(data)
    local notifyType = typeMap[data.type or 'inform'] or 3
    exports['FL-Notify']:Notify(data.title, '', data.description or '', data.duration or 3000, notifyType, 0)
end

return notify
