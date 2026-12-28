inventory = {}
inventory.ESX = exports.es_extended:getSharedObject()

function inventory.getPlayer(src)
    return inventory.ESX.GetPlayerFromId(tonumber(src))
end

function inventory.Items(itemName)
    items = inventory.ESX.GetItems and inventory.ESX.GetItems() or inventory.ESX.Items or {}
    if itemName then
        return items[itemName]
    end
    return items
end

function inventory.AddItem(id, item, count)
    player = inventory.getPlayer(id)
    if not player then
        return false
    end
    count = count or 1
    if player.canCarryItem and not player.canCarryItem(item, count) then
        return false
    end
    player.addInventoryItem(item, count)
    return true
end

function inventory.RemoveItem(id, item, count)
    player = inventory.getPlayer(id)
    if not player then
        return false
    end
    count = count or 1
    current = player.getInventoryItem(item)
    if not current or (current.count or 0) < count then
        return false
    end
    player.removeInventoryItem(item, count)
    return true
end

function inventory.GetInventoryItems(id)
    player = inventory.getPlayer(id)
    items = player and player.getInventory and player.getInventory() or {}
    out = {}
    for i = 1, #items do
        entry = items[i]
        if entry and (entry.count or 0) > 0 then
            out[#out + 1] = {
                name = entry.name,
                slot = i,
                count = entry.count,
                metadata = {},
                label = entry.label,
            }
        end
    end
    return out
end

function inventory.GetItemCount(id, item)
    player = inventory.getPlayer(id)
    entry = player and player.getInventoryItem(item)
    return entry and entry.count or 0
end

function inventory.CanCarryItem(id, item, count)
    player = inventory.getPlayer(id)
    if player and player.canCarryItem then
        return player.canCarryItem(item, count or 1)
    end
    return true
end

function inventory.GetSlot(id, slot)
    return InventoryApi.findSlot(inventory.GetInventoryItems(id), slot)
end

return InventoryApi.finish(inventory, 'esx-framework')
