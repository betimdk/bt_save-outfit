local isMenuOpen = false
local previewCam = nil
local originalOutfit = nil
local currentHeading = 0.0

local function DrawText3D(x, y, z, text)
    SetTextScale(0.34, 0.34)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(245, 245, 245, 230)
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(x, y, z, 0)
    DrawText(0.0, 0.0)
    local factor = (string.len(text)) / 380
    DrawRect(0.0, 0.0125, 0.015 + factor, 0.028, 14, 14, 16, 195)
    ClearDrawOrigin()
end

local function CaptureCurrentOutfit()
    local ped = PlayerPedId()
    local isFemale = GetEntityModel(ped) == `mp_f_freemode_01`

    return {
        gender = isFemale and 'female' or 'male',
        tshirt_1 = GetPedDrawableVariation(ped, 8),
        tshirt_2 = GetPedTextureVariation(ped, 8),
        torso_1 = GetPedDrawableVariation(ped, 11),
        torso_2 = GetPedTextureVariation(ped, 11),
        decals_1 = GetPedDrawableVariation(ped, 10),
        decals_2 = GetPedTextureVariation(ped, 10),
        arms = GetPedDrawableVariation(ped, 3),
        arms_2 = GetPedTextureVariation(ped, 3),
        pants_1 = GetPedDrawableVariation(ped, 4),
        pants_2 = GetPedTextureVariation(ped, 4),
        shoes_1 = GetPedDrawableVariation(ped, 6),
        shoes_2 = GetPedTextureVariation(ped, 6),
        bproof_1 = GetPedDrawableVariation(ped, 9),
        bproof_2 = GetPedTextureVariation(ped, 9),
        chain_1 = GetPedDrawableVariation(ped, 7),
        chain_2 = GetPedTextureVariation(ped, 7),
        bags_1 = GetPedDrawableVariation(ped, 5),
        bags_2 = GetPedTextureVariation(ped, 5),
        mask_1 = GetPedDrawableVariation(ped, 1),
        mask_2 = GetPedTextureVariation(ped, 1),
        helmet_1 = GetPedPropIndex(ped, 0),
        helmet_2 = GetPedPropTextureIndex(ped, 0),
        glasses_1 = GetPedPropIndex(ped, 1),
        glasses_2 = GetPedPropTextureIndex(ped, 1),
        ears_1 = GetPedPropIndex(ped, 2),
        ears_2 = GetPedPropTextureIndex(ped, 2)
    }
end

local function ApplyOutfit(outfit, saveToFramework)
    if not outfit then return end
    local ped = PlayerPedId()

    if outfit.mask_1 ~= nil then SetPedComponentVariation(ped, 1, outfit.mask_1, outfit.mask_2 or 0, 2) end
    if outfit.arms ~= nil then SetPedComponentVariation(ped, 3, outfit.arms, outfit.arms_2 or 0, 2) end
    if outfit.pants_1 ~= nil then SetPedComponentVariation(ped, 4, outfit.pants_1, outfit.pants_2 or 0, 2) end
    if outfit.bags_1 ~= nil then SetPedComponentVariation(ped, 5, outfit.bags_1, outfit.bags_2 or 0, 2) end
    if outfit.shoes_1 ~= nil then SetPedComponentVariation(ped, 6, outfit.shoes_1, outfit.shoes_2 or 0, 2) end
    if outfit.chain_1 ~= nil then SetPedComponentVariation(ped, 7, outfit.chain_1, outfit.chain_2 or 0, 2) end
    if outfit.tshirt_1 ~= nil then SetPedComponentVariation(ped, 8, outfit.tshirt_1, outfit.tshirt_2 or 0, 2) end
    if outfit.bproof_1 ~= nil then SetPedComponentVariation(ped, 9, outfit.bproof_1, outfit.bproof_2 or 0, 2) end
    if outfit.decals_1 ~= nil then SetPedComponentVariation(ped, 10, outfit.decals_1, outfit.decals_2 or 0, 2) end
    if outfit.torso_1 ~= nil then SetPedComponentVariation(ped, 11, outfit.torso_1, outfit.torso_2 or 0, 2) end

    if outfit.helmet_1 ~= nil then
        if outfit.helmet_1 == -1 then ClearPedProp(ped, 0) else SetPedPropIndex(ped, 0, outfit.helmet_1, outfit.helmet_2 or 0, true) end
    end
    if outfit.glasses_1 ~= nil then
        if outfit.glasses_1 == -1 then ClearPedProp(ped, 1) else SetPedPropIndex(ped, 1, outfit.glasses_1, outfit.glasses_2 or 0, true) end
    end
    if outfit.ears_1 ~= nil then
        if outfit.ears_1 == -1 then ClearPedProp(ped, 2) else SetPedPropIndex(ped, 2, outfit.ears_1, outfit.ears_2 or 0, true) end
    end

    if saveToFramework and GetResourceState('esx_skin') == 'started' then
        TriggerEvent('skinchanger:getSkin', function(skin)
            TriggerServerEvent('esx_skin:save', skin)
        end)
    end
end

local function EnableWardrobeCamera()
    local ped = PlayerPedId()
    currentHeading = GetEntityHeading(ped)
    FreezeEntityPosition(ped, true)

    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local right = vector3(-forward.y, forward.x, 0.0)

    local camPos = coords + (forward * 2.15) + (right * 0.48) + vector3(0.0, 0.0, 0.15)
    local pointAt = coords + (right * 0.48) + vector3(0.0, 0.0, 0.05)

    previewCam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamCoord(previewCam, camPos.x, camPos.y, camPos.z)
    PointCamAtCoord(previewCam, pointAt.x, pointAt.y, pointAt.z)
    SetCamFov(previewCam, 42.0)
    SetCamActive(previewCam, true)
    RenderScriptCams(true, true, 350, true, true)
end

local function DisableWardrobeCamera()
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)

    if previewCam then
        RenderScriptCams(false, true, 300, true, true)
        DestroyCam(previewCam, false)
        previewCam = nil
    end
end

local function OpenGarderobe(storeLabel)
    originalOutfit = CaptureCurrentOutfit()
    TriggerServerEvent('outfit_system:server:fetchOutfits')

    isMenuOpen = true
    EnableWardrobeCamera()
    SetNuiFocus(true, true)

    SendNUIMessage({
        action = 'open',
        storeLabel = storeLabel or 'Tøjbutik',
        currentData = originalOutfit
    })
end

RegisterNetEvent('outfit_system:client:receiveOutfits', function(outfits)
    SendNUIMessage({
        action = 'syncOutfits',
        outfits = outfits or {},
        currentData = CaptureCurrentOutfit()
    })
end)

RegisterNUICallback('close', function(data, cb)
    if data and data.revert and originalOutfit then
        ApplyOutfit(originalOutfit, false)
    end
    isMenuOpen = false
    SetNuiFocus(false, false)
    DisableWardrobeCamera()
    cb('ok')
end)

RegisterNUICallback('previewOutfit', function(data, cb)
    if data.clothing then
        ApplyOutfit(data.clothing, false)
    end
    cb('ok')
end)

RegisterNUICallback('wearOutfit', function(data, cb)
    if data.clothing then
        ApplyOutfit(data.clothing, true)
        originalOutfit = CaptureCurrentOutfit()
        SendNUIMessage({
            action = 'updateCurrent',
            currentData = originalOutfit
        })
    end
    cb('ok')
end)

RegisterNUICallback('rotatePed', function(data, cb)
    local delta = tonumber(data.delta) or 0
    currentHeading = (currentHeading + delta) % 360.0
    SetEntityHeading(PlayerPedId(), currentHeading)
    cb('ok')
end)

RegisterNUICallback('saveOutfit', function(data, cb)
    local name = data.name and tostring(data.name) or ''
    if name ~= '' then
        local captured = CaptureCurrentOutfit()
        originalOutfit = captured
        TriggerServerEvent('outfit_system:server:saveOutfit', name, captured)
    end
    cb('ok')
end)

RegisterNUICallback('renameOutfit', function(data, cb)
    if data.id and data.name and data.name ~= '' then
        TriggerServerEvent('outfit_system:server:renameOutfit', data.id, tostring(data.name))
    end
    cb('ok')
end)

RegisterNUICallback('deleteOutfit', function(data, cb)
    if data.id then
        TriggerServerEvent('outfit_system:server:deleteOutfit', data.id)
    end
    cb('ok')
end)

-- Loop til markører og tryk på E
CreateThread(function()
    while true do
        local sleep = 1000
        if not isMenuOpen then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)

            for _, store in ipairs(Config.Stores) do
                local loc = store.coords
                local dist = #(coords - vector3(loc.x, loc.y, loc.z))

                if dist < Config.DrawDistance then
                    sleep = 0
                    DrawMarker(
                        Config.Marker.type,
                        loc.x, loc.y, loc.z - 0.96,
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        Config.Marker.size.x, Config.Marker.size.y, Config.Marker.size.z,
                        Config.Marker.color.r, Config.Marker.color.g, Config.Marker.color.b, Config.Marker.color.a,
                        false, false, 2, false, nil, nil, false
                    )

                    if dist < Config.InteractDistance then
                        DrawText3D(loc.x, loc.y, loc.z + 0.12, '[~y~E~w~] Åbn Garderobe')
                        if IsControlJustReleased(0, Config.InteractKey) then
                            OpenGarderobe(store.label)
                        end
                    end
                end
            end
        end
        Wait(sleep)
    end
end)