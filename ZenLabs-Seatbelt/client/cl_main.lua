local seatbeltOn = false
local isBusy = false
local currentVehicle = nil

local function startSeatbeltProgress(text, sound)
    SendNUIMessage({
        action = "startProgress",
        text = text,
        sound = sound
    })
end

local function showNotify(title, description, type)
    lib.notify({
        title = title,
        description = description,
        type = type,
        position = 'center-right',
        style = {
            backgroundColor = "#0d0d0d",
            color = "#FFFFFF",
            borderRadius = "8px",
            padding = "10px 15px",
            boxShadow = "0 2px 8px rgba(0,0,0,0.7)"
        }
    })
end

local function WaitForProgress(ms)
    local canceled = false
    local elapsed = 0
    while elapsed < ms do
        Citizen.Wait(50)
        elapsed = elapsed + 50
        if IsControlPressed(0, 21) then
            canceled = true
            SendNUIMessage({ action = "cancelProgress" })
            break
        end
    end
    return not canceled
end

RegisterCommand('seatbelt', function()
    if isBusy then return end
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)

    if veh == 0 then
        showNotify("Seatbelt", "You must be in a vehicle to use your seatbelt.", "error")
        return
    end

    isBusy = true
    currentVehicle = veh

    if seatbeltOn then
        startSeatbeltProgress("Unfastening seatbelt...", "fast")
        local finished = WaitForProgress(3000)
        if finished then
            seatbeltOn = false
            showNotify("Seatbelt", "You have unfastened your seatbelt.", "error")
        else
            showNotify("Seatbelt", "Seatbelt unfastening canceled.", "error")
        end
    else
        startSeatbeltProgress("Fastening seatbelt...", "fast")
        local finished = WaitForProgress(3000)
        if finished then
            seatbeltOn = true
            showNotify("Seatbelt", "You have fastened your seatbelt.", "success")
        else
            showNotify("Seatbelt", "Seatbelt fastening canceled.", "error")
        end
    end

    isBusy = false
end)

RegisterKeyMapping('seatbelt', 'Toggle Seatbelt', 'keyboard', 'K')

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)

        if currentVehicle and veh == 0 and seatbeltOn then
            seatbeltOn = false
            showNotify("Seatbelt", "Seatbelt automatically unfastened.", "error")
            currentVehicle = nil
        elseif veh ~= 0 and veh ~= currentVehicle then
            seatbeltOn = false
            currentVehicle = veh
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and seatbeltOn then
            DisableControlAction(0, 75, true)
            DisableControlAction(27, 75, true)
        end
    end
end)
