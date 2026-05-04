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
            -- 🔴 Your existing Ripper logic (UNCHANGED)
            local cue2 = Instance.new("Sound")
            cue2.Parent = game.Workspace
            cue2.Name = "Spawn"
            cue2.SoundId = "rbxassetid://120374247267608"
            cue2.Volume = 10
            cue2.PlaybackSpeed = 0.6

            local room = workspace.CurrentRooms[tostring(currentRoom)]

            room.Assets.Light_Fixtures.LightStand.LightFixture.PointLight.Color = Color3.fromRGB(235, 0, 0)
            room.Assets.Light_Fixtures.LightStand.LightFixture.PointLight.Enabled = true
            room.Assets.Light_Fixtures.LightStand.LightFixture.PointLight.Brightness = 3
            room.Assets.Light_Fixtures.LightStand.LightFixture.PointLight.Range = 60
            room.Assets.Light_Fixtures.LightStand.LightFixture.Neon.Color = Color3.fromRGB(235, 0, 0)

            cue2:Play()

            local tween = game:GetService("TweenService")
            tween:Create(game.Lighting.MainColorCorrection, TweenInfo.new(9), {Saturation = 0}):Play()
            local TW = tween:Create(game.Lighting.MainColorCorrection, TweenInfo.new(1), {TintColor = Color3.fromRGB(255, 255, 255)})
            TW:Play()

            wait(1)

            ---====== Load spawner ======---
            local spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Entity%20Spawner/V2/Source.lua"))()

            ---====== Create entity ======---
            local entity = spawner.Create({
                Entity = {
                    Name = "Ripper",
                    Asset = "rbxassetid://12797541507",
                    HeightOffset = 2
                },
                Lights = {
                    Flicker = { Enabled = false, Duration = 1 },
                    Shatter = false,
                    Repair = false
                },
                Earthquake = { Enabled = false },
                CameraShake = {
                    Enabled = true,
                    Range = 100,
                    Values = {2, 20, 0.1, 1.5}
                },
                Movement = {
                    Speed = 100,
                    Delay = 3,
                    Reversed = false
                },
                Rebounding = {
                    Enabled = false,
                    Type = "Blitz",
                    Min = 1,
                    Max = 1,
                    Delay = 2
                },
                Damage = {
                    Enabled = true,
                    Range = 50,
                    Amount = 125
                },
                Crucifixion = {
                    Enabled = true,
                    Range = 40,
                    Resist = false,
                    Break = true
                },
                Death = {
                    Type = "Guiding",
                    Hints = {
                        "You died to Ripper…",
                        "The lights will turn red when he appears.",
                        "Hide when he does that!",
                        "Im sure youll make it!"
                    },
                    Cause = "Ripper"
                }
            })

            entity:Run()

            -- Restore lighting after
            wait(10)
            tween:Create(game.Lighting.MainColorCorrection, TweenInfo.new(9), {Saturation = 0}):Play()
            tween:Create(game.Lighting.MainColorCorrection, TweenInfo.new(1), {TintColor = Color3.fromRGB(255, 255, 255)}):Play()
        end)
    end)
end)()