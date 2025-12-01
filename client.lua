QBCore = exports['qb-core']:GetCoreObject()

local currentMission = nil
local blip = nil

-- Event to start mission
RegisterNetEvent('qb-carboost:startMission')
AddEventHandler('qb-carboost:startMission', function(missionData)
    currentMission = missionData

    -- Create blip for vehicle
    local veh = NetworkGetEntityFromNetworkId(missionData.netId)
    if DoesEntityExist(veh) then
        blip = AddBlipForEntity(veh)
        SetBlipSprite(blip, 225)  -- Car blip
        SetBlipColour(blip, 1)    -- Red
        SetBlipScale(blip, 0.8)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Target Vehicle")
        EndTextCommandSetBlipName(blip)
        SetBlipAsShortRange(blip, true)
    end

    TriggerEvent('QBCore:Notify', 'Mission started! Find and boost the vehicle.', 'info')
end)

-- Thread to check if player enters the vehicle
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if currentMission then
            local playerPed = PlayerPedId()
            local veh = GetVehiclePedIsIn(playerPed, false)
            if veh ~= 0 and NetworkGetNetworkIdFromEntity(veh) == currentMission.netId then
                -- Start hotwiring
                TriggerEvent('qb-carboost:startHotwire', veh)
            end
        end
    end
end)

-- Hotwire event
RegisterNetEvent('qb-carboost:startHotwire')
AddEventHandler('qb-carboost:startHotwire', function(veh)
    if currentMission and not currentMission.boosted then
        QBCore.Functions.Progressbar('hotwiring', 'Hotwiring vehicle...', Config.HotwireTime, false, true, {
            disableMovement = true,
            disableCarMovement = true,
            disableMouse = false,
        }, {
            animDict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
            anim = 'machinic_loop_mechandplayer',
            flags = 16,
        }, {}, {}, function()
            -- Success
            SetVehicleDoorsLocked(veh, 1)  -- Unlock
            currentMission.boosted = true
            TriggerServerEvent('qb-carboost:vehicleBoosted', currentMission.netId)
            if blip then
                RemoveBlip(blip)
                blip = nil
            end
            -- Create blip for dropoff
            blip = AddBlipForCoord(Config.Locations.dropoff.x, Config.Locations.dropoff.y, Config.Locations.dropoff.z)
            SetBlipSprite(blip, 1)  -- Destination
            SetBlipColour(blip, 2)  -- Green
            SetBlipScale(blip, 0.8)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("Drop-off Point")
            EndTextCommandSetBlipName(blip)
            SetBlipAsShortRange(blip, true)
        end, function()
            -- Cancel
            TriggerEvent('QBCore:Notify', 'Hotwiring cancelled.', 'error')
        end)
    end
end)

-- Thread to check delivery
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        if currentMission and currentMission.boosted then
            local playerPed = PlayerPedId()
            local veh = GetVehiclePedIsIn(playerPed, false)
            if veh ~= 0 and NetworkGetNetworkIdFromEntity(veh) == currentMission.netId then
                local coords = GetEntityCoords(playerPed)
                local dist = Vdist(coords.x, coords.y, coords.z, Config.Locations.dropoff.x, Config.Locations.dropoff.y, Config.Locations.dropoff.z)
                if dist < 10.0 then
                    -- Deliver
                    TriggerServerEvent('qb-carboost:deliverVehicle', currentMission.netId)
                    currentMission = nil
                    if blip then
                        RemoveBlip(blip)
                        blip = nil
                    end
                end
            end
        end
    end
end)

-- Police alert
RegisterNetEvent('qb-carboost:policeAlert')
AddEventHandler('qb-carboost:policeAlert', function(coords)
    -- Notify police (assuming QB-Core police job)
    -- This is simplistic; in practice, integrate with police script
    TriggerEvent('QBCore:Notify', 'Police alert: Vehicle theft in progress!', 'error')
    -- Could play sound or something
end)