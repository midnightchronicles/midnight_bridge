local callback = {}

function callback.Register(name, handler)
    lib.callback.register(name, handler)
end

function callback.Await(name, src, ...)
    return lib.callback.await(name, src, ...)
end

function callback.Trigger(target, name, cb, ...)
    local handler = toFunction(cb)
    if handler then
        lib.callback(name, target, handler, ...)
        return
    end
    return lib.callback.await(name, target, ...)
end

return callback
