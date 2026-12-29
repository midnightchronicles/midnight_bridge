local inv = exports.one_inventory
local inventory = {}

function inventory.Items(itemName)
    if itemName then
        return inv:GetItemDefinition(itemName)
    end
    return inv:GetAllItemDefinitions()
end

-- Matched here so that only some of the metadata can be given, the same as on the server.
function inventory.GetItemCount(item, metadata)
    if metadata then
        return InventoryApi.countMatching(inventory.GetInventoryItems(), item, metadata)
    end
    return inv:GetItemCount(item) or 0
end

function inventory.HasItem(item, count, metadata)
    return inventory.GetItemCount(item, metadata) >= (count or 1)
end

function inventory.GetInventoryItems()
    return inv:GetInventoryItems() or {}
end

return InventoryApi.finish(inventory, 'one_inventory')
