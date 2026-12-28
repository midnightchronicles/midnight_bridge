local menu = {}
local registered = {}

local function contextsOf(data)
    if type(data) ~= 'table' then
        return {}
    end
    if data.id ~= nil or data.title ~= nil or data.options ~= nil then
        return { data }
    end
    return data
end

function menu.Register(data)
    local list = contextsOf(data)
    for i = 1, #list do
        local context = list[i]
        if type(context) == 'table' and context.id then
            lib.registerContext(context)
            registered[context.id] = true
        end
    end
end

function menu.Show(id)
    if id then
        lib.showContext(id)
    end
end

function menu.Hide()
    lib.hideContext()
end

function menu.GetOpen()
    return lib.getOpenContextMenu and lib.getOpenContextMenu() or nil
end

function menu.Open(data)
    local list = contextsOf(data)
    menu.Register(list)
    local first = list[1]
    local id = first and first.id
    menu.Show(id)
    return id
end

function menu.Close()
    menu.Hide()
end

function menu.RegisterList(data, cb)
    if type(data) == 'table' and data.id then
        lib.registerMenu(data, cb)
        registered[data.id] = true
    end
end

function menu.ShowList(id)
    lib.showMenu(id)
end

function menu.HideList()
    lib.hideMenu()
end

function menu.GetOpenList()
    return lib.getOpenMenu and lib.getOpenMenu() or nil
end

function menu.SetListOptions(id, options, index)
    lib.setMenuOptions(id, options, index)
    return true
end

return menu
