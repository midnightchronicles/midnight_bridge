local inputs = {}

function inputs.Open(heading, rows)
    local qbRows = {}
    for i = 1, #(rows or {}) do
        local row = rows[i]
        if type(row) == 'string' then
            qbRows[#qbRows + 1] = { text = row, name = tostring(i), type = 'text', isRequired = false }
        else
            local fieldType = 'text'
            if row.type == 'number' then
                fieldType = 'number'
            elseif row.type == 'select' then
                fieldType = 'select'
            elseif row.type == 'checkbox' or row.type == 'toggle' then
                fieldType = 'checkbox'
            end
            qbRows[#qbRows + 1] = {
                text = row.label or row.text or ('Field ' .. i),
                name = row.name or tostring(i),
                type = fieldType,
                isRequired = row.required == true,
                default = row.default,
                options = row.options,
            }
        end
    end

    local result = exports['qb-input']:ShowInput({
        header = heading,
        submitText = 'Submit',
        inputs = qbRows,
    })
    if not result then
        return nil
    end

    local values = {}
    for i = 1, #qbRows do
        values[i] = result[qbRows[i].name]
    end
    return values
end

function inputs.Alert(data)
    data = data or {}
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
    if lib and lib.closeAlertDialog then
        lib.closeAlertDialog()
    end
    if lib and lib.closeInputDialog then
        lib.closeInputDialog()
    end
end

return inputs
