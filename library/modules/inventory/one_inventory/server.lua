inventory = {}
inventory.inv = exports.one_inventory
inventory.stashes = {}

function inventory.resolveInv(id)
    if type(id) == 'number' then
        return id
    end
    if type(id) ~= 'string' then
        return id
    end
    if id:find(':', 1, true) then
        return id
    end
    return ('stash:%s'):format(id)
end


function inventory.Items(itemName)
    if itemName then
        return inventory.inv:GetItemDefinition(itemName)
    end
    return inventory.inv:GetAllItemDefinitions()
end

function inventory.AddItem(id, item, count, metadata, slot)
    return inventory.inv:AddItem(inventory.resolveInv(id), item, count, metadata, slot) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    return inventory.inv:RemoveItem(inventory.resolveInv(id), item, count, metadata, slot) and true or false
end

function inventory.GetItemCount(id, item, metadata)
    return inventory.inv:GetItemCount(inventory.resolveInv(id), item, metadata) or 0
end

function inventory.HasItem(id, item, count, metadata)
    if inventory.inv.HasItem then
        return inventory.inv:HasItem(inventory.resolveInv(id), item, count, metadata) == true
    end
    return inventory.GetItemCount(id, item, metadata) >= (count or 1)
end

function inventory.CanCarryItem(id, item, count)
    return inventory.inv:CanCarryItem(inventory.resolveInv(id), item, count) ~= false
end

function inventory.GetInventoryItems(id)
    return inventory.inv:GetInventoryItems(inventory.resolveInv(id)) or {}
end

function inventory.GetSlot(id, slot)
    return inventory.inv:GetSlot(inventory.resolveInv(id), slot)
end

function inventory.SetMetadata(id, slot, metadata)
    return inventory.inv:SetItemMetadata(inventory.resolveInv(id), slot, metadata)
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups)
    inventory.stashes[id] = {
        id = id,
        label = label or id,
        slots = slots,
        maxWeight = maxWeight,
        owner = owner,
        groups = groups,
    }
    return true
end

function inventory.OpenStash(src, id)
    stash = inventory.stashes[id] or { id = id }
    return inventory.inv:OpenInventory(src, 'stash', stash) ~= false
end

function inventory.OpenPlayerInventory(src, target)
    return inventory.inv:OpenInventory(src, 'player', target) ~= false
end

return InventoryApi.finish(inventory, 'one_inventory')
