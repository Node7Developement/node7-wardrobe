local Config = Node7WardrobeConfig or {}
local RESOURCE = GetCurrentResourceName()

local menuRegistered = false
local menuBusy = false

local function debugLog(message)
    if Config.Debug then
        print(('[%s] %s'):format(RESOURCE, tostring(message)))
    end
end

local function clone(value)
    if type(value) ~= 'table' then return value end
    local output = {}
    for key, item in pairs(value) do
        output[key] = clone(item)
    end
    return output
end

local function notify(message, notifyType)
    message = tostring(message or '')
    if message == '' then return end

    if GetResourceState('node7-core') == 'started' then
        TriggerEvent('Node7Core:Notify', {
            title = Config.NotifyTitle or 'Wardrobe',
            description = message,
            type = notifyType or 'info',
            duration = 5000
        })
        return
    end

    if lib and lib.notify then
        lib.notify({
            title = Config.NotifyTitle or 'Wardrobe',
            description = message,
            type = notifyType or 'inform'
        })
        return
    end

    print(('[%s] %s'):format(RESOURCE, message))
end

local function appearanceStarted()
    return GetResourceState('node7-appearance') == 'started'
end

local function getCurrentClothes()
    if not appearanceStarted() then return nil end

    local ok, clothes = pcall(function()
        return exports['node7-appearance']:GetCurrentClothes()
    end)

    if not ok or type(clothes) ~= 'table' then
        debugLog(('GetCurrentClothes failed: %s'):format(tostring(clothes)))
        return nil
    end

    return clone(clothes)
end

local function restoreBarberState()
    if Config.RestoreBarberAfterEquip == false then return end
    if GetResourceState('node7-barbers') ~= 'started' then return end

    CreateThread(function()
        Wait(250)
        pcall(function()
            exports['node7-barbers']:RestoreAll()
        end)

        Wait(500)
        pcall(function()
            exports['node7-barbers']:RestoreBeard()
        end)
    end)
end

local function applyOutfit(outfit)
    if menuBusy then return end
    if type(outfit) ~= 'table' or type(outfit.clothing) ~= 'table' then
        notify('This outfit has no valid clothing data.', 'error')
        return
    end
    if not appearanceStarted() then
        notify('node7-appearance is not started.', 'error')
        return
    end

    menuBusy = true

    local clothing = clone(outfit.clothing)
    local ok, err = pcall(function()
        exports['node7-appearance']:ApplyClothes(clothing)
    end)

    if not ok then
        menuBusy = false
        debugLog(('ApplyClothes failed: %s'):format(tostring(err)))
        notify('The outfit could not be equipped.', 'error')
        return
    end

    -- Wearing an outfit becomes the active saved clothing set. No skin, hair,
    -- beard, face, mask toggle, or other appearance logic is handled here.
    TriggerServerEvent('node7-appearance:server:saveClothes', clothing)
    restoreBarberState()

    SetTimeout(350, function()
        menuBusy = false
    end)

    notify(('Outfit equipped: %s'):format(tostring(outfit.name or 'Outfit')), 'success')
end

local openOutfits

local function renameOutfit(outfit)
    local input = lib.inputDialog('Rename Outfit', {
        {
            type = 'input',
            label = 'New Outfit Name',
            default = tostring(outfit.name or ''),
            required = true,
            min = 1,
            max = tonumber(Config.MaxOutfitNameLength) or 64
        }
    })

    if not input or not input[1] then return end

    TriggerServerEvent('node7-wardrobe:server:renameOutfit', outfit.id, input[1])
end

local function deleteOutfit(outfit)
    local result = lib.alertDialog({
        header = 'Delete Outfit',
        content = ('Delete **%s** permanently?'):format(tostring(outfit.name or 'Outfit')),
        centered = false,
        cancel = true,
        labels = {
            confirm = 'Delete',
            cancel = 'Keep'
        }
    })

    if result ~= 'confirm' then return end

    TriggerServerEvent('node7-appearance:server:deleteOutfit', outfit.id or outfit.name)
    SetTimeout(350, openOutfits)
end

local function openOutfitActions(outfit)
    local menuId = ('node7_wardrobe_outfit_%s'):format(tostring(outfit.id or outfit.name or 'unknown'))

    lib.registerContext({
        id = menuId,
        title = tostring(outfit.name or 'Outfit'),
        menu = 'node7_wardrobe_outfits',
        options = {
            {
                title = 'Wear Outfit',
                description = 'Equip this saved clothing set.',
                icon = 'shirt',
                onSelect = function()
                    applyOutfit(outfit)
                end
            },
            {
                title = 'Rename Outfit',
                description = 'Change this outfit name.',
                icon = 'pen',
                onSelect = function()
                    renameOutfit(outfit)
                end
            },
            {
                title = 'Delete Outfit',
                description = 'Permanently remove this saved outfit.',
                icon = 'trash',
                onSelect = function()
                    deleteOutfit(outfit)
                end
            }
        }
    })

    lib.showContext(menuId)
end

openOutfits = function()
    if not appearanceStarted() then
        notify('node7-appearance is not started.', 'error')
        return
    end

    local outfits = lib.callback.await('node7-appearance:server:getOutfits', false) or {}
    local options = {}

    for _, outfit in ipairs(outfits) do
        options[#options + 1] = {
            title = tostring(outfit.name or 'Outfit'),
            description = 'Wear, rename, or delete this outfit.',
            icon = 'box',
            arrow = true,
            onSelect = function()
                openOutfitActions(outfit)
            end
        }
    end

    if #outfits == 0 then
        options[#options + 1] = {
            title = 'No Saved Outfits',
            description = 'Save your current clothing to create one.',
            icon = 'box-open',
            disabled = true
        }
    end

    options[#options + 1] = {
        title = 'Save Current Outfit',
        description = 'Save only the clothing currently equipped.',
        icon = 'floppy-disk',
        onSelect = function()
            local clothes = getCurrentClothes()
            if not clothes then
                notify('Current clothing could not be read.', 'error')
                return
            end

            local input = lib.inputDialog('Save Outfit', {
                {
                    type = 'input',
                    label = 'Outfit Name',
                    required = true,
                    min = 1,
                    max = tonumber(Config.MaxOutfitNameLength) or 64
                }
            })

            if not input or not input[1] then return end

            TriggerServerEvent('node7-appearance:server:saveOutfit', clothes, input[1])
            SetTimeout(350, openOutfits)
        end
    }

    lib.registerContext({
        id = 'node7_wardrobe_outfits',
        title = 'Saved Outfits',
        options = options
    })

    menuRegistered = true
    lib.showContext('node7_wardrobe_outfits')
end

local function openMenu()
    if Config.UseAcePermissions then
        TriggerServerEvent('node7-wardrobe:server:requestOpen')
        return
    end

    openOutfits()
end

RegisterNetEvent('node7-wardrobe:client:notify', notify)
RegisterNetEvent('node7-wardrobe:client:openMenu', openOutfits)
RegisterNetEvent('node7-wardrobe:client:refresh', function()
    SetTimeout(150, openOutfits)
end)

exports('OpenWardrobe', openMenu)
exports('OpenOutfits', openMenu)

RegisterCommand(Config.MainCommand or 'wardrobe', openMenu, false)

AddEventHandler('onClientResourceStop', function(resource)
    if resource ~= RESOURCE then return end
    if lib and lib.hideContext then
        pcall(lib.hideContext, false)
    end
end)

CreateThread(function()
    Wait(1000)
    debugLog('Client ready: outfit management only')
end)
