inventory = {}
inventory.core = exports['core_inventory']
inventory.stashes = {}

function inventory.resolveInv(id)
    if type(id) ~= 'string' then
        return id
    end
    if id:sub(1, 6) == 'stash-' then
        return id
    end
    return ('stash-%s'):format((id:gsub(' ', '')))
end

function inventory.itemsOf(id)
    data = inventory.core:getInventory(inventory.resolveInv(id))
    if type(data) ~= 'table' then
        return {}
    end
    return data.content or data.items or data
end

function inventory.Items(itemName)
    list = inventory.core:getItemsList() or {}
    if itemName then
        return list[itemName]
    end
    return list
end

function inventory.AddItem(id, item, count, metadata)
    inventoryType = type(id) == 'string' and 'stash' or nil
    return inventory.core:addItem(inventory.resolveInv(id), item, count or 1, metadata, inventoryType) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    count = count or 1
    if slot or metadata then
        local plan = InventoryApi.planRemoval(inventory.itemsOf(id), item, count, metadata, slot)
        return InventoryApi.runRemoval(plan, function(part)
            return inventory.core:removeItemExact(inventory.resolveInv(id), part.key, part.count)
        end, function(part)
            inventory.AddItem(id, item, part.count, part.metadata)
        end)
    end
    inventoryType = type(id) == 'string' and 'stash' or nil
    return inventory.core:removeItem(inventory.resolveInv(id), item, count, inventoryType) and true or false
end

function inventory.GetInventoryItems(id)
    return inventory.itemsOf(id)
end

function inventory.GetItemCount(id, item, metadata)
    local getItemCount = not metadata and InventoryApi.optional(inventory.core, 'getItemCount')
    if getItemCount then
        return getItemCount(inventory.core, inventory.resolveInv(id), item) or 0
    end
    return InventoryApi.countMatching(inventory.itemsOf(id), item, metadata)
end

function inventory.HasItem(id, item, count, metadata)
    if metadata then
        return inventory.GetItemCount(id, item, metadata) >= (count or 1)
    end
    return inventory.core:hasItem(inventory.resolveInv(id), item, count or 1) == true
end

function inventory.GetSlot(id, slot)
    return inventory.core:getItemBySlot(inventory.resolveInv(id), slot)
end

function inventory.SetMetadata(id, slot, metadata)
    inventory.core:setMetadata(inventory.resolveInv(id), slot, metadata)
    return true
end

function inventory.CanCarryItem(id, item, count, metadata)
    return inventory.core:canCarry(inventory.resolveInv(id), item, count or 1, metadata) ~= false
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups)
    inventory.stashes[id] = { label = label, slots = slots, maxWeight = maxWeight, owner = owner, groups = groups }
    return true
end

function inventory.OpenStash(src, id)
    stash = inventory.stashes[id]
    inventory.core:openInventory(src, inventory.resolveInv(id), 'stash', stash and stash.label, nil, true)
    return true
end

return InventoryApi.finish(inventory, 'core_inventory')
