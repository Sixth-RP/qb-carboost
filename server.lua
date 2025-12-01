QBCore = exports['qb-core']:GetCoreObject()

local activeMissions = {}  -- Track active missions per player

-- Function to start boost
local function startBoost(src)
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    -- Check required job
    if Config.RequiredJob ~= '' and Player.PlayerData.job.name ~= Config.RequiredJob then
        TriggerClientEvent('QBCore:Notify', src, 'You are not authorized for this job!', 'error')
        return
    end

    -- Check cooldown
    if activeMissions[src] and activeMissions[src].cooldown > os.time() then
        TriggerClientEvent('QBCore:Notify', src, 'You must wait before starting another boost!', 'error')
        return
    end

    -- Select random vehicle
    local vehicleData = Config.Vehicles[math.random(#Config.Vehicles)]

    -- Spawn vehicle at a random location (for simplicity, near player, but in practice, define spots)
    local playerPed = GetPlayerPed(src)
    local playerCoords = GetEntityCoords(playerPed)
    local spawnCoords = vector3(playerCoords.x + math.random(-500, 500), playerCoords.y + math.random(-500, 500), playerCoords.z)

    -- Ensure ground level
    local _, groundZ = GetGroundZFor_3dCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z + 100.0, true)
    spawnCoords = vector3(spawnCoords.x, spawnCoords.y, groundZ + 1.0)

    -- Create vehicle
    local veh = CreateVehicle(GetHashKey(vehicleData.model), spawnCoords.x, spawnCoords.y, spawnCoords.z, 0.0, true, true)
    while not DoesEntityExist(veh) do
        Wait(100)
    end

    -- Set vehicle as mission vehicle
    activeMissions[src] = {
        vehicle = veh,
        netId = NetworkGetNetworkIdFromEntity(veh),
        data = vehicleData,
        startTime = os.time(),
        cooldown = os.time() + Config.Cooldown
    }

    -- Lock the vehicle
    SetVehicleDoorsLocked(veh, 2)

    -- Send to client
    TriggerClientEvent('qb-carboost:startMission', src, activeMissions[src])
end

-- Command to start boost (for testing, or integrate with target)
QBCore.Commands.Add('startboost', 'Start a car boost mission', {}, false, function(source)
    startBoost(source)
end)

-- Event to start boost (for tablet integration)
RegisterNetEvent('qb-carboost:startBoost')
AddEventHandler('qb-carboost:startBoost', function()
    startBoost(source)
end)

-- Event when vehicle is boosted (hotwired)
RegisterNetEvent('qb-carboost:vehicleBoosted')
AddEventHandler('qb-carboost:vehicleBoosted', function(netId)
    local src = source
    if not activeMissions[src] or activeMissions[src].netId ~= netId then return end

    -- Alert police if chance
    if math.random(1, 100) <= Config.PoliceAlertChance then
        TriggerClientEvent('qb-carboost:policeAlert', -1, GetEntityCoords(GetPlayerPed(src)))
    end

    TriggerClientEvent('QBCore:Notify', src, 'Vehicle boosted! Deliver it to the drop-off point.', 'success')
end)

-- Event when delivered
RegisterNetEvent('qb-carboost:deliverVehicle')
AddEventHandler('qb-carboost:deliverVehicle', function(netId)
    local src = source
    if not activeMissions[src] or activeMissions[src].netId ~= netId then return end

    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    -- Give reward
    local reward = activeMissions[src].data.reward
    if Config.RewardType == 'cash' then
        Player.Functions.AddMoney('cash', reward)
    else
        Player.Functions.AddMoney('bank', reward)
    end

    -- Delete vehicle
    local veh = NetworkGetEntityFromNetworkId(netId)
    if DoesEntityExist(veh) then
        DeleteEntity(veh)
    end

    -- Clear mission
    activeMissions[src] = nil

    TriggerClientEvent('QBCore:Notify', src, 'Vehicle delivered! You received $' .. reward, 'success')
end)

-- Cleanup on player disconnect
AddEventHandler('playerDropped', function()
    local src = source
    if activeMissions[src] then
        local veh = NetworkGetEntityFromNetworkId(activeMissions[src].netId)
        if DoesEntityExist(veh) then
            DeleteEntity(veh)
        end
        activeMissions[src] = nil
    end
end)