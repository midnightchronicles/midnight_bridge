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

local function toQb(context)
    local rows = {
        { header = context.title or context.id or 'Menu', isMenuHeader = true },
    }
    local options = context.options or {}
    for i = 1, #options do
        local option = options[i]
        rows[#rows + 1] = {
            header = option.title or option.label or ('Option ' .. i),
            txt = option.description,
            icon = option.icon,
            disabled = option.disabled == true,
            params = {
                event = option.event,
                args = option.args,
                isServer = option.serverEvent ~= nil,
            },
        }
        if option.serverEvent then
            rows[#rows].params.event = option.serverEvent
        end
        if option.onSelect then
            rows[#rows].params.event = nil
            rows[#rows].action = option.onSelect
        end
    end
    return rows
end

function menu.Open(data)
    local contexts = asContexts(data)
    if contexts[1] then
        exports['qb-menu']:openMenu(toQb(contexts[1]))
        return contexts[1].id
    end
    return nil
end

function menu.Register(data)
    menu._pending = data
end

function menu.Show()
    if menu._pending then
        menu.Open(menu._pending)
    end
end

function menu.Hide()
    exports['qb-menu']:closeMenu()
end

function menu.Close()
    menu.Hide()
end

function menu.GetOpen()
    return nil
end

menu.RegisterList = menu.Register
menu.ShowList = menu.Show
menu.HideList = menu.Hide
menu.GetOpenList = menu.GetOpen

function menu.SetListOptions()
    return false
end

return menu
