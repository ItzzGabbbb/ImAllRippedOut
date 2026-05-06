-- Ripper Entity
coroutine.wrap(function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")

    local LatestRoom = ReplicatedStorage.GameData.LatestRoom

    -- Allowed room ranges
    local validRanges = {
        {15, 20},
        {41, 47},
        {55, 69},
        {83, 87},
        {91, 97}
    }

    local hasSpawned = false -- ensures it only spawns once

    local function isValidRoom(roomNumber)
        for _, range in ipairs(validRanges) do
            if roomNumber >= range[1] and roomNumber <= range[2] then
                return true
            end
        end
        return false
    end

    LatestRoom.Changed:Connect(function()
        if hasSpawned then return end

        local currentRoom = LatestRoom.Value

        -- ✅ Check if room is in allowed ranges
        if not isValidRoom(currentRoom) then
            return
        end

        -- 🚫 Prevent spawning during Seek chase
        if Workspace:FindFirstChild("SeekMoving") 
        or Workspace:FindFirstChild("SeekMovingNew") 
        or Workspace:FindFirstChild("SeekMovingNewClone") then
            warn("Ripper prevented: Seek active")
            return
        end

        hasSpawned = true -- guarantee only once

        wait(0)

        pcall(function()
           local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create ClientModules folder if it doesn't exist
local clientModules = ReplicatedStorage:FindFirstChild("ClientModules")
if not clientModules then
    clientModules = Instance.new("Folder")
    clientModules.Name = "ClientModules"
    clientModules.Parent = ReplicatedStorage
end

-- Find ModulesClient folder
local modulesClient = ReplicatedStorage:FindFirstChild("ModulesClient")
if modulesClient then
    local moduleEvents = modulesClient:FindFirstChild("Module_Events")
    if moduleEvents then
        local clone = moduleEvents:Clone()
        clone.Parent = clientModules
        print("Successfully cloned Module_Events into ClientModules!")
    else
        warn("Module_Events not found inside ModulesClient!")
    end
else
    warn("ModulesClient folder not found in ReplicatedStorage!")
end
wait(0.1)
getgenv().RipperEncountered = getgenv().RipperEncountered or false

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local CurrentRooms = workspace:WaitForChild("CurrentRooms")

local saved = {}

local function tweenLighting(goal, time)
	local info = TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	TweenService:Create(Lighting, info, goal):Play()
end

local function playWarningSound()
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://101665501585468"
	sound.Volume = 0.7
	sound.Parent = workspace
	sound:Play()

	task.delay(7, function()
		sound:Destroy()
	end)
end

local function makeRed()
	saved.Lighting = {
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		ColorShift_Top = Lighting.ColorShift_Top,
		ColorShift_Bottom = Lighting.ColorShift_Bottom
	}

	tweenLighting({
		Ambient = Color3.fromRGB(255, 0, 0),
		OutdoorAmbient = Color3.fromRGB(255, 0, 0),
		ColorShift_Top = Color3.fromRGB(255, 0, 0),
		ColorShift_Bottom = Color3.fromRGB(255, 0, 0)
	}, 0.6)

	task.delay(0.75, playWarningSound)

	for _, room in ipairs(CurrentRooms:GetChildren()) do
		saved[room] = saved[room] or {}

		for _, obj in ipairs(room:GetDescendants()) do
			if obj:IsA("Light") then
				saved[room][obj] = { Color = obj.Color }

				TweenService:Create(obj, TweenInfo.new(0.6), {
					Color = Color3.fromRGB(255, 0, 0)
				}):Play()

			elseif obj:IsA("BasePart") and obj.Name == "Neon" then
				saved[room][obj] = { Color = obj.Color }

				TweenService:Create(obj, TweenInfo.new(0.6), {
					Color = Color3.fromRGB(255, 0, 0)
				}):Play()
			end
		end
	end
end

local function restore()
	if saved.Lighting then
		tweenLighting({
			Ambient = saved.Lighting.Ambient,
			OutdoorAmbient = saved.Lighting.OutdoorAmbient,
			ColorShift_Top = saved.Lighting.ColorShift_Top,
			ColorShift_Bottom = saved.Lighting.ColorShift_Bottom
		}, 1)
	end

	for room, objects in pairs(saved) do
		if typeof(room) == "Instance" and room.Parent then
			for obj, props in pairs(objects) do
				if typeof(obj) == "Instance" and obj.Parent then
					TweenService:Create(obj, TweenInfo.new(1), props):Play()
				end
			end
		end
	end
end

task.spawn(function()
	makeRed()
	task.wait(25)
	restore()
end)

wait(0)

---====== Load spawner ======---
local spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Entity%20Spawner/V2/Source.lua"))()

---====== Create entity ======---
local entity = spawner.Create({
	Entity = {
		Name = "Ripper",
		Asset = "rbxassetid://12797541507",
		HeightOffset = 6
	},
	Lights = {
		Flicker = {
			Enabled = false
		},
		Shatter = false,
		Repair = false
	},
	Earthquake = {
		Enabled = false
	},
	CameraShake = {
		Enabled = true,
		Range = 150,
		Values = {2, 25, 0.15, 1}
	},
	Movement = {
		Speed = 100,
		Delay = 7,
		Reversed = false
	},
	Rebounding = {
		Enabled = false
	},
	Damage = {
		Enabled = true, -- (you said testing)
		Range = 40,
		Amount = 100
	},
	Crucifixion = {
		Enabled = true,
		Range = 41,
		Resist = false,
		Break = false
	},
	Death = {
		Type = "Guiding",
		Hints = {
			"You died to ripper...",
			"Whenever he spawns, the lights turn red, and he screams loudly...",
			"Hide when that happens!",
			"Im sure you'll make it!"
		},
		Cause = "Ripper"
	}
})

---====== Debug / Logic ======---
entity:SetCallback("OnSpawned", function()
	print("Ripper has spawned")
end)

entity:SetCallback("OnStartMoving", function()
	print("Ripper has started moving")
end)

entity:SetCallback("OnEnterRoom", function(room, firstTime)
	if firstTime then
		print("Ripper entered room: " .. room.Name)
	end
end)

entity:SetCallback("OnLookAt", function(lineOfSight)
	if lineOfSight then
		print("Player is looking at Ripper")
	end
end)

entity:SetCallback("OnDespawning", function()
	print("Ripper is despawning")
end)

entity:SetCallback("OnDespawned", function()
	print("Ripper has despawned")

	-- Only once per game session + only if survived
	if not getgenv().RipperEncountered then
		local player = game.Players.LocalPlayer

		if player.Character and player.Character:FindFirstChild("Humanoid") then
			if player.Character.Humanoid.Health > 0 then
				
				getgenv().RipperEncountered = true

				local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/Voor-Pr00/Achivements/refs/heads/main/Voorpr0"))()

				achievementGiver({
					Title = "Torn Apart",
					Desc = "Don't Leave Too Early...",
					Reason = "Encounter Ripper.",
					Image = "rbxassetid://12231244908"
				})
			end
		end
	end
end)

entity:SetCallback("OnDamagePlayer", function(newHealth)
	if newHealth == 0 then
		print("Ripper killed the player")
	end
end)

---====== Run entity ======---
entity:Run()
        end)
    end)
end)()
