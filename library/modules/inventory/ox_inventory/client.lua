local ox = exports.ox_inventory
local inventory = {}

function inventory.Items(itemName)
    return ox:Items(itemName)
end

function inventory.GetItemCount(item, metadata)
    return ox:GetItemCount(item, metadata, false) or 0
end

function inventory.HasItem(item, count, metadata)
    return inventory.GetItemCount(item, metadata) >= (count or 1)
end

function inventory.GetInventoryItems()
    return ox:GetPlayerItems() or {}
end

return InventoryApi.finish(inventory, 'ox_inventory')
