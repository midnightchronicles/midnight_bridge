local inventory = {}

function inventory.Items()
    return {}
end

function inventory.GetItemCount()
    return 0
end

function inventory.HasItem()
    return false
end

function inventory.GetInventoryItems()
    return {}
end

return InventoryApi.finish(inventory, Config.Providers and Config.Providers.inventory or 'inventory')
