inventory = {}
inventory.codem = exports['codem-inventory']

function inventory.isPlayer(id)
    return type(id) == 'number'
end

function inventory.stashItems(id)
    return inventory.codem:GetStashItems(id) or {}
end

function inventory.playerItems(id)
    data = inventory.codem:GetInventory(nil, id)
    if type(data) ~= 'table' then
        return {}
    end
    return data.items or data
end

function inventory.Items(itemName)
    list = inventory.codem:GetItemList() or {}
    if itemName then
        return list[itemName]
    end
    return list
end

function inventory.AddItem(id, item, count, metadata, slot)
    count = count or 1
    if inventory.isPlayer(id) then
        if slot or metadata then
            return inventory.codem:AddItem(id, item, count, slot, metadata) and true or false
        end
        return inventory.codem:AddItem(id, item, count) and true or false
    end

    items = inventory.stashItems(id)
    if slot then
        items[slot] = { name = item, amount = count, info = metadata or {}, slot = slot }
    else
        stacked = false
        for _, entry in pairs(items) do
            if entry.name == item and MidnightUtil.metadataMatches(MidnightUtil.itemMetadata(entry), metadata) then
                entry.amount = (entry.amount or 0) + count
                stacked = true
                break
            end
        end
        if not stacked then
            nextSlot = 1
            while items[nextSlot] do
                nextSlot = nextSlot + 1
            end
            items[nextSlot] = { name = item, amount = count, info = metadata or {}, slot = nextSlot }
        end
    end
    inventory.codem:UpdateStash(id, items)
    return true
end

function inventory.RemoveItem(id, item, count, metadata, slot)
    count = count or 1
    if inventory.isPlayer(id) then
        if metadata then
            local plan = InventoryApi.planRemoval(inventory.playerItems(id), item, count, metadata, slot)
            return InventoryApi.runRemoval(plan, function(part)
                return inventory.codem:RemoveItem(id, item, part.count, part.slot)
            end, function(part)
                inventory.AddItem(id, item, part.count, part.metadata, part.slot)
            end)
        end
        return inventory.codem:RemoveItem(id, item, count, slot) and true or false
    end

    local items = inventory.stashItems(id)
    local plan = InventoryApi.planRemoval(items, item, count, metadata, slot)
    if not plan then
        return false
    end
    for i = 1, #plan do
        local entry = items[plan[i].key]
        local left = MidnightUtil.itemAmount(entry) - plan[i].count
        if left <= 0 then
            items[plan[i].key] = nil
        else
            entry.amount = left
        end
    end
    inventory.codem:UpdateStash(id, items)
    return true
end

function inventory.GetInventoryItems(id)
    if inventory.isPlayer(id) then
        return inventory.playerItems(id)
    end
    return inventory.stashItems(id)
end

function inventory.GetItemCount(id, item, metadata)
    local getTotal = inventory.isPlayer(id) and not metadata and InventoryApi.optional(inventory.codem, 'GetItemsTotalAmount')
    if getTotal then
        return getTotal(inventory.codem, id, item) or 0
    end
    return InventoryApi.countMatching(inventory.GetInventoryItems(id), item, metadata)
end

function inventory.GetSlot(id, slot)
    if inventory.isPlayer(id) then
        return inventory.codem:GetItemBySlot(id, slot)
    end
    return InventoryApi.findSlot(inventory.stashItems(id), slot)
end

function inventory.SetMetadata(id, slot, metadata)
    if not inventory.isPlayer(id) then
        return false
    end
    inventory.codem:SetItemMetadata(id, slot, metadata)
    return true
end

function inventory.RegisterStash()
    return true
end

return InventoryApi.finish(inventory, 'codem-inventory')
