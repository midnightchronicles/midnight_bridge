inventory = {}
inventory.jaksam = exports['jaksam_inventory']

function inventory.Items(itemName)
    if itemName then
        return inventory.jaksam:getStaticItem(itemName)
    end
    return inventory.jaksam:getStaticItemsList()
end

function inventory.AddItem(id, item, count, metadata, slot)
    return inventory.jaksam:addItem(id, item, count or 1, metadata, slot) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    return inventory.jaksam:removeItem(id, item, count or 1, metadata, slot) and true or false
end

function inventory.GetItemCount(id, item, metadata)
    return inventory.jaksam:getTotalItemAmount(id, item, metadata) or 0
end

function inventory.HasItem(id, item, count, metadata)
    if metadata then
        return inventory.GetItemCount(id, item, metadata) >= (count or 1)
    end
    return inventory.jaksam:hasItem(id, item, count or 1) == true
end

function inventory.GetInventoryItems(id)
    data = inventory.jaksam:getInventory(id)
    return data and data.items or {}
end

function inventory.GetSlot(id, slot)
    return inventory.jaksam:getItemFromSlot(id, slot)
end

function inventory.SetMetadata(id, slot, metadata)
    return inventory.jaksam:setItemMetadataInSlot(id, slot, metadata)
end

function inventory.CanCarryItem(id, item, count)
    return inventory.jaksam:canCarryItem(id, item, count or 1) ~= false
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups, coords)
    options = {
        id = id,
        label = label or id,
        maxSlots = slots,
        maxWeight = maxWeight,
        coords = coords,
        isPrivate = owner == true,
    }
    if type(groups) == 'table' then
        options.allowedJobs = groups
    end
    if type(owner) == 'string' and owner ~= '' then
        options.allowedIdentifiers = { [owner] = true }
        options.isPrivate = false
    end
    return inventory.jaksam:registerStash(options) ~= false
end

function inventory.OpenStash(src, id)
    inventory.jaksam:forceOpenInventory(src, id)
    return true
end

return InventoryApi.finish(inventory, 'jaksam_inventory')
