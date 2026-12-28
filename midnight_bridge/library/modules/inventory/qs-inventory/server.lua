inventory = {}
inventory.qs = exports['qs-inventory']
inventory.stashes = {}

function inventory.isPlayer(id)
    return type(id) == 'number'
end

function inventory.itemsOf(id)
    if inventory.isPlayer(id) then
        return inventory.qs:GetInventory(id) or {}
    end
    return inventory.qs:GetStashItems(id) or {}
end

function inventory.Items(itemName)
    if inventory.qs.GetItemList then
        list = inventory.qs:GetItemList() or {}
        return itemName and list[itemName] or list
    end
    return itemName and { name = itemName } or {}
end

function inventory.AddItem(id, item, count, metadata, slot)
    if inventory.isPlayer(id) and inventory.qs.CanCarryItem and inventory.qs:CanCarryItem(id, item, count) == false then
        return false
    end
    if inventory.isPlayer(id) then
        return inventory.qs:AddItem(id, item, count, slot, metadata) and true or false
    end
    stash = inventory.stashes[id] or { slots = 50, maxWeight = 100000 }
    return inventory.qs:AddItemIntoStash(id, item, count, slot, metadata, stash.slots, stash.maxWeight) ~= false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    if not slot and metadata then
        for key, entry in pairs(inventory.itemsOf(id)) do
            if entry.name == item and MidnightUtil.metadataMatches(MidnightUtil.itemMetadata(entry), metadata) then
                slot = entry.slot or tonumber(key)
                break
            end
        end
    end
    if inventory.isPlayer(id) then
        return inventory.qs:RemoveItem(id, item, count, slot, metadata) and true or false
    end
    stash = inventory.stashes[id] or { slots = 50, maxWeight = 100000 }
    return inventory.qs:RemoveItemIntoStash(id, item, count, slot, stash.slots, stash.maxWeight) ~= false
end

function inventory.GetInventoryItems(id)
    return inventory.itemsOf(id)
end

function inventory.GetItemCount(id, item, metadata)
    if inventory.isPlayer(id) and not metadata and inventory.qs.GetItemTotalAmount then
        return inventory.qs:GetItemTotalAmount(id, item) or 0
    end
    return InventoryApi.countMatching(inventory.itemsOf(id), item, metadata)
end

function inventory.GetSlot(id, slot)
    return InventoryApi.findSlot(inventory.itemsOf(id), slot)
end

function inventory.SetMetadata(id, slot, metadata)
    if not inventory.isPlayer(id) then
        return false
    end
    return inventory.qs:SetItemMetadata(id, slot, metadata) ~= false
end

function inventory.CanCarryItem(id, item, count)
    if inventory.isPlayer(id) and inventory.qs.CanCarryItem then
        return inventory.qs:CanCarryItem(id, item, count) == true
    end
    return true
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups)
    inventory.stashes[id] = {
        label = label or id,
        slots = slots or 50,
        maxWeight = maxWeight or 100000,
        owner = owner,
        groups = groups,
    }
    return true
end

function inventory.OpenStash(src, id)
    stash = inventory.stashes[id] or { slots = 50, maxWeight = 100000 }
    inventory.qs:RegisterStash(src, id, stash.slots, stash.maxWeight)
    return true
end

return InventoryApi.finish(inventory, 'qs-inventory')
