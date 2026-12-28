inventory = {}

function inventory.getPlayer(src)
    src = tonumber(src)
    if not src then
        return nil
    end
    if GetResourceState('qbx_core') == 'started' then
        return exports.qbx_core:GetPlayer(src)
    end
    if GetResourceState('qb-core') == 'started' then
        return exports['qb-core']:GetCoreObject().Functions.GetPlayer(src)
    end
    return nil
end

function inventory.itemsOf(src)
    player = inventory.getPlayer(src)
    return player and player.PlayerData and player.PlayerData.items or {}
end

function inventory.Items(itemName)
    items = nil
    if GetResourceState('qbx_core') == 'started' then
        core = exports.qbx_core:GetCoreObject()
        items = core and core.Shared and core.Shared.Items
    elseif GetResourceState('qb-core') == 'started' then
        items = exports['qb-core']:GetCoreObject().Shared.Items
    end
    items = items or {}
    if itemName then
        return items[itemName]
    end
    return items
end

function inventory.AddItem(id, item, count, metadata, slot)
    player = inventory.getPlayer(id)
    if not player then
        return false
    end
    return player.Functions.AddItem(item, count or 1, slot, metadata or false) and true or false
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    player = inventory.getPlayer(id)
    if not player then
        return false
    end
    if not slot and metadata then
        for _, entry in pairs(inventory.itemsOf(id)) do
            if entry.name == item and MidnightUtil.metadataMatches(MidnightUtil.itemMetadata(entry), metadata) then
                slot = entry.slot
                break
            end
        end
        if not slot then
            return false
        end
    end
    return player.Functions.RemoveItem(item, count or 1, slot) and true or false
end

function inventory.GetInventoryItems(id)
    return inventory.itemsOf(id)
end

function inventory.GetItemCount(id, item, metadata)
    return InventoryApi.countMatching(inventory.itemsOf(id), item, metadata)
end

function inventory.GetSlot(id, slot)
    player = inventory.getPlayer(id)
    if not player then
        return nil
    end
    return player.Functions.GetItemBySlot(slot)
end

function inventory.SetMetadata(id, slot, metadata)
    player = inventory.getPlayer(id)
    entry = player and player.Functions.GetItemBySlot(slot)
    if not entry then
        return false
    end
    entry.info = metadata
    player.Functions.SetInventory(player.PlayerData.items)
    return true
end

return InventoryApi.finish(inventory, 'qb-framework')
