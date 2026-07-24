local Config = Node7WardrobeConfig or {}
local ResourceName = GetCurrentResourceName()

local hiddenCache = {}
local wearableCache = {}
local menuRegistered = false
local appearanceReady = false

local function debugLog(message)
    if Config.Debug then print(('[%s] %s'):format(ResourceName, tostring(message))) end
end

local function clone(input)
    if type(input) ~= 'table' then return input end
    local out = {}
    for k, v in pairs(input) do out[k] = clone(v) end
    return out
end

local function notify(message, notifyType)
    message = tostring(message or '')
    if message == '' then return end

    if lib and lib.notify then
        lib.notify({
            title = Config.NotifyTitle or 'Wardrobe',
            description = message,
            type = notifyType or 'inform',
            position = Config.NotifyPosition or 'top'
        })
        return
    end

    print(('[%s] %s'):format(ResourceName, message))
end

local function isAppearanceReady()
    return GetResourceState('node7-appearance') == 'started' and exports['node7-appearance'] ~= nil
end

local function refreshAppearanceReady()
    appearanceReady = isAppearanceReady()
    return appearanceReady
end

local function getCurrentClothes()
    if not refreshAppearanceReady() then return {} end

    local ok, result = pcall(function()
        return exports['node7-appearance']:GetCurrentClothes()
    end)

    if ok and type(result) == 'table' then return clone(result) end
    debugLog(('GetCurrentClothes failed: %s'):format(tostring(result)))
    return {}
end

local function applyClothes(clothes)
    if not refreshAppearanceReady() then
        notify('node7-appearance is not started.', 'error')
        return false
    end

    local ok, err = pcall(function()
        exports['node7-appearance']:ApplyClothes(clone(clothes) or {})
    end)

    if not ok then
        debugLog(('ApplyClothes failed: %s'):format(tostring(err)))
        notify('Wardrobe could not apply clothing.', 'error')
        return false
    end

    pcall(function() exports['node7-appearance']:FixVisibility() end)
    return true
end

local function forceVisible()
    local ped = PlayerPedId()
    SetEntityVisible(ped, true)
    SetEntityAlpha(ped, 255, false)
    SetEntityCollision(ped, true, true)
    FreezeEntityPosition(ped, false)
    pcall(function() NetworkSetEntityInvisibleToNetwork(ped, false) end)
    pcall(function() exports['node7-appearance']:FixVisibility() end)
end

local function updatePedVariation(ped)
    ped = ped or PlayerPedId()
    Citizen.InvokeNative(0x704C908E9C405136, ped)
    Citizen.InvokeNative(0xCC8CA3E88256E58F, ped, false, true, true, true, false)
    Citizen.InvokeNative(0xAAB86462966168CE, ped, true)
    local timeout = GetGameTimer() + 2500
    while not Citizen.InvokeNative(0xA0BC8FAED8CFEB3C, ped) and GetGameTimer() < timeout do
        Wait(0)
    end
    forceVisible()
end

local function updateWearableState(componentHash, wearableName)
    local hashValue = tonumber(componentHash)
    if not hashValue or hashValue <= 0 then return false end

    local ped = PlayerPedId()
    local ok, err = pcall(function()
        Citizen.InvokeNative(0x66B957AAC2EAAEAB, ped, hashValue, joaat(wearableName), 0, true, 1)
        updatePedVariation(ped)
    end)

    if not ok then
        debugLog(('wearable update failed: %s'):format(tostring(err)))
        return false
    end

    return true
end

local function getCategoryConfig(value)
    if not value then return nil end
    value = tostring(value)
    for _, item in ipairs(Config.Categories or {}) do
        if item.command == value or item.name == value or item.category == value then
            return item
        end
    end
    return nil
end

local function itemHasValue(item)
    if type(item) ~= 'table' then return false end
    if item.remove then return false end
    if tonumber(item.hash or 0) and tonumber(item.hash or 0) > 0 then return true end
    if tonumber(item.model or 0) and tonumber(item.model or 0) > 0 then return true end
    return false
end

local function toggleWearable(item)
    local clothes = getCurrentClothes()
    local current = clothes[item.category]
    local hashValue = current and current.hash

    if not hashValue or tonumber(hashValue) <= 0 then
        notify(('No %s item is currently loaded.'):format(item.label or item.category), 'error')
        return
    end

    if wearableCache[item.command] then
        if updateWearableState(hashValue, 'BASE') then
            wearableCache[item.command] = nil
            notify((item.label or item.command) .. ' reset.', 'success')
        end
        return
    end

    if updateWearableState(hashValue, item.wearable) then
        wearableCache[item.command] = true
        notify((item.label or item.command) .. ' changed.', 'success')
    end
end

local function toggleCategory(value)
    local item = getCategoryConfig(value)
    if not item then
        notify('Unknown wardrobe category.', 'error')
        return
    end

    if item.wearable then
        toggleWearable(item)
        return
    end

    local category = item.category
    local clothes = getCurrentClothes()
    local currentItem = clothes[category]

    if hiddenCache[category] then
        clothes[category] = clone(hiddenCache[category])
        hiddenCache[category] = nil
        if applyClothes(clothes) then notify((item.label or category) .. ' restored.', 'success') end
        return
    end

    if itemHasValue(currentItem) then
        hiddenCache[category] = clone(currentItem)
    end

    clothes[category] = { remove = true }
    if applyClothes(clothes) then notify((item.label or category) .. ' removed.', 'success') end
end

local function dressSaved()
    hiddenCache = {}
    wearableCache = {}
    if refreshAppearanceReady() then
        TriggerEvent('node7-appearance:client:loadSaved')
        notify('Saved appearance loaded.', 'success')
    else
        notify('node7-appearance is not started.', 'error')
    end
end

local function removeAll()
    local clothes = getCurrentClothes()
    if next(clothes) == nil then
        notify('No clothing is loaded yet.', 'error')
        return
    end

    for _, item in ipairs(Config.Categories or {}) do
        if not item.wearable then
            local category = item.category
            if not (Config.SafeUndress and Config.SafeUndressKeep and Config.SafeUndressKeep[category]) then
                if itemHasValue(clothes[category]) then hiddenCache[category] = clone(clothes[category]) end
                clothes[category] = { remove = true }
            end
        end
    end

    if applyClothes(clothes) then notify('Outer clothing removed.', 'success') end
end

local function openOutfits()
    if not refreshAppearanceReady() then
        notify('node7-appearance is not started.', 'error')
        return
    end

    local state = lib.callback.await('node7-appearance:server:getState', false) or {}
    local outfits = state.outfits or {}
    local options = {}

    for _, outfit in ipairs(outfits) do
        options[#options + 1] = {
            title = tostring(outfit.name or 'Outfit'),
            description = 'Wear or delete this saved outfit.',
            icon = 'box',
            arrow = true,
            onSelect = function()
                local id = 'node7_wardrobe_outfit_' .. tostring(outfit.id or outfit.name)
                lib.registerContext({
                    id = id,
                    title = tostring(outfit.name or 'Outfit'),
                    menu = 'node7_wardrobe_outfits',
                    options = {
                        {
                            title = 'Wear Outfit',
                            icon = 'shirt',
                            onSelect = function()
                                hiddenCache = {}
                                wearableCache = {}
                                applyClothes(outfit.clothing or {})
                                TriggerServerEvent('node7-appearance:server:saveClothes', outfit.clothing or {})
                                openOutfits()
                            end
                        },
                        {
                            title = 'Delete Outfit',
                            icon = 'trash',
                            onSelect = function()
                                TriggerServerEvent('node7-appearance:server:deleteOutfit', outfit.id or outfit.name)
                                SetTimeout(350, openOutfits)
                            end
                        },
                        { title = 'Back', icon = 'arrow-left', onSelect = openOutfits }
                    }
                })
                lib.showContext(id)
            end
        }
    end

    options[#options + 1] = {
        title = 'Save Current Outfit',
        description = 'Save the current clothing as a named outfit.',
        icon = 'floppy-disk',
        onSelect = function()
            local input = lib.inputDialog('Save Outfit', {
                { type = 'input', label = 'Outfit Name', required = true, min = 1, max = 64 }
            })
            if input and input[1] then
                TriggerServerEvent('node7-appearance:server:saveOutfit', getCurrentClothes(), input[1])
                SetTimeout(350, openOutfits)
            end
        end
    }

    options[#options + 1] = { title = 'Back', icon = 'arrow-left', onSelect = function() lib.showContext('node7_wardrobe_main') end }

    lib.registerContext({
        id = 'node7_wardrobe_outfits',
        title = 'Saved Outfits',
        menu = 'node7_wardrobe_main',
        options = options
    })
    lib.showContext('node7_wardrobe_outfits')
end

local function buildToggleOptions()
    local options = {}
    for _, item in ipairs(Config.Categories or {}) do
        options[#options + 1] = {
            title = item.label or item.category,
            description = '/' .. tostring(item.command or item.category),
            icon = item.icon or 'shirt',
            onSelect = function() toggleCategory(item.command or item.category) end
        }
    end
    return options
end

local function registerMenus()
    if not lib or not lib.registerContext then
        print(('[%s] ox_lib context menu unavailable'):format(ResourceName))
        return false
    end

    lib.registerContext({
        id = 'node7_wardrobe_toggles',
        title = 'Clothing Toggles',
        menu = 'node7_wardrobe_main',
        options = buildToggleOptions()
    })

    lib.registerContext({
        id = 'node7_wardrobe_main',
        title = 'Wardrobe',
        options = {
            { title = 'Saved Outfits', description = 'Wear, save, or delete outfits.', icon = 'box-open', onSelect = openOutfits },
            { title = 'Toggle Clothing', description = 'Remove or restore individual clothing pieces.', icon = 'shirt', menu = 'node7_wardrobe_toggles' },
            { title = 'Dress Saved Appearance', description = 'Reload saved clothes from node7-appearance.', icon = 'user-check', onSelect = dressSaved },
            { title = 'Remove Outer Clothing', description = 'Safe undress without body-critical pieces.', icon = 'user-minus', onSelect = removeAll },
            { title = 'Fix Visibility', description = 'Repair ped visibility and collision.', icon = 'eye', onSelect = function() forceVisible(); notify('Visibility repaired.', 'success') end }
        }
    })

    menuRegistered = true
    return true
end

local function openMenu()
    if Config.UseAcePermissions then
        TriggerServerEvent('node7-wardrobe:server:requestOpen')
        return
    end

    if not menuRegistered and not registerMenus() then
        notify('ox_lib menu is not ready.', 'error')
        return
    end

    lib.showContext('node7_wardrobe_main')
end

RegisterNetEvent('node7-wardrobe:client:notify', notify)

RegisterNetEvent('node7-wardrobe:client:openMenu', function()
    if not menuRegistered and not registerMenus() then
        notify('ox_lib menu is not ready.', 'error')
        return
    end
    lib.showContext('node7_wardrobe_main')
end)

RegisterNetEvent('node7-wardrobe:client:toggleCategory', toggleCategory)
RegisterNetEvent('node7-wardrobe:client:dressSaved', dressSaved)
RegisterNetEvent('node7-wardrobe:client:removeAll', removeAll)
RegisterNetEvent('node7-wardrobe:client:fixVisible', function() forceVisible(); notify('Visibility repaired.', 'success') end)

-- Compatibility with resources converted from RSG.
RegisterNetEvent('rsg-wardrobe:client:OnOffClothing', toggleCategory)
RegisterNetEvent('rsg-wardrobe:client:removeAllClothing', removeAll)

exports('OpenWardrobe', openMenu)
exports('ToggleClothing', toggleCategory)
exports('RemoveAllClothing', removeAll)
exports('DressSaved', dressSaved)
exports('FixVisibility', forceVisible)
exports('IsHidden', function(category)
    local item = getCategoryConfig(category)
    return item and hiddenCache[item.category] ~= nil or false
end)

local function registerClientCommands()
    RegisterCommand(Config.MainCommand or 'wardrobe', openMenu, false)
    RegisterCommand(Config.DressCommand or 'dress', function()
        if Config.UseAcePermissions then TriggerServerEvent('node7-wardrobe:server:command', 'dress') else dressSaved() end
    end, false)
    RegisterCommand(Config.UndressCommand or 'undress', function()
        if Config.UseAcePermissions then TriggerServerEvent('node7-wardrobe:server:command', 'undress') else removeAll() end
    end, false)

    if Config.EnableToggleCommands ~= false then
        for _, item in ipairs(Config.Categories or {}) do
            if item.command then
                RegisterCommand(item.command, function()
                    if Config.UseAcePermissions then
                        TriggerServerEvent('node7-wardrobe:server:command', 'toggle', item.command)
                    else
                        toggleCategory(item.command)
                    end
                end, false)
            end
        end
    end
end

CreateThread(function()
    Wait(1000)
    registerMenus()
    registerClientCommands()
    refreshAppearanceReady()
    print(('[%s] Client started | ox_lib | node7-appearance bridge'):format(ResourceName))
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource == 'node7-appearance' or resource == ResourceName then
        Wait(750)
        refreshAppearanceReady()
        registerMenus()
    end
end)
