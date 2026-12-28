inventory = {}
inventory.tgi = exports['tgiann-inventory']

function inventory.isStash(id)
    return type(id) ~= 'number'
end

function inventory.Items(itemName)
    return inventory.tgi:Items(itemName)
end

function inventory.AddItem(id, item, count, metadata, slot)
    count = count or 1
    if inventory.isStash(id) then
        return inventory.tgi:AddItemToSecondaryInventory('stash', id, item, count, slot, metadata) and true or false
    end
    return inventory.tgi:AddItem(id, item, count, slot, metadata) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    count = count or 1
    if inventory.isStash(id) then
        return inventory.tgi:RemoveItemFromSecondaryInventory('stash', id, item, count, slot, metadata) and true or false
    end
    return inventory.tgi:RemoveItem(id, item, count, slot, metadata) and true or false
end

function inventory.GetInventoryItems(id)
    if inventory.isStash(id) then
        return inventory.tgi:GetSecondaryInventoryItems('stash', id) or {}
    end
    return inventory.tgi:GetPlayerItems(id) or {}
end

function inventory.GetItemCount(id, item, metadata)
    if inventory.isStash(id) then
        stashItem = inventory.tgi:GetItemByNameFromSecondaryInventory('stash', id, item, metadata)
        return stashItem and (stashItem.amount or stashItem.count or 0) or 0
    end
    if metadata then
        return inventory.tgi:GetItem(id, item, metadata, true) or 0
    end
    return inventory.tgi:GetItemCount(id, item) or 0
end

function inventory.HasItem(id, item, count, metadata)
    if inventory.isStash(id) or metadata then
        return inventory.GetItemCount(id, item, metadata) >= (count or 1)
    end
    return inventory.tgi:HasItem(id, item, count or 1) == true
end

function inventory.GetSlot(id, slot)
    if inventory.isStash(id) then
        return InventoryApi.findSlot(inventory.GetInventoryItems(id), slot)
    end
    return inventory.tgi:GetItemBySlot(id, slot)
end

function inventory.SetMetadata(id, slot, metadata)
    if inventory.isStash(id) then
        return false
    end
    entry = inventory.tgi:GetItemBySlot(id, slot)
    if not entry or not entry.name then
        return false
    end
    inventory.tgi:UpdateItemMetadata(id, entry.name, slot, metadata)
    return true
end

function inventory.CanCarryItem(id, item, count)
    if inventory.isStash(id) then
        return true
    end
    return inventory.tgi:CanCarryItem(id, item, count or 1) ~= false
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups, coords)
    return inventory.tgi:RegisterStash(id, label, slots, maxWeight, owner, groups, coords) ~= false
end

function inventory.OpenStash(src, id)
    inventory.tgi:ForceOpenInventory(src, 'stash', id)
    return true
end

return InventoryApi.finish(inventory, 'tgiann-inventory')
