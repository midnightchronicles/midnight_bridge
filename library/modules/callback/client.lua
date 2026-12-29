local callback = {}

function callback.Register(name, handler)
    lib.callback.register(name, handler)
end

function callback.Await(name, ...)
    return lib.callback.await(name, false, ...)
end

function callback.Trigger(name, cb, ...)
    local handler = toFunction(cb)
    if handler then
        lib.callback(name, false, handler, ...)
        return
    end
    return lib.callback.await(name, false, ...)
end

return callback
