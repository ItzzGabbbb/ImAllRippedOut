-- Ripper Entity
coroutine.wrap(function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")

    local LatestRoom = ReplicatedStorage.GameData.LatestRoom

    -- Room ranges
    local ranges = {
        {15, 20},
        {41, 47},
        {55, 69},
        {83, 87},
        {91, 97}
    }

    local currentRangeIndex = 1
    local rangeUsed = false
    local targetRoom = nil

    local function isSeekActive()
        return Workspace:FindFirstChild("SeekMoving") 
            or Workspace:FindFirstChild("SeekMovingNew") 
            or Workspace:FindFirstChild("SeekMovingNewClone")
    end

    LatestRoom.Changed:Connect(function()
        local room = LatestRoom.Value
        local range = ranges[currentRangeIndex]
        if not range then return end

        -- Pick random door for this range
        if not targetRoom then
            targetRoom = math.random(range[1], range[2])
            print("Ripper will spawn at room:", targetRoom)
        end

        -- If passed range → move to next
        if room > range[2] then
            currentRangeIndex += 1
            rangeUsed = false
            targetRoom = nil
            return
        end

        -- Spawn only on chosen room
        if room == targetRoom and not rangeUsed then
            rangeUsed = true

            -- 🚫 Skip if Seek active
            if isSeekActive() then
                warn("Ripper skipped due to Seek at room:", room)
                return
            end

            task.spawn(function()
                pcall(function()

                    getgenv().RipperEncountered = getgenv().RipperEncountered or false

                    local Lighting = game:GetService("Lighting")
                    local TweenService = game:GetService("TweenService")
                    local CurrentRooms = workspace:WaitForChild("CurrentRooms")

                    local saved = {}

                    local function tweenLighting(goal, time)
                        TweenService:Create(Lighting, TweenInfo.new(time, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), goal):Play()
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

                    --- ENTITY SPAWN ---
                    local spawner = loadstring(game:HttpGet(
                        "https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Entity%20Spawner/V2/Source.lua"
                    ))()

                    local entity = spawner.Create({
                        Entity = {
                            Name = "Ripper",
                            Asset = "rbxassetid://12797541507",
                            HeightOffset = 6
                        },
                        Lights = {
                            Flicker = { Enabled = false },
                            Shatter = false,
                            Repair = false
                        },
                        Earthquake = { Enabled = false },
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
                        Rebounding = { Enabled = false },
                        Damage = {
                            Enabled = true,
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

                    entity:SetCallback("OnDespawned", function()
                        if not getgenv().RipperEncountered then
                            local player = game.Players.LocalPlayer
                            if player.Character and player.Character:FindFirstChild("Humanoid") then
                                if player.Character.Humanoid.Health > 0 then
                                    getgenv().RipperEncountered = true

                                    local achievementGiver = loadstring(game:HttpGet(
                                        "https://raw.githubusercontent.com/Voor-Pr00/Achivements/refs/heads/main/Voorpr0"
                                    ))()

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

                    entity:Run()

                end)
            end)
        end
    end)
end)()
