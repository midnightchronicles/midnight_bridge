inventory = {}
inventory.origin = exports.origen_inventory

function inventory.Items(itemName)
    if not itemName then
        return {}
    end
    label = inventory.origin:getItemLabel(itemName)
    if not label then
        return nil
    end
    return { name = itemName, label = label }
end

function inventory.AddItem(id, item, count, metadata, slot)
    return inventory.origin:addItem(id, item, count or 1, slot, metadata) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    if not slot and metadata and inventory.origin.getItem then
        match = inventory.origin:getItem(id, item, metadata)
        slot = match and match.slot
    end
    return inventory.origin:removeItem(id, item, count or 1, slot) and true or false
end

function inventory.GetInventoryItems(id)
    return inventory.origin:getItems(id) or {}
end

function inventory.GetItemCount(id, item, metadata)
    if not metadata then
        return inventory.origin:getItemCount(id, item) or 0
    end
    return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, metadata)
end

function inventory.HasItem(id, item, count, metadata)
    if metadata then
        return inventory.GetItemCount(id, item, metadata) >= (count or 1)
    end
    return inventory.origin:HasItem(id, item, count or 1) == true
end

function inventory.GetSlot(id, slot)
    return inventory.origin:GetItemBySlot(id, slot)
end

function inventory.SetMetadata(id, slot, metadata)
    return inventory.origin:setMetadata(id, slot, metadata)
end

function inventory.CanCarryItem(id, item, count)
    return inventory.origin:canCarryItem(id, item, count or 1) ~= false
end

function inventory.RegisterStash(id, label, slots, maxWeight)
    inventory.origin:registerStash(id, {
        label = label,
        slots = slots,
        maxweight = maxWeight,
    })
    return true
end

function inventory.OpenStash(src, id)
    inventory.origin:OpenInventoryById(src, id)
    return true
end

return InventoryApi.finish(inventory, 'origen_inventory')
