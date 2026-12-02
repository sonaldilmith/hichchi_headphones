local selectedInventory
local selectedFramework

local function started(resource)
    return GetResourceState(resource) == 'started'
end

local function normalize(value)
    return tostring(value or ''):lower()
end

local function detectInventory()
    local configured = normalize(Config.Inventory)

    if configured == 'ox' then
        return started('ox_inventory') and 'ox' or nil
    end

    if configured == 'qb' then
        return started('qb-inventory') and 'qb' or nil
    end

    if started('ox_inventory') then return 'ox' end
    if started('qb-inventory') then return 'qb' end

    return nil
end

local function detectFramework()
    local configured = normalize(Config.Framework)

    if configured == 'qbox' then
        return started('qbx_core') and 'qbox' or nil
    end

    if configured == 'qbcore' or configured == 'qb' then
        return started('qb-core') and 'qbcore' or nil
    end

    if started('qbx_core') then return 'qbox' end
    if started('qb-core') then return 'qbcore' end

    return nil
end

local function playerHasQbItem(source)
    local ok, result = pcall(function()
        return exports['qb-inventory']:HasItem(source, Config.ItemName, 1)
    end)

    return ok and result == true
end

local function useQbItem(source)
    if not playerHasQbItem(source) then return end
    TriggerClientEvent('hichchi_headphones:client:open', source)
end

local function registerQbUsableItem()
    selectedFramework = detectFramework()

    if selectedFramework == 'qbox' then
        exports.qbx_core:CreateUseableItem(Config.ItemName, function(source)
            useQbItem(source)
        end)
        return true
    end

    if selectedFramework == 'qbcore' then
        local QBCore = exports['qb-core']:GetCoreObject()
        QBCore.Functions.CreateUseableItem(Config.ItemName, function(source)
            useQbItem(source)
        end)
        return true
    end

    return false
end

CreateThread(function()
    Wait(0)

    selectedInventory = detectInventory()

    if selectedInventory == 'ox' then
        print(('[hichchi_headphones] Inventory adapter: ox_inventory'))
        return
    end

    if selectedInventory == 'qb' then
        if registerQbUsableItem() then
            print(('[hichchi_headphones] Inventory adapter: qb-inventory | Framework adapter: %s'):format(selectedFramework))
        else
            print('[hichchi_headphones] ERROR: qb-inventory is running, but no supported QBCore/Qbox framework was detected.')
        end
        return
    end

    print('[hichchi_headphones] ERROR: No supported inventory detected. Start ox_inventory or qb-inventory before this resource.')
end)
