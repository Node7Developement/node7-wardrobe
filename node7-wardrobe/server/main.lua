local Config = Node7WardrobeConfig or {}
local RESOURCE = GetCurrentResourceName()

local function hasAccess(source)
    if not Config.UseAcePermissions then return true end
    if IsPlayerAceAllowed(source, Config.AdminAce or 'node7.wardrobe.admin') then return true end
    return IsPlayerAceAllowed(source, Config.RequiredAce or 'node7.wardrobe.use')
end

local function notify(source, message, notifyType)
    if GetResourceState('node7-core') == 'started' then
        local ok = pcall(function()
            exports['node7-core']:Notify(source, {
                title = Config.NotifyTitle or 'Wardrobe',
                description = tostring(message or ''),
                type = notifyType or 'info',
                duration = 5000
            })
        end)
        if ok then return end
    end

    TriggerClientEvent('node7-wardrobe:client:notify', source, message, notifyType)
end

local function getCitizenId(source)
    if GetResourceState('node7-core') ~= 'started' then return nil end

    local ok, player = pcall(function()
        return exports['node7-core']:GetPlayer(source)
    end)

    if not ok or type(player) ~= 'table' or type(player.PlayerData) ~= 'table' then
        return nil
    end

    local citizenid = player.PlayerData.citizenid
    if type(citizenid) ~= 'string' or citizenid == '' then return nil end
    return citizenid
end

local function normalizeName(value)
    local name = tostring(value or '')
    name = name:gsub('[%c\r\n\t]', ' '):gsub('^%s+', ''):gsub('%s+$', ''):gsub('%s+', ' ')
    local maxLength = tonumber(Config.MaxOutfitNameLength) or 64
    if #name > maxLength then name = name:sub(1, maxLength) end
    return name
end

RegisterNetEvent('node7-wardrobe:server:requestOpen', function()
    local source = source
    if not hasAccess(source) then
        notify(source, 'You do not have wardrobe permission.', 'error')
        return
    end

    TriggerClientEvent('node7-wardrobe:client:openMenu', source)
end)

RegisterNetEvent('node7-wardrobe:server:renameOutfit', function(outfitId, requestedName)
    local source = source
    if not hasAccess(source) then
        notify(source, 'You do not have wardrobe permission.', 'error')
        return
    end

    local citizenid = getCitizenId(source)
    if not citizenid then
        notify(source, 'No active NODE7 character found.', 'error')
        return
    end

    local id = tonumber(outfitId)
    local newName = normalizeName(requestedName)
    if not id or id < 1 or newName == '' then
        notify(source, 'A valid outfit name is required.', 'error')
        return
    end

    local owned = MySQL.scalar.await(
        'SELECT id FROM `player_clothing_outfits` WHERE id = ? AND citizenid = ? LIMIT 1',
        { id, citizenid }
    )

    if not owned then
        notify(source, 'That outfit does not belong to this character.', 'error')
        return
    end

    local duplicate = MySQL.scalar.await(
        'SELECT id FROM `player_clothing_outfits` WHERE citizenid = ? AND name = ? AND id <> ? LIMIT 1',
        { citizenid, newName, id }
    )

    if duplicate then
        notify(source, 'An outfit already uses that name.', 'error')
        return
    end

    local changed = MySQL.update.await(
        'UPDATE `player_clothing_outfits` SET name = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ? AND citizenid = ?',
        { newName, id, citizenid }
    )

    if not changed or changed < 1 then
        notify(source, 'The outfit name was not changed.', 'error')
        return
    end

    notify(source, ('Outfit renamed: %s'):format(newName), 'success')
    TriggerClientEvent('node7-wardrobe:client:refresh', source)
end)

exports('OpenWardrobe', function(source)
    source = tonumber(source)
    if not source then return false end
    TriggerClientEvent('node7-wardrobe:client:openMenu', source)
    return true
end)

CreateThread(function()
    Wait(500)
    print(('[%s] Started | saved outfits only | no clothing toggle commands'):format(RESOURCE))
end)
