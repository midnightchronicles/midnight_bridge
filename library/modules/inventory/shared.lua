local InventoryApi = {}

function InventoryApi.countMatching(items, item, metadata)
    local total = 0
    if type(items) ~= 'table' then
        return 0
    end
    for _, entry in pairs(items) do
        if type(entry) == 'table' and (entry.name or entry.item) == item and MidnightUtil.metadataMatches(MidnightUtil.itemMetadata(entry), metadata) then
            total = total + MidnightUtil.itemAmount(entry)
        end
    end
    return total
end

function InventoryApi.findSlot(items, slot)
    if type(items) ~= 'table' then
        return nil
    end
    local direct = items[slot] or items[tostring(slot)]
    if direct then
        return MidnightUtil.normalizeSlot(direct, slot)
    end
    for key, entry in pairs(items) do
        if type(entry) == 'table' and (entry.slot or entry.id or tonumber(key)) == slot then
            return MidnightUtil.normalizeSlot(entry, slot)
        end
    end
    return nil
end

function InventoryApi.finish(api, resourceName)
    api.GetResourceName = function()
        return resourceName
    end
    api.HasItem = api.HasItem or function(inv, item, count, metadata)
        return (api.GetItemCount(inv, item, metadata) or 0) >= (count or 1)
    end
    api.CanCarryItem = api.CanCarryItem or function()
        return true
    end
    api.SetMetadata = api.SetMetadata or function()
        return false
    end
    api.RegisterStash = api.RegisterStash or function()
        return false
    end
    api.OpenStash = api.OpenStash or function()
        return false
    end
    api.OpenPlayerInventory = api.OpenPlayerInventory or function()
        return false
    end
    api.GetSlot = api.GetSlot or function(inv, slot)
        return InventoryApi.findSlot(api.GetInventoryItems(inv), slot)
    end
    api.Items = api.Items or function()
        return {}
    end
    return api
end
