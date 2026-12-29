-- Used by every inventory without its own client file. The server already reads all of them,
-- so the client asks it. These functions wait for the answer: call them from a thread.
local inventory = {}

-- Repeated checks, such as in a loop, share one answer for this long.
local CACHE_MS = 250

local cachedItems
local cachedAt = 0
local pending
local allDefinitions
local definitions = {}

local function readItems()
    if cachedItems and GetGameTimer() - cachedAt < CACHE_MS then
        return cachedItems
    end
    if pending then
        return Citizen.Await(pending)
    end

    local request = promise.new()
    pending = request
    local ok, items = pcall(lib.callback.await, 'midnight_bridge:inventory:getItems', false)
    pending = nil

    if ok and type(items) == 'table' then
        cachedItems = items
        cachedAt = GetGameTimer()
    else
        items = {}
    end
    request:resolve(items)
    return items
end

local function readDefinition(itemName)
    local ok, result = pcall(lib.callback.await, 'midnight_bridge:inventory:getDefinition', false, itemName)
    return ok and type(result) == 'table' and result or nil
end

function inventory.Items(itemName)
    if itemName == nil then
        allDefinitions = allDefinitions or readDefinition()
        return allDefinitions or {}
    end
    definitions[itemName] = definitions[itemName] or readDefinition(itemName)
    return definitions[itemName]
end

function inventory.GetItemCount(item, metadata)
    return InventoryApi.countMatching(readItems(), item, metadata)
end

function inventory.HasItem(item, count, metadata)
    return inventory.GetItemCount(item, metadata) >= (count or 1)
end

function inventory.GetInventoryItems()
    return readItems()
end

return InventoryApi.finish(inventory, Config.Providers and Config.Providers.inventory or 'inventory')
