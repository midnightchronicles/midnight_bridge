local InventoryApi = {}

function InventoryApi.countMatching(items, item, metadata)
    local total = 0
    if type(items) ~= 'table' then
        return 0
    end
    for _, entry in pairs(items) do
        if type(entry) == 'table' and (entry.name or entry.item) == item and MidnightUtil.metadataMatches(MidnightUtil.itemMetadata(entry), metadata) then
            total = total + MidnightUtil.itemAmount(entry)
        end
    end
    return total
end

function InventoryApi.findSlot(items, slot)
    if type(items) ~= 'table' then
        return nil
    end
    local direct = items[slot] or items[tostring(slot)]
    if direct then
        return MidnightUtil.normalizeSlot(direct, slot)
    end
    for key, entry in pairs(items) do
        if type(entry) == 'table' and (entry.slot or entry.id or tonumber(key)) == slot then
            return MidnightUtil.normalizeSlot(entry, slot)
        end
    end
    return nil
end

-- Indexing an export that does not exist throws, so optional exports have to be looked up safely.
-- Call the result with the export table first: `method(resource, ...)`.
function InventoryApi.optional(resource, exportName)
    local ok, method = pcall(function()
        return resource[exportName]
    end)
    return ok and method or nil
end

local function sameSlot(a, b)
    return (tonumber(a) or a) == (tonumber(b) or b)
end

-- Picks the slots to take `count` matching items from.
-- Returns nil when there are not enough, so nothing else gets removed instead.
function InventoryApi.planRemoval(items, item, count, metadata, slot)
    count = tonumber(count) or 1
    if type(items) ~= 'table' or count <= 0 then
        return nil
    end

    local matches = {}
    for key, entry in pairs(items) do
        if type(entry) == 'table' and (entry.name or entry.item) == item then
            local entrySlot = entry.slot or tonumber(key) or key
            local amount = MidnightUtil.itemAmount(entry)
            local entryMetadata = MidnightUtil.itemMetadata(entry)
            if amount > 0 and (not slot or sameSlot(entrySlot, slot)) and MidnightUtil.metadataMatches(entryMetadata, metadata) then
                if amount >= count then
                    return { { key = key, slot = entrySlot, count = count, metadata = entryMetadata } }
                end
                matches[#matches + 1] = { key = key, slot = entrySlot, count = amount, metadata = entryMetadata }
            end
        end
    end

    local plan = {}
    local left = count
    for i = 1, #matches do
        local match = matches[i]
        match.count = math.min(match.count, left)
        plan[#plan + 1] = match
        left = left - match.count
        if left <= 0 then
            return plan
        end
    end
    return nil
end

-- Runs a plan from planRemoval. If one slot fails, the items already taken are put back.
function InventoryApi.runRemoval(plan, remove, restore)
    if not plan then
        return false
    end
    for i = 1, #plan do
        if not remove(plan[i]) then
            for done = 1, i - 1 do
                restore(plan[done])
            end
            return false
        end
    end
    return true
end

function InventoryApi.finish(api, resourceName)
    api.GetResourceName = function()
        return resourceName
    end
    api.HasItem = api.HasItem or function(inv, item, count, metadata)
        return (api.GetItemCount(inv, item, metadata) or 0) >= (count or 1)
    end
    api.CanCarryItem = api.CanCarryItem or function()
        return true
    end
    api.SetMetadata = api.SetMetadata or function()
        return false
    end
    api.RegisterStash = api.RegisterStash or function()
        return false
    end
    api.OpenStash = api.OpenStash or function()
        return false
    end
    api.OpenPlayerInventory = api.OpenPlayerInventory or function()
        return false
    end
    api.GetSlot = api.GetSlot or function(inv, slot)
        return InventoryApi.findSlot(api.GetInventoryItems(inv), slot)
    end
    api.Items = api.Items or function()
        return {}
    end
    return api
end
