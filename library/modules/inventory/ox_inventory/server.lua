inventory = {}
inventory.ox = exports.ox_inventory

function inventory.Items(itemName)
    return inventory.ox:Items(itemName)
end

function inventory.AddItem(id, item, count, metadata, slot)
    return inventory.ox:AddItem(id, item, count, metadata, slot) and true or false
end

-- ox_inventory treats text metadata as the item's type.
local function toTable(metadata)
    return type(metadata) == 'string' and { type = metadata } or metadata
end

-- ox_inventory removes on an exact metadata match but counts on a partial one, comparing values only.
-- Matching here keeps HasItem, GetItemCount and RemoveItem in agreement.
function inventory.RemoveItem(id, item, count, metadata, slot)
    if metadata then
        local plan = InventoryApi.planRemoval(inventory.GetInventoryItems(id), item, count, toTable(metadata), slot)
        return InventoryApi.runRemoval(plan, function(part)
            return inventory.ox:RemoveItem(id, item, part.count, nil, part.slot)
        end, function(part)
            inventory.AddItem(id, item, part.count, part.metadata, part.slot)
        end)
    end
    return inventory.ox:RemoveItem(id, item, count, nil, slot) and true or false
end

function inventory.GetItemCount(id, item, metadata)
    if metadata then
        return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, toTable(metadata))
    end
    return inventory.ox:GetItemCount(id, item) or 0
end

function inventory.CanCarryItem(id, item, count, metadata)
    return inventory.ox:CanCarryItem(id, item, count, metadata) == true
end

function inventory.GetInventoryItems(id)
    return inventory.ox:GetInventoryItems(id, false) or {}
end

function inventory.GetSlot(id, slot)
    return inventory.ox:GetSlot(id, slot)
end

function inventory.SetMetadata(id, slot, metadata)
    inventory.ox:SetMetadata(id, slot, metadata)
    return true
end

function inventory.RegisterStash(id, label, slots, maxWeight, owner, groups, coords)
    inventory.ox:RegisterStash(id, label, slots, maxWeight, owner, groups, coords)
    return true
end

function inventory.OpenStash(src, id)
    inventory.ox:forceOpenInventory(src, 'stash', id)
    return true
end

function inventory.OpenPlayerInventory(src, target)
    inventory.ox:forceOpenInventory(src, 'otherplayer', target)
    return true
end

return InventoryApi.finish(inventory, 'ox_inventory')
