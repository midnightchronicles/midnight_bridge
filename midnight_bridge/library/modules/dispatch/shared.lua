MidnightDispatch = MidnightDispatch or {}

function MidnightDispatch.blip(blip, data)
    blip = type(blip) == 'table' and blip or {}
    data = type(data) == 'table' and data or {}
    return {
        sprite = blip.sprite or blip.id,
        scale = blip.scale or blip.size,
        colour = blip.colour or blip.color,
        color = blip.color or blip.colour,
        text = blip.text or blip.label or data.title,
        length = blip.length or data.length,
        flash = blip.flash,
        radius = blip.radius,
    }
end

function MidnightDispatch.seconds(data, blip, fallback)
    data = type(data) == 'table' and data or {}
    blip = type(blip) == 'table' and blip or {}
    local raw = tonumber(data.time or data.length or blip.length)
    if not raw then
        return fallback or 180
    end
    if raw <= 30 then
        return math.floor(raw * 60)
    end
    return math.floor(raw)
end

function MidnightDispatch.text(data)
    data = type(data) == 'table' and data or {}
    return data.description or data.message or data.title or data.code or 'Dispatch'
end
