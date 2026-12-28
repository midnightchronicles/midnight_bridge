inputs = {}

function inputs.Open(src, heading, rows, options)
    src = tonumber(src)
    if not src or GetResourceState('midnight_ui') ~= 'started' then
        return nil
    end
    options = options or {}
    fields = {}
    for i = 1, #(rows or {}) do
        row = rows[i]
        if type(row) == 'string' then
            row = { label = row }
        end
        fields[i] = {
            id = row.id or ('f' .. i),
            kind = row.kind or 'text',
            label = row.label,
            value = row.default or row.value,
        }
    end
    values = exports.midnight_ui:input(src, {
        header = heading,
        description = options.description,
        fields = type(heading) == 'table' and heading.fields or fields,
    })
    return values
end

function inputs.Alert(src, data)
    src = tonumber(src)
    if not src or GetResourceState('midnight_ui') ~= 'started' then
        return nil
    end
    return exports.midnight_ui:alert(src, data or {})
end

function inputs.Close()
    return false
end

return inputs
