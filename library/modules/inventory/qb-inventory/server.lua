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
    if inventory.qbi.GetPlayerInventory then
        return inventory.qbi:GetPlayerInventory(src) or {}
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
    if not slot and metadata then
        items = inventory.isPlayer(id) and inventory.playerItems(id) or inventory.stashItems(id)
        for key, entry in pairs(items) do
            if entry.name == item and MidnightUtil.metadataMatches(MidnightUtil.itemMetadata(entry), metadata) then
                slot = entry.slot or tonumber(key)
                break
            end
        end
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
    if inventory.isPlayer(id) and not metadata and inventory.qbi.GetItemCount then
        return inventory.qbi:GetItemCount(id, item) or 0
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
    if inventory.qbi.CanAddItem then
        return inventory.qbi:CanAddItem(id, item, count) ~= false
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
