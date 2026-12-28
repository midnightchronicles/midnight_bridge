local inputs = {}

local KINDS = {
    input = 'text',
    text = 'text',
    number = 'number',
    checkbox = 'checkbox',
    toggle = 'checkbox',
    select = 'select',
    textarea = 'textarea',
    slider = 'number',
    ['multi-select'] = 'select',
    color = 'color',
    date = 'date',
    time = 'time',
}

local function toFields(rows)
    local fields = {}
    for i = 1, #(rows or {}) do
        local row = rows[i]
        if type(row) == 'string' then
            row = { type = 'input', label = row }
        elseif type(row) ~= 'table' then
            row = {}
        end
        local kind = KINDS[row.type] or row.kind or 'text'
        fields[i] = {
            id = row.id or ('f' .. i),
            kind = kind,
            label = row.label,
            description = row.description,
            placeholder = row.placeholder,
            required = row.required,
            disabled = row.disabled,
            min = row.min,
            max = row.max,
            step = row.step,
            maxLength = row.maxLength or row.max,
            options = row.options,
            multiple = row.type == 'multi-select' or nil,
            value = kind == 'checkbox' and (row.checked == true or row.default == true) or row.default or row.value,
        }
    end
    return fields
end

function inputs.Open(heading, rows, options)
    local fields = toFields(rows)
    options = options or {}
    local values = exports.midnight_ui:input({
        header = heading,
        description = options.description,
        submit = options.submit,
        cancel = options.allowCancel ~= false,
        fields = fields,
    })
    if not values then
        return nil
    end

    local out = {}
    for i = 1, #fields do
        local value = values[fields[i].id]
        if fields[i].kind == 'number' then
            value = tonumber(value)
        elseif fields[i].kind == 'checkbox' then
            value = value == true
        elseif fields[i].multiple then
            value = type(value) == 'table' and value or {}
        elseif value == '' then
            value = nil
        end
        out[i] = value
    end
    return out
end

function inputs.Alert(data)
    return exports.midnight_ui:alert(data or {})
end

function inputs.Close()
    exports.midnight_ui:closeInput()
    exports.midnight_ui:closeAlert()
end

return inputs
