local inv = exports.one_inventory
local inventory = {}

function inventory.Items(itemName)
    if itemName then
        return inv:GetItemDefinition(itemName)
    end
    return inv:GetAllItemDefinitions()
end

function inventory.GetItemCount(item, metadata)
    return inv:GetItemCount(item, metadata) or 0
end

function inventory.HasItem(item, count, metadata)
    return inventory.GetItemCount(item, metadata) >= (count or 1)
end

function inventory.GetInventoryItems()
    return inv:GetInventoryItems() or {}
end

return InventoryApi.finish(inventory, 'one_inventory')
