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
    local getItemList = InventoryApi.optional(inventory.qs, 'GetItemList')
    if getItemList then
        list = getItemList(inventory.qs) or {}
        if itemName then
            return list[itemName]
        end
        return list
    end
    return itemName and { name = itemName } or {}
end

function inventory.AddItem(id, item, count, metadata, slot)
    local canCarryItem = inventory.isPlayer(id) and InventoryApi.optional(inventory.qs, 'CanCarryItem')
    if canCarryItem and canCarryItem(inventory.qs, id, item, count) == false then
        return false
    end
    if inventory.isPlayer(id) then
        return inventory.qs:AddItem(id, item, count, slot, metadata) and true or false
    end
    stash = inventory.stashes[id] or { slots = 50, maxWeight = 100000 }
    return inventory.qs:AddItemIntoStash(id, item, count, slot, metadata, stash.slots, stash.maxWeight) ~= false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    local function remove(amount, fromSlot, itemMetadata)
        if inventory.isPlayer(id) then
            return inventory.qs:RemoveItem(id, item, amount, fromSlot, itemMetadata) and true or false
        end
        local stash = inventory.stashes[id] or { slots = 50, maxWeight = 100000 }
        return inventory.qs:RemoveItemIntoStash(id, item, amount, fromSlot, stash.slots, stash.maxWeight) ~= false
    end

    if metadata then
        local plan = InventoryApi.planRemoval(inventory.itemsOf(id), item, count, metadata, slot)
        return InventoryApi.runRemoval(plan, function(part)
            return remove(part.count, part.slot, metadata)
        end, function(part)
            inventory.AddItem(id, item, part.count, part.metadata, part.slot)
        end)
    end
    return remove(count, slot)
end

function inventory.GetInventoryItems(id)
    return inventory.itemsOf(id)
end

function inventory.GetItemCount(id, item, metadata)
    local getTotal = inventory.isPlayer(id) and not metadata and InventoryApi.optional(inventory.qs, 'GetItemTotalAmount')
    if getTotal then
        return getTotal(inventory.qs, id, item) or 0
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
    local canCarryItem = inventory.isPlayer(id) and InventoryApi.optional(inventory.qs, 'CanCarryItem')
    if canCarryItem then
        return canCarryItem(inventory.qs, id, item, count) == true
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
