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
    if not slot and metadata and type(id) == 'number' then
        items = inventory.GetInventoryItems(id)
        for i = 1, #items do
            entry = items[i]
            if entry.name == item and MidnightUtil.metadataMatches(entry.metadata, metadata) then
                slot = entry.slot
                break
            end
        end
    end
    return inventory.ps:RemoveItem(id, item, count, slot, 'midnight_bridge') and true or false
end

function inventory.GetInventoryItems(id)
    if type(id) == 'number' and inventory.ps.GetInventory then
        return inventory.ps:GetInventory(id) or {}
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
    if not metadata and type(id) == 'number' and inventory.ps.GetItemCount then
        return inventory.ps:GetItemCount(id, item) or 0
    end
    return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, metadata)
end

function inventory.HasItem(id, item, count)
    if inventory.ps.HasItem then
        return inventory.ps:HasItem(id, item, count or 1) == true
    end
    return inventory.GetItemCount(id, item) >= (count or 1)
end

function inventory.GetSlot(id, slot)
    return inventory.ps:GetItemBySlot(id, slot)
end

function inventory.OpenStash(src, id)
    inventory.ps:OpenInventory('stash', id, nil, src)
    return true
end

return InventoryApi.finish(inventory, 'ps-inventory')
