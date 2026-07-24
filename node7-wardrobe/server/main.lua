local Config = Node7WardrobeConfig or {}
local ResourceName = GetCurrentResourceName()

local function log(message)
    print(('[%s] %s'):format(ResourceName, tostring(message)))
end

local function hasAccess(src)
    if not Config.UseAcePermissions then return true end
    if IsPlayerAceAllowed(src, Config.AdminAce or 'node7.wardrobe.admin') then return true end
    if IsPlayerAceAllowed(src, Config.RequiredAce or 'node7.wardrobe.use') then return true end
    return false
end

local function deny(src)
    TriggerClientEvent('node7-wardrobe:client:notify', src, 'You do not have wardrobe permission.', 'error')
end

RegisterNetEvent('node7-wardrobe:server:requestOpen', function()
    local src = source
    if not hasAccess(src) then deny(src) return end
    TriggerClientEvent('node7-wardrobe:client:openMenu', src)
end)

RegisterNetEvent('node7-wardrobe:server:command', function(action, category)
    local src = source
    if not hasAccess(src) then deny(src) return end

    if action == 'dress' then
        TriggerClientEvent('node7-wardrobe:client:dressSaved', src)
    elseif action == 'undress' then
        TriggerClientEvent('node7-wardrobe:client:removeAll', src)
    elseif action == 'toggle' and category then
        TriggerClientEvent('node7-wardrobe:client:toggleCategory', src, category)
    else
        TriggerClientEvent('node7-wardrobe:client:openMenu', src)
    end
end)

exports('OpenWardrobe', function(source)
    TriggerClientEvent('node7-wardrobe:client:openMenu', source)
end)

exports('TogglePlayerClothing', function(source, category)
    TriggerClientEvent('node7-wardrobe:client:toggleCategory', source, category)
end)

exports('RemovePlayerClothing', function(source)
    TriggerClientEvent('node7-wardrobe:client:removeAll', source)
end)

exports('DressPlayer', function(source)
    TriggerClientEvent('node7-wardrobe:client:dressSaved', source)
end)

CreateThread(function()
    Wait(500)
    log('Started | ox_lib | node7-appearance bridge | no node7-clothing dependency')
end)
