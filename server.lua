local function GetIdentifier(src)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if string.sub(id, 1, 8) == 'license:' then
            return id
        end
    end
    return tostring(src)
end

local function SendUpdatedList(src, identifier)
    MySQL.query('SELECT id, name, clothing, DATE_FORMAT(created_at, "%d/%m/%Y") as saved_date FROM user_outfits WHERE identifier = ? ORDER BY id DESC', {identifier}, function(result)
        local outfits = {}
        if result then
            for _, row in ipairs(result) do
                table.insert(outfits, {
                    id = row.id,
                    name = row.name,
                    savedDate = row.saved_date or '',
                    clothing = json.decode(row.clothing)
                })
            end
        end
        TriggerClientEvent('outfit_system:client:receiveOutfits', src, outfits)
    end)
end

RegisterNetEvent('outfit_system:server:fetchOutfits', function()
    local src = source
    SendUpdatedList(src, GetIdentifier(src))
end)

RegisterNetEvent('outfit_system:server:saveOutfit', function(name, clothing)
    local src = source
    local identifier = GetIdentifier(src)
    local clothingJson = json.encode(clothing)

    MySQL.insert('INSERT INTO user_outfits (identifier, name, clothing) VALUES (?, ?, ?)', {identifier, name, clothingJson}, function(insertId)
        if insertId then
            SendUpdatedList(src, identifier)
        end
    end)
end)

RegisterNetEvent('outfit_system:server:renameOutfit', function(outfitId, newName)
    local src = source
    local identifier = GetIdentifier(src)

    MySQL.update('UPDATE user_outfits SET name = ? WHERE id = ? AND identifier = ?', {newName, outfitId, identifier}, function()
        SendUpdatedList(src, identifier)
    end)
end)

RegisterNetEvent('outfit_system:server:deleteOutfit', function(outfitId)
    local src = source
    local identifier = GetIdentifier(src)

    MySQL.query('DELETE FROM user_outfits WHERE id = ? AND identifier = ?', {outfitId, identifier}, function()
        SendUpdatedList(src, identifier)
    end)
end)