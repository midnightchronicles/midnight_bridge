inventory = {}
inventory.ps = exports['ps-inventory']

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
    return inventory.ps:AddItem(id, item, count, slot, metadata, 'midnight_bridge') and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    -- ps-inventory does not check which item is in the slot it is given, so slots are checked here too.
    if metadata or slot then
        local plan = InventoryApi.planRemoval(inventory.GetInventoryItems(id), item, count, metadata, slot)
        return InventoryApi.runRemoval(plan, function(part)
            return inventory.ps:RemoveItem(id, item, part.count, part.slot, 'midnight_bridge')
        end, function(part)
            inventory.AddItem(id, item, part.count, part.metadata, part.slot)
        end)
    end
    return inventory.ps:RemoveItem(id, item, count, nil, 'midnight_bridge') and true or false
end

function inventory.GetInventoryItems(id)
    local getInventory = type(id) == 'number' and InventoryApi.optional(inventory.ps, 'GetInventory')
    if getInventory then
        return getInventory(inventory.ps, id) or {}
    end
    items = {}
    if type(id) == 'number' then
        for slot = 1, 80 do
            entry = inventory.ps:GetItemBySlot(id, slot)
            if entry then
                items[#items + 1] = entry
            end
        end
    end
    return items
end

function inventory.GetItemCount(id, item, metadata)
    local getItemCount = not metadata and type(id) == 'number' and InventoryApi.optional(inventory.ps, 'GetItemCount')
    if getItemCount then
        return getItemCount(inventory.ps, id, item) or 0
    end
    return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, metadata)
end

function inventory.HasItem(id, item, count, metadata)
    local hasItem = not metadata and InventoryApi.optional(inventory.ps, 'HasItem')
    if hasItem then
        return hasItem(inventory.ps, id, item, count or 1) == true
    end
    return inventory.GetItemCount(id, item, metadata) >= (count or 1)
end

function inventory.GetSlot(id, slot)
    return inventory.ps:GetItemBySlot(id, slot)
end

function inventory.OpenStash(src, id)
    inventory.ps:OpenInventory('stash', id, nil, src)
    return true
end

return InventoryApi.finish(inventory, 'ps-inventory')
