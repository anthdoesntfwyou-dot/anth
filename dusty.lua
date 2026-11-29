-- DUSTY TRIP | ANTH Hub v1.0
-- A Dusty Trip by Jandel's Road Trip - drive as far as you can, scavenge food / fuel / water / oil
-- Simple UI for Solara PC. PlayerGui only, no CoreGui, no tabs, no clones.
-- Safe Mode ON by default: stepwise teleports, capped speed. No full anti-cheat bypass exists.
-- Alt only. Teleporting / flying / speed can still get flagged server-side.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

if _G.ANTH_DUSTY_RUNID == nil then
    _G.ANTH_DUSTY_RUNID = 0
end
_G.ANTH_DUSTY_RUNID = _G.ANTH_DUSTY_RUNID + 1
local RunId = _G.ANTH_DUSTY_RUNID

local function isMine()
    return _G.ANTH_DUSTY_RUNID == RunId
end

local function getHRP()
    local c = LocalPlayer.Character
    if c == nil then return nil end
    return c:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local c = LocalPlayer.Character
    if c == nil then return nil end
    return c:FindFirstChildOfClass("Humanoid")
end

-- cleanup old copies
pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg ~= nil then
        local old = pg:FindFirstChild("DustyANTH")
        if old ~= nil then old:Destroy() end
        local old2 = pg:FindFirstChild("DustyANTHLogo")
        if old2 ~= nil then old2:Destroy() end
    end
end)

-- settings, everything OFF except Safe Mode
local S = {}
S.SafeMode = true
S.Fly = false
S.Speed = false
S.Noclip = false
S.InfJump = false
S.PlayerESP = false
S.ItemESP = false
S.FoodESP = true
S.AutoEat = false
local playerIndex = 0
local flySpeed = 30

local function log(msg)
    print("[Dusty v1.0] " .. msg)
end

local function safeTeleport(pos)
    local hrp = getHRP()
    if hrp == nil then return end
    if S.SafeMode then
        local cur = hrp.CFrame.Position
        local dist = (pos - cur).Magnitude
        local steps = math.ceil(dist / 20)
        if steps < 1 then steps = 1 end
        if steps > 25 then steps = 25 end
        for i = 1, steps do
            if not isMine() then return end
            local h2 = getHRP()
            if h2 == nil then return end
            local t = i / steps
            local np = cur:Lerp(pos, t)
            local tw = TweenService:Create(h2, TweenInfo.new(0.35, Enum.EasingStyle.Linear), {CFrame = CFrame.new(np)})
            tw:Play()
            tw.Completed:Wait()
        end
    else
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

local function getPlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local c = p.Character
            if c ~= nil then
                local h = c:FindFirstChild("HumanoidRootPart")
                if h ~= nil then
                    table.insert(list, p)
                end
            end
        end
    end
    return list
end

local function goToNextPlayer()
    local list = getPlayers()
    if #list == 0 then
        log("No other players")
        return
    end
    playerIndex = playerIndex + 1
    if playerIndex > #list then playerIndex = 1 end
    local p = list[playerIndex]
    local c = p.Character
    if c == nil then return end
    local h = c:FindFirstChild("HumanoidRootPart")
    if h == nil then return end
    log("Going to " .. p.Name .. " (" .. tostring(playerIndex) .. "/" .. tostring(#list) .. ")")
    safeTeleport(h.CFrame.Position)
end

local function goToCar()
    local best = nil
    local bestDist = 100000
    local hrp = getHRP()
    if hrp == nil then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("VehicleSeat") then
            local dist = (d.Position - hrp.Position).Magnitude
            if dist < bestDist then
                bestDist = dist
                best = d
            end
        end
    end
    if best ~= nil then
        log("Going to car, " .. tostring(math.floor(bestDist)) .. " studs")
        safeTeleport(best.Position)
    else
        log("No car / VehicleSeat found nearby")
    end
end

-- item matching for ESP + teleport to food
local FOOD_WORDS = {"Burger", "Pizza", "Sandwich", "Apple", "Banana", "Bread", "Food", "Snack", "Soda", "Cola", "Donut", "Cake", "Meat", "Chicken", "Soup", "Water", "Milk", "Juice"}
local FUEL_WORDS = {"Gas", "Fuel", "Diesel", "Oil", "Can"}
local ITEM_WORDS = {"Gun", "Rifle", "Pistol", "Shotgun", "Axe", "Dynamite", "Engine", "Wheel", "Tire", "Radiator", "Bottle", "Cap"}

local function matchWords(name, words)
    local lower = string.lower(name)
    for _, w in ipairs(words) do
        if string.find(lower, string.lower(w)) then return true end
    end
    return false
end

local function isFoodItem(obj)
    return matchWords(obj.Name, FOOD_WORDS)
end

local function isUsefulItem(obj)
    if matchWords(obj.Name, FOOD_WORDS) then return true end
    if matchWords(obj.Name, FUEL_WORDS) then return true end
    if matchWords(obj.Name, ITEM_WORDS) then return true end
    return false
end

local function getItemRoot(obj)
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") then
        local p = obj.PrimaryPart
        if p ~= nil then return p end
        local h = obj:FindFirstChild("Handle")
        if h ~= nil and h:IsA("BasePart") then return h end
        for _, d in ipairs(obj:GetDescendants()) do
            if d:IsA("BasePart") then return d end
        end
    end
    if obj:IsA("Tool") then
        local h = obj:FindFirstChild("Handle")
        if h ~= nil then return h end
    end
    return nil
end

local function clearESP()
    for _, p in ipairs(Players:GetPlayers()) do
        local c = p.Character
        if c ~= nil then
            local hl = c:FindFirstChild("DustyESP")
            if hl ~= nil then hl:Destroy() end
            local bb = c:FindFirstChild("DustyTag")
            if bb ~= nil then bb:Destroy() end
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        local hl = d:FindFirstChild("DustyESP")
        if hl ~= nil then hl:Destroy() end
        local bb = d:FindFirstChild("DustyTag")
        if bb ~= nil then bb:Destroy() end
    end
end

local function addTag(parent, text, color)
    if parent:FindFirstChild("DustyTag") ~= nil then return end
    local hrp = nil
    if parent:IsA("Model") then
        hrp = parent:FindFirstChild("HumanoidRootPart")
        if hrp == nil then hrp = getItemRoot(parent) end
    else
        hrp = parent
    end
    if hrp == nil then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "DustyTag"
    bb.Size = UDim2.new(0, 120, 0, 20)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = parent
    local tl = Instance.new("TextLabel")
    tl.Size = UDim2.new(1, 0, 1, 0)
    tl.BackgroundTransparency = 1
    tl.Text = text
    tl.TextColor3 = color
    tl.TextScaled = true
    tl.Font = Enum.Font.GothamBold
    tl.Parent = bb
end

local function updateESP()
    if not isMine() then return end
    clearESP()
    if S.PlayerESP then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer then
                local c = p.Character
                if c ~= nil then
                    local hum = c:FindFirstChildOfClass("Humanoid")
                    local hrp = c:FindFirstChild("HumanoidRootPart")
                    if hum ~= nil and hrp ~= nil then
                        local hl = Instance.new("Highlight")
                        hl.Name = "DustyESP"
                        hl.FillColor = Color3.fromRGB(255, 60, 60)
                        hl.FillTransparency = 0.6
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.Parent = c
                        local myHrp = getHRP()
                        local d = 0
                        if myHrp ~= nil then d = math.floor((hrp.Position - myHrp.Position).Magnitude) end
                        addTag(c, p.Name .. " " .. tostring(math.floor(hum.Health)) .. "hp " .. tostring(d) .. "m", Color3.fromRGB(255, 80, 80))
                    end
                end
            end
        end
    end
    if S.ItemESP or S.FoodESP then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart") then
                local isFood = isFoodItem(d)
                local isUseful = isUsefulItem(d)
                if (S.FoodESP and isFood) or (S.ItemESP and isUseful) then
                    local root = getItemRoot(d)
                    if root ~= nil then
                        local hl = Instance.new("Highlight")
                        hl.Name = "DustyESP"
                        if isFood then
                            hl.FillColor = Color3.fromRGB(60, 255, 90)
                        else
                            hl.FillColor = Color3.fromRGB(255, 170, 0)
                        end
                        hl.FillTransparency = 0.6
                        hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                        hl.Parent = d
                        addTag(d, d.Name, Color3.fromRGB(255, 255, 255))
                    end
                end
            end
        end
    end
end

local function goToNearestFood()
    local hrp = getHRP()
    if hrp == nil then return end
    local best = nil
    local bestDist = 100000
    local bestPos = nil
    for _, d in ipairs(workspace:GetDescendants()) do
        if isFoodItem(d) then
            local root = getItemRoot(d)
            if root ~= nil then
                local dist = (root.Position - hrp.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = d
                    bestPos = root.Position
                end
            end
        end
    end
    if best ~= nil and bestPos ~= nil then
        log("Food: " .. best.Name .. " " .. tostring(math.floor(bestDist)) .. "m")
        safeTeleport(bestPos)
    else
        log("No food found - try Item ESP on, drive to a building")
    end
end

local function tryEat()
    local c = LocalPlayer.Character
    if c == nil then return end
    local hum = c:FindFirstChildOfClass("Humanoid")
    if hum == nil then return end
    if hum.Health > 50 then return end
    for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") and isFoodItem(tool) then
            hum:EquipTool(tool)
            task.wait(0.2)
            tool:Activate()
            log("Ate " .. tool.Name)
            return
        end
    end
end

-- Fly / Speed / Noclip loops
task.spawn(function()
    while isMine() do
        task.wait(0.1)
        local hum = getHum()
        local hrp = getHRP()
        if hum ~= nil and hrp ~= nil then
            if S.Speed then
                if S.SafeMode then
                    hum.WalkSpeed = 28
                else
                    hum.WalkSpeed = 40
                end
            else
                hum.WalkSpeed = 16
            end
            if S.Noclip then
                local c = LocalPlayer.Character
                if c ~= nil then
                    for _, part in ipairs(c:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end
            if S.Fly then
                local dir = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - workspace.CurrentCamera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + workspace.CurrentCamera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
                if dir.Magnitude > 0 then
                    hrp.Velocity = dir.Unit * flySpeed
                else
                    hrp.Velocity = Vector3.new(0, 0, 0)
                end
            end
        end
    end
end)

task.spawn(function()
    while isMine() do
        task.wait(2)
        if S.AutoEat then tryEat() end
        if S.PlayerESP or S.ItemESP or S.FoodESP then updateESP() end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHum()
        if hum ~= nil then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    if S.PlayerESP or S.ItemESP or S.FoodESP then updateESP() end
end)

-- Simple UI - PlayerGui only, plain Frame + big buttons
local pg = LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "DustyANTH"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 500, 0, 460)
main.Position = UDim2.new(0.5, -250, 0.5, -230)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
main.BorderSizePixel = 0
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 40)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Dusty Trip | v1.0"
title.TextColor3 = Color3.fromRGB(255, 200, 60)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = main

local logo = Instance.new("TextButton")
logo.Name = "DustyANTHLogo"
logo.Size = UDim2.new(0, 70, 0, 40)
logo.Position = UDim2.new(0, 10, 0.5, -20)
logo.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
logo.Text = "DUSTY"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 16
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui

closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    logo.Visible = true
end)
logo.MouseButton1Click:Connect(function()
    main.Visible = true
    logo.Visible = false
end)

local function makeBtn(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 230, 0, 36)
    b.Position = UDim2.new(0, 15, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 16
    b.Font = Enum.Font.GothamBold
    b.Parent = main
    b.MouseButton1Click:Connect(callback)
    return b
end

local function makeToggle(text, y, key, onChange)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 230, 0, 36)
    b.Position = UDim2.new(0, 255, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    local function refresh()
        if S[key] then
            b.Text = text .. ": ON"
            b.BackgroundColor3 = Color3.fromRGB(30, 150, 60)
        else
            b.Text = text .. ": OFF"
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        end
    end
    refresh()
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        refresh()
        if onChange ~= nil then onChange() end
        log(text .. " " .. tostring(S[key]))
    end)
    return b
end

makeBtn("Go To Next Player", 50, goToNextPlayer)
makeBtn("Go To Nearest Food", 95, goToNearestFood)
makeBtn("Go To Car", 140, goToCar)
makeBtn("Eat Food Now", 185, tryEat)
makeBtn("Clear ESP", 230, clearESP)
makeBtn("Check Anti-Cheat", 275, function()
    log("No full bypass - Safe Mode ON, stepwise teleports, capped speed")
    log("Dusty Trip checks teleport distance / speed server-side, alt only")
end)
local infBtn = makeBtn("Inf Jump: OFF", 320, function()
    S.InfJump = not S.InfJump
    if S.InfJump then
        infBtn.Text = "Inf Jump: ON"
    else
        infBtn.Text = "Inf Jump: OFF"
    end
end)

makeToggle("Safe Mode", 50, "SafeMode", nil)
makeToggle("Food ESP", 95, "FoodESP", updateESP)
makeToggle("Item ESP", 140, "ItemESP", updateESP)
makeToggle("Player ESP", 185, "PlayerESP", updateESP)
makeToggle("Auto Eat", 230, "AutoEat", nil)
makeToggle("Fly", 275, "Fly", nil)
makeToggle("Speed", 320, "Speed", nil)
makeToggle("Noclip", 365, "Noclip", nil)

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -20, 0, 20)
note.Position = UDim2.new(0, 10, 0, 435)
note.BackgroundTransparency = 1
note.Text = "RightShift toggle | Safe Mode ON | Alt only"
note.TextColor3 = Color3.fromRGB(180, 180, 180)
note.TextSize = 13
note.Font = Enum.Font.Gotham
note.TextXAlignment = Enum.TextXAlignment.Left
note.Parent = main

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        if main.Visible then logo.Visible = false end
    end
end)

log("DUSTY v1.0 LOADED - Safe Mode ON")
print("[Dusty v1.0] gui parented")
