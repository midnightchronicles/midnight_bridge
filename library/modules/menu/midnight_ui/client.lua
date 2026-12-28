local menu = {}

local function asContexts(data)
    if type(data) ~= 'table' then
        return {}
    end
    if data[1] and data.id == nil then
        return data
    end
    return { data }
end

function menu.Register(data)
    local contexts = asContexts(data)
    for i = 1, #contexts do
        exports.midnight_ui:registerContext(contexts[i])
    end
end

function menu.Show(id)
    exports.midnight_ui:showContext(id)
end

function menu.Hide(runOnExit)
    exports.midnight_ui:hideContext(runOnExit)
end

function menu.GetOpen()
    return exports.midnight_ui:getOpenContextMenu()
end

function menu.Open(data)
    local contexts = asContexts(data)
    local openId
    for i = 1, #contexts do
        exports.midnight_ui:registerContext(contexts[i])
        openId = openId or contexts[i].id
    end
    if openId then
        exports.midnight_ui:showContext(openId)
    end
    return openId
end

function menu.Close()
    menu.Hide()
end

function menu.RegisterList(data, cb)
    return exports.midnight_ui:registerMenu(data, cb)
end

function menu.ShowList(id)
    exports.midnight_ui:showMenu(id)
end

function menu.HideList(runOnClose)
    exports.midnight_ui:hideMenu(runOnClose)
end

function menu.GetOpenList()
    return exports.midnight_ui:getOpenMenu()
end

function menu.SetListOptions(id, options, index)
    return exports.midnight_ui:setMenuOptions(id, options, index)
end

return menu
