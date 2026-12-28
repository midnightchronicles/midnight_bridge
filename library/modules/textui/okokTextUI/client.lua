local textui = {}
local open = false

function textui.Show(text, options)
    if not text then
        return
    end
    options = options or {}
    local color = 'lightblue'
    if options.type == 'success' then
        color = 'lightgreen'
    elseif options.type == 'error' or options.type == 'warning' then
        color = 'lightred'
    end
    local position = 'right'
    if options.position and (options.position:find('left', 1, true) or options.position == 'center-left') then
        position = 'left'
    end
    exports['okokTextUI']:Open(text, color, position, options.sound and true or false)
    open = true
end

function textui.Hide()
    exports['okokTextUI']:Close()
    open = false
end

function textui.IsOpen()
    return open
end

return textui
