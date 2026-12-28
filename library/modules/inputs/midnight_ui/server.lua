inputs = {}

function inputs.toFields(rows)
    fields = {}
    for i = 1, #(rows or {}) do
        row = rows[i]
        if type(row) == 'string' then
            row = { type = 'input', label = row }
        elseif type(row) ~= 'table' then
            row = {}
        end
        fields[i] = {
            id = row.id or ('f' .. i),
            kind = row.kind or row.type or 'text',
            label = row.label,
            description = row.description,
            placeholder = row.placeholder,
            required = row.required,
            min = row.min,
            max = row.max,
            options = row.options,
            value = row.default or row.value,
        }
        if fields[i].kind == 'input' then
            fields[i].kind = 'text'
        end
    end
    return fields
end

function inputs.Open(src, heading, rows, options)
    src = tonumber(src)
    if not src then
        return nil
    end
    options = options or {}
    fields = type(heading) == 'table' and heading.fields or inputs.toFields(rows)
    payload = type(heading) == 'table' and heading or {
        header = heading,
        description = options.description,
        submit = options.submit,
        cancel = options.allowCancel ~= false,
        fields = fields,
    }
    values = exports.midnight_ui:input(src, payload)
    if not values or type(heading) == 'table' then
        return values
    end
    out = {}
    for i = 1, #fields do
        out[i] = values[fields[i].id]
    end
    return out
end

function inputs.Alert(src, data)
    src = tonumber(src)
    if not src then
        return nil
    end
    return exports.midnight_ui:alert(src, data or {})
end

function inputs.Close()
    return false
end

return inputs
