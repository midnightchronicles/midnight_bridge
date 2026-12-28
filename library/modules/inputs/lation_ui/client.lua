local ui = exports.lation_ui
local inputs = {}

local function asOption(option)
    if type(option) ~= 'table' then
        return { value = option, label = tostring(option) }
    end
    return {
        value = option.value,
        label = option.label or tostring(option.value),
        disable = option.disable or option.disabled,
    }
end

local function asRow(row)
    if type(row) == 'string' then
        return { type = 'input', label = row }
    end
    row = type(row) == 'table' and row or {}
    local kind = row.type or 'input'
    if kind == 'toggle' then
        kind = 'checkbox'
    end
    local field = {
        type = kind,
        label = row.label,
        description = row.description,
        placeholder = row.placeholder,
        icon = row.icon,
        iconColor = row.iconColor,
        required = row.required,
        disabled = row.disabled,
        default = row.default ~= nil and row.default or row.checked,
        min = row.min,
        max = row.max,
        step = row.step,
        password = row.password,
    }
    if kind == 'select' or kind == 'multi-select' then
        field.options = {}
        for i = 1, #(row.options or {}) do
            field.options[i] = asOption(row.options[i])
        end
    end
    return field
end

function inputs.Open(heading, rows, options)
    local fields = {}
    for i = 1, #(rows or {}) do
        fields[i] = asRow(rows[i])
    end
    options = options or {}
    return ui:input({
        title = heading,
        options = fields,
        cancel = options.allowCancel ~= false,
    })
end

function inputs.Alert(data)
    data = data or {}
    if ui.alert then
        return ui:alert({
            header = data.header,
            content = data.content,
            cancel = data.cancel,
            labels = data.labels,
        })
    end
    if lib and lib.alertDialog then
        return lib.alertDialog({
            header = data.header,
            content = data.content,
            cancel = data.cancel,
            labels = data.labels,
            size = data.size,
        })
    end
    return 'cancel'
end

function inputs.Close()
    if ui.closeInput then
        ui:closeInput()
    end
    if lib and lib.closeAlertDialog then
        lib.closeAlertDialog()
    end
    if lib and lib.closeInputDialog then
        lib.closeInputDialog()
    end
end

return inputs
