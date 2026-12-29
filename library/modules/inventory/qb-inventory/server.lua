inventory = {}
inventory.qbi = exports['qb-inventory']

function inventory.isPlayer(id)
    return type(id) == 'number'
end

function inventory.stashItems(id)
    stash = inventory.qbi:GetInventory(id)
    return stash and stash.items or {}
end

function inventory.playerItems(src)
    local getPlayerInventory = InventoryApi.optional(inventory.qbi, 'GetPlayerInventory')
    if getPlayerInventory then
        return getPlayerInventory(inventory.qbi, src) or {}
    end
    items = {}
    for slot = 1, 80 do
        entry = inventory.qbi:GetItemBySlot(src, slot)
        if entry then
            items[slot] = entry
        end
    end
    return items
end

function inventory.Items(itemName)
    items = nil
    if GetResourceState('qb-core') == 'started' then
        items = exports['qb-core']:GetCoreObject().Shared.Items
    elseif GetResourceState('qbx_core') == 'started' then
        core = exports.qbx_core:GetCoreObject()
        items = core and core.Shared and core.Shared.Items
    end
    items = items or {}
    if itemName then
        return items[itemName]
    end
    return items
end

function inventory.AddItem(id, item, count, metadata, slot)
    if not inventory.isPlayer(id) then
        return inventory.qbi:AddItem(id, item, count, slot, metadata, 'midnight_bridge') and true or false
    end
    return inventory.qbi:AddItem(id, item, count, slot, metadata, 'midnight_bridge') and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    if metadata then
        local plan = InventoryApi.planRemoval(inventory.GetInventoryItems(id), item, count, metadata, slot)
        return InventoryApi.runRemoval(plan, function(part)
            return inventory.qbi:RemoveItem(id, item, part.count, part.slot, 'midnight_bridge')
        end, function(part)
            inventory.AddItem(id, item, part.count, part.metadata, part.slot)
        end)
    end
    return inventory.qbi:RemoveItem(id, item, count, slot, 'midnight_bridge') and true or false
end

function inventory.GetInventoryItems(id)
    if inventory.isPlayer(id) then
        return inventory.playerItems(id)
    end
    return inventory.stashItems(id)
end

function inventory.GetItemCount(id, item, metadata)
    local getItemCount = inventory.isPlayer(id) and not metadata and InventoryApi.optional(inventory.qbi, 'GetItemCount')
    if getItemCount then
        return getItemCount(inventory.qbi, id, item) or 0
    end
    return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, metadata)
end

function inventory.GetSlot(id, slot)
    if inventory.isPlayer(id) then
        return inventory.qbi:GetItemBySlot(id, slot)
    end
    return InventoryApi.findSlot(inventory.stashItems(id), slot)
end

function inventory.SetMetadata(id, slot, metadata)
    if not inventory.isPlayer(id) then
        return false
    end
    entry = inventory.qbi:GetItemBySlot(id, slot)
    if not entry or not entry.name then
        return false
    end
    return inventory.qbi:SetItemData(id, entry.name, 'info', metadata, slot) ~= false
end

function inventory.CanCarryItem(id, item, count)
    local canAddItem = InventoryApi.optional(inventory.qbi, 'CanAddItem')
    if canAddItem then
        return canAddItem(inventory.qbi, id, item, count) ~= false
    end
    return true
end

function inventory.RegisterStash(id, label, slots, maxWeight)
    inventory.qbi:CreateInventory(id, {
        label = label,
        slots = slots,
        maxweight = maxWeight,
    })
    return true
end

function inventory.OpenStash(src, id)
    inventory.qbi:OpenInventory(src, id)
    return true
end

function inventory.OpenPlayerInventory(src, target)
    inventory.qbi:OpenInventoryById(src, target)
    return true
end

return InventoryApi.finish(inventory, 'qb-inventory')
