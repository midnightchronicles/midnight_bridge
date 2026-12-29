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

function inventory.RemoveItem(id, item, count, metadata, slot)
    if metadata then
        local plan = InventoryApi.planRemoval(inventory.GetInventoryItems(id), item, count, metadata, slot)
        return InventoryApi.runRemoval(plan, function(part)
            return inventory.jpr:RemoveItem(id, item, part.count, part.slot, 'midnight_bridge')
        end, function(part)
            inventory.AddItem(id, item, part.count, part.metadata, part.slot)
        end)
    end
    return inventory.jpr:RemoveItem(id, item, count, slot, 'midnight_bridge') and true or false
end

function inventory.GetSlot(id, slot)
    return inventory.jpr:GetItemBySlot(id, slot)
end

function inventory.GetInventoryItems(id)
    items = {}
    -- GetItemBySlot only reads players.
    if type(id) ~= 'number' then
        return items
    end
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

function inventory.HasItem(id, item, count, metadata)
    local hasItem = not metadata and InventoryApi.optional(inventory.jpr, 'HasItem')
    if hasItem then
        return hasItem(inventory.jpr, id, item, count or 1) == true
    end
    return inventory.GetItemCount(id, item, metadata) >= (count or 1)
end

function inventory.CanCarryItem(id, item, count)
    local canCarryItem = InventoryApi.optional(inventory.jpr, 'CanCarryItem')
    if canCarryItem then
        return canCarryItem(inventory.jpr, id, item, count) ~= false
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
