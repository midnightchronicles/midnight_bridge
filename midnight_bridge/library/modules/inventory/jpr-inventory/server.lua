inventory = {}
inventory.jpr = exports['jpr-inventory']
inventory.stashes = {}

function inventory.Items(itemName)
    items = {}
    if GetResourceState('qb-core') == 'started' then
        items = exports['qb-core']:GetCoreObject().Shared.Items or {}
    end
    if itemName then
        return items[itemName]
    end
    return items
end

function inventory.AddItem(id, item, count, metadata, slot)
    if inventory.CanCarryItem(id, item, count) == false then
        return false
    end
    return inventory.jpr:AddItem(id, item, count, slot, metadata, 'midnight_bridge') and true or false
end

function inventory.RemoveItem(id, item, count, _, slot)
    return inventory.jpr:RemoveItem(id, item, count, slot, 'midnight_bridge') and true or false
end

function inventory.GetSlot(id, slot)
    return inventory.jpr:GetItemBySlot(id, slot)
end

function inventory.GetInventoryItems(id)
    items = {}
    for slot = 1, 80 do
        entry = inventory.jpr:GetItemBySlot(id, slot)
        if entry then
            items[#items + 1] = entry
        end
    end
    return items
end

function inventory.GetItemCount(id, item, metadata)
    return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, metadata)
end

function inventory.HasItem(id, item, count)
    if inventory.jpr.HasItem then
        return inventory.jpr:HasItem(id, item, count or 1) == true
    end
    return inventory.GetItemCount(id, item) >= (count or 1)
end

function inventory.CanCarryItem(id, item, count)
    if inventory.jpr.CanCarryItem then
        return inventory.jpr:CanCarryItem(id, item, count) ~= false
    end
    return true
end

function inventory.RegisterStash(id, label, slots, maxWeight)
    inventory.stashes[id] = { label = label, slots = slots or 50, weight = maxWeight or 100000 }
    return true
end

function inventory.OpenStash(src, id)
    stash = inventory.stashes[id] or { slots = 50, weight = 100000 }
    TriggerClientEvent('jpr-inventory:client:openStash', src, id, stash)
    return true
end

return InventoryApi.finish(inventory, 'jpr-inventory')
