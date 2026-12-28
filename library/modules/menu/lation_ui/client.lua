local ui = exports.lation_ui
local menu = {}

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
        if type(list[i]) == 'table' then
            ui:registerMenu(list[i])
        end
    end
end

function menu.Show(id)
    if id then
        ui:showMenu(id)
    end
end

function menu.Hide()
    ui:hideMenu()
end

function menu.GetOpen()
    return nil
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

menu.RegisterList = menu.Register
menu.ShowList = menu.Show
menu.HideList = menu.Hide
menu.GetOpenList = menu.GetOpen

function menu.SetListOptions()
    return false
end

return menu
