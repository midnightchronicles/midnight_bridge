local inputs = {}

function inputs.Open(heading, rows, options)
    return lib.inputDialog(heading, rows, options)
end

function inputs.Alert(data)
    data = data or {}
    return lib.alertDialog({
        header = data.header,
        content = data.content,
        centered = data.centered,
        cancel = data.cancel,
        labels = data.labels,
        size = data.size,
    })
end

function inputs.Close()
    if lib.closeAlertDialog then
        lib.closeAlertDialog()
    end
    if lib.closeInputDialog then
        lib.closeInputDialog()
    end
end

return inputs
