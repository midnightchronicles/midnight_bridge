inventory = {}
inventory.mInv = exports['m-Inventory']

function inventory.Items(itemName)
    return inventory.mInv:Items(itemName)
end

function inventory.AddItem(id, item, count, metadata, slot)
    return inventory.mInv:AddItem(id, item, count, metadata, slot) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    return inventory.mInv:RemoveItem(id, item, count, metadata, slot) and true or false
end

function inventory.GetItemCount(id, item, metadata)
    if metadata and inventory.mInv.Search then
        return inventory.mInv:Search(id, 'count', item, metadata) or 0
    end
    return inventory.mInv:GetItemCount(id, item) or 0
end

function inventory.HasItem(id, item, count, metadata)
    if metadata then
        return inventory.GetItemCount(id, item, metadata) >= (count or 1)
    end
    if inventory.mInv.HasItem then
        return inventory.mInv:HasItem(id, item, count or 1) == true
    end
    return inventory.GetItemCount(id, item) >= (count or 1)
end

function inventory.CanCarryItem(id, item, count, metadata)
    return inventory.mInv:CanCarryItem(id, item, count, metadata) ~= false
end

function inventory.GetInventoryItems(id)
    return inventory.mInv:GetInventoryItems(id) or {}
end

function inventory.GetSlot(id, slot)
    return inventory.mInv:GetSlot(id, slot)
end

function inventory.SetMetadata(id, slot, metadata)
    return inventory.mInv:SetMetadata(id, slot, metadata)
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups, coords)
    return inventory.mInv:RegisterStash(id, label, slots, maxWeight, owner, groups, coords) ~= false
end

function inventory.OpenStash(src, id)
    return inventory.mInv:openInventory(src, 'stash', id) ~= false
end

return InventoryApi.finish(inventory, 'm-Inventory')
