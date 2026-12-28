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
    if not lib or not lib.registerContext then
        return
    end
    local contexts = asContexts(data)
    for i = 1, #contexts do
        lib.registerContext(contexts[i])
    end
end

function menu.Show(id)
    if lib and lib.showContext then
        lib.showContext(id)
    end
end

function menu.Hide()
    if lib and lib.hideContext then
        lib.hideContext()
    end
end

function menu.GetOpen()
    return lib and lib.getOpenContextMenu and lib.getOpenContextMenu() or nil
end

function menu.Open(data)
    local contexts = asContexts(data)
    local openId
    for i = 1, #contexts do
        menu.Register(contexts[i])
        openId = openId or contexts[i].id
    end
    if openId then
        menu.Show(openId)
    end
    return openId
end

function menu.Close()
    menu.Hide()
end

function menu.RegisterList(data, cb)
    if lib and lib.registerMenu then
        lib.registerMenu(data, cb)
    end
end

function menu.ShowList(id)
    if lib and lib.showMenu then
        lib.showMenu(id)
    end
end

function menu.HideList()
    if lib and lib.hideMenu then
        lib.hideMenu()
    end
end

function menu.GetOpenList()
    return lib and lib.getOpenMenu and lib.getOpenMenu() or nil
end

function menu.SetListOptions(id, options, index)
    if lib and lib.setMenuOptions then
        lib.setMenuOptions(id, options, index)
        return true
    end
    return false
end

return menu
