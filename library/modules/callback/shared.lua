-- A function passed in from another resource arrives as a callable table, not a function.
local function toFunction(value)
    if type(value) == 'function' then
        return value
    end
    local meta = type(value) == 'table' and getmetatable(value)
    if type(meta) == 'table' and meta.__call then
        return function(...)
            return value(...)
        end
    end
    return nil
end
