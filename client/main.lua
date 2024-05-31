Citizen.CreateThread(function()
    for i, npc in pairs(Config.NPCs) do
        RequestModel(GetHashKey(npc.model))
        while not HasModelLoaded(GetHashKey(npc.model)) do
            Wait(500)
        end

        local ped = CreatePed(4, GetHashKey(npc.model), npc.coords.x,npc.coords.y,npc.coords.z-1, npc.coords.w,false, false)
            --SetPedComponentVariation(ped, 0, npc.face.drawableId, npc.face.textureId, npc.face.paletteId) --face
            SetPedComponentVariation(ped, 2, npc.hair.drawableId, npc.hair.textureId, npc.hair.paletteId) --hair
            SetPedComponentVariation(ped, 3, npc.arms.drawableId, npc.arms.textureId, npc.arms.paletteId) --arms
            SetPedComponentVariation(ped, 4, npc.pants.drawableId, npc.pants.textureId, npc.pants.paletteId) --pants
            SetPedComponentVariation(ped, 6, npc.shoes.drawableId, npc.shoes.textureId, npc.shoes.paletteId) --shoes
            SetPedComponentVariation(ped, 8, npc.accs.drawableId, npc.accs.textureId, npc.accs.paletteId) --accs
            SetPedComponentVariation(ped, 11, npc.jbib.drawableId, npc.jbib.textureId, npc.jbib.paletteId) --jbib

            if npc.haircolor ~= nil and npc.skin ~= nil then
            SetEntityAlpha(ped, 0.0, false)
            SetPedHeadBlendData(ped, 0,0,0,0,0,0,0,0,0, false)
            Wait(100)
            ResetEntityAlpha(ped)
            --SetPedHeadBlendData(ped, npc.face.shapefirst, npc.face.shapesecond, 0, 0,0, 0, npc.face.mixpercentage,0,0, false)
            SetPedHeadBlendData(ped, npc.face.shapefirst, npc.face.shapesecond, 0, npc.skin.skinfirst, npc.skin.skinsecond, 0, npc.face.mixpercentage, npc.skin.mixpercentage,0, false)
            Wait(500)
            SetPedHairColor(ped, npc.haircolor.first, npc.haircolor.second) --hair color
            end

            Citizen.CreateThread(function()
                local isPlayingAnim = false
                local wavedFlag = false
            
                while true do
                    Wait(0)
                    local playerCoords = GetEntityCoords(GetPlayerPed(-1))
            
                    if GetDistanceBetweenCoords(playerCoords, npc.coords.x, npc.coords.y, npc.coords.z, true) < Config.AnimDistance then
                        if not isPlayingAnim then
                            if type(npc.animation) == 'string' then
                                TaskStartScenarioInPlace(ped, npc.animation, 0, true)
                                isPlayingAnim = true
                            else
                                RequestAnimDict(npc.animation.dict)
                                while not HasAnimDictLoaded(npc.animation.dict) do
                                    Wait(1)
                                end
                                if npc.animation.dict == "gestures@m@standing@casual" and npc.animation.name == "gesture_hello" then
                                    if not wavedFlag and GetScriptTaskStatus(ped, 0x4924437D) == 7 then
                                        TaskPlayAnim(ped, npc.animation.dict, npc.animation.name, 8.0, -8.0, -1, 1, 0, false, false, false)
                                        wavedFlag = true
                                        Citizen.Wait(1000)
                                        ClearPedTasks(ped)
                                        wavedFlag = false
                                        Wait(10000) -- here we add some delay before the next iteration
                                    end
                                else
                                    TaskPlayAnim(ped, npc.animation.dict, npc.animation.name, 8.0, -8.0, -1, 1, 0, false, false, false)
                                    isPlayingAnim = true
                                end
                            end
                        end
                    elseif GetDistanceBetweenCoords(playerCoords, npc.coords.x, npc.coords.y, npc.coords.z, true) >= Config.AnimDistance then
                        if isPlayingAnim or wavedFlag then
                            ClearPedTasks(ped)
                            isPlayingAnim = false
                            wavedFlag = false
                        end
                    end
                end
            end)      

        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetEntityCollision(ped, false,false)

        -- For floating text, you'll need to implement it yourself or use an existing solution
        -- Here's a simple implementation:
        Citizen.CreateThread(function()
            while true do
                Wait(0)
                local playerCoords = GetEntityCoords(GetPlayerPed(-1))
                if GetDistanceBetweenCoords(playerCoords, npc.coords.x, npc.coords.y, npc.coords.z, true) < 8.0 then
                    DrawText3D(npc.coords.x, npc.coords.y, npc.coords.z + 1, npc.text)
                end
            end
        end)
    end
end)




--Get Identifier NPC
Citizen.CreateThread(function()
    for i, npc in pairs(Config.NPCIdentifiers) do
        TriggerServerEvent('getNPCSkin', npc.identifier, npc)
    end
end)

RegisterNetEvent('setNPCSkin')
AddEventHandler('setNPCSkin', function(skin, npc)
    RequestModel(GetHashKey(skin.model))
    while not HasModelLoaded(GetHashKey(skin.model)) do
        Wait(1)
    end
    local ped = CreatePed(4, GetHashKey(skin.model), npc.coords.x, npc.coords.y, npc.coords.z-1, npc.coords.w, false, true)

    -- Apply face features
    for featureIndex, featureValue in pairs(skin.faceFeatures) do
        SetPedFaceFeature(ped, featureIndex, featureValue)
    end   

    for _, componentData in pairs(skin.components) do
        if componentData.component_id and componentData.drawable and componentData.texture then
            SetPedComponentVariation(ped, componentData.component_id, componentData.drawable, componentData.texture, 0)
        end
    end


    -- SetPedHeadBlendData(ped,1, 1, 1, 1, 1, 1, 0.5, 0.5, 1.0, false) --Refresh the appearance
    SetPedHeadBlendData(ped, 0,0,0,0,0,0,0,0,0, false)
    Wait(100)
    SetPedHairColor(ped, skin.hair.color, skin.hair.highlight)
    SetPedEyeColor(ped, skin.eyeColor)
    SetPedHeadBlendData(ped, skin.headBlend.shapeFirst, skin.headBlend.shapeSecond, 0, skin.headBlend.skinFirst, skin.headBlend.skinSecond, 0, skin.headBlend.skinMix, skin.headBlend.shapeMix, 0, false)   
    
    -- Apply head overlays
    for overlayIndex, overlayData in pairs(skin.headOverlays) do
        SetPedHeadOverlay(ped, overlayIndex, overlayData.style, overlayData.opacity)
        SetPedHeadOverlayColor(ped, overlayIndex, 1, overlayData.color, overlayData.color)
    end

    Citizen.CreateThread(function()
        local isPlayingAnim = false
        local wavedFlag = false
    
        while true do
            Wait(0)
            local playerCoords = GetEntityCoords(GetPlayerPed(-1))
    
            if GetDistanceBetweenCoords(playerCoords, npc.coords.x, npc.coords.y, npc.coords.z, true) < Config.AnimDistance then
                if not isPlayingAnim then
                    if type(npc.animation) == 'string' then
                        TaskStartScenarioInPlace(ped, npc.animation, 0, true)
                        isPlayingAnim = true
                    else
                        RequestAnimDict(npc.animation.dict)
                        while not HasAnimDictLoaded(npc.animation.dict) do
                            Wait(1)
                        end
                        if npc.animation.dict == "gestures@m@standing@casual" and npc.animation.name == "gesture_hello" then
                            if not wavedFlag and GetScriptTaskStatus(ped, 0x4924437D) == 7 then
                                TaskPlayAnim(ped, npc.animation.dict, npc.animation.name, 8.0, -8.0, -1, 1, 0, false, false, false)
                                wavedFlag = true
                                Citizen.Wait(1000)
                                ClearPedTasks(ped)
                                wavedFlag = false
                                Wait(10000) -- here we add some delay before the next iteration
                            end
                        else
                            TaskPlayAnim(ped, npc.animation.dict, npc.animation.name, 8.0, -8.0, -1, 1, 0, false, false, false)
                            isPlayingAnim = true
                        end
                    end
                end
            elseif GetDistanceBetweenCoords(playerCoords, npc.coords.x, npc.coords.y, npc.coords.z, true) >= Config.AnimDistance then
                if isPlayingAnim or wavedFlag then
                    ClearPedTasks(ped)
                    isPlayingAnim = false
                    wavedFlag = false
                end
            end
        end
    end)    

    

    SetEntityInvincible(ped, true)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityCollision(ped, false,false)

    Citizen.CreateThread(function()
        while true do
            Wait(0)
            local playerCoords = GetEntityCoords(GetPlayerPed(-1))
            if GetDistanceBetweenCoords(playerCoords, npc.coords.x, npc.coords.y, npc.coords.z, true) < 8.0 then
                local zAdjust = IsPedMale(ped) and 1 or 1
                DrawText3D(npc.coords.x, npc.coords.y, npc.coords.z + zAdjust, npc.text)
            end
        end
    end)
end)



function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local scale = ((1 / GetDistanceBetweenCoords(px, py, pz, x, y, z)) * 2) / (1 / GetGameplayCamFov()) * 100

    if onScreen then
        SetTextScale(0.4, 0.4)
        SetTextFont(0)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end



   -- Add tattoos
    -- Get current ped appearance
    --SetPedHeadBlendData(ped, 0, 0, 0, 0, 0, 0, 0, 0, 0, false) -- Refresh the appearance
    --local currentAppearance = exports.apple_appearance:getPedAppearance(ped)

    -- Loop through each zone in the skin's tattoos
 --[[   for zone, tattoos in pairs(skin.tattoos) do
        if #tattoos > 0 then  -- only process zones with tattoos
            for _, tattoo in pairs(tattoos) do
                print("Adding tattoo: "..tattoo.name.." in collection: "..tattoo.collection)  -- print out tattoo being added
                -- Add the tattoo to the current appearance
                table.insert(currentAppearance.tattoos[zone], {collection = tattoo.collection, name = tattoo.name})
            end
        else
            print("No tattoos for zone: "..zone)  -- print out zones without tattoos
        end
    end

    exports.apple_appearance:setPedAppearance(ped, currentAppearance)]]