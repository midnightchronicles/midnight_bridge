local textui = {}
local serial = nil

function textui.Show(text, options)
    if not text then
        return
    end
    options = options or {}
    serial = exports['ZSX_UIV2']:TextUI(options.keybind or 'E', text, options.duration, function() end, function() end)
end

function textui.Hide()
    if serial then
        exports['ZSX_UIV2']:TextUI_Remove(serial, true)
        serial = nil
    end
end

function textui.IsOpen()
    return serial ~= nil
end

return textui
