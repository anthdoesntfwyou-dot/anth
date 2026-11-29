-- DUSTY TRIP | ANTH Hub v1.3
-- Restyled like Jailbreak for Gooners: red header, pill tabs, red checkbox rows, red log.
-- Fixes from v1.1: teleport now reaches FAR players/food/car (was capped at 500 studs),
-- ESP now uses name tags + Highlight, scans parts too, not just Models.
-- PlayerGui only, Solara PC. Safe Mode ON by default. No full anti-cheat bypass. Alt only.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

if _G.ANTH_DUSTY_RUNID == nil then _G.ANTH_DUSTY_RUNID = 0 end
_G.ANTH_DUSTY_RUNID = _G.ANTH_DUSTY_RUNID + 1
local RunId = _G.ANTH_DUSTY_RUNID
local function isMine() return _G.ANTH_DUSTY_RUNID == RunId end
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

pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg ~= nil then
        local o = pg:FindFirstChild("DustyANTH")
        if o ~= nil then o:Destroy() end
    end
end)

local S = {}
S.SafeMode = true
S.Fly = false
S.Speed = false
S.Noclip = false
S.InfJump = false
S.PlayerESP = false
S.ItemESP = false
S.FoodESP = false
S.AutoEat = false
local playerIndex = 0
local logLines = {}

local logBox = nil
local function log(m)
    print("[Dusty v1.3] " .. m)
    table.insert(logLines, 1, m)
    if #logLines > 4 then table.remove(logLines, 5) end
    if logBox ~= nil then
        logBox.Text = table.concat(logLines, "\n")
    end
end

-- TELEPORT FIX: v1.1 capped at 25 steps x 20 studs = 500 studs max.
-- Dusty Trip players / food / cars are often 1000+ studs away, so it never arrived.
-- Now 50-stud steps, up to 200 steps, 0.2s each. Still stepwise, still Safe Mode.
local function safeTeleport(pos)
    local hrp = getHRP()
    if hrp == nil then log("No character yet - respawn first") return end
    local cur = hrp.CFrame.Position
    local dist = (pos - cur).Magnitude
    log("Teleport " .. tostring(math.floor(dist)) .. "m")
    if S.SafeMode then
        local steps = math.ceil(dist / 50)
        if steps < 1 then steps = 1 end
        if steps > 200 then steps = 200 end
        for i = 1, steps do
            if not isMine() then return end
            local h2 = getHRP()
            if h2 == nil then return end
            local tw = TweenService:Create(h2, TweenInfo.new(0.2, Enum.EasingStyle.Linear), {CFrame = CFrame.new(cur:Lerp(pos, i / steps))})
            tw:Play()
            tw.Completed:Wait()
        end
    else
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
    local hrp2 = getHRP()
    if hrp2 ~= nil then
        local left = math.floor((hrp2.CFrame.Position - pos).Magnitude)
        log("Arrived, " .. tostring(left) .. "m off target")
    end
end

local function goToNextPlayer()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character ~= nil and p.Character:FindFirstChild("HumanoidRootPart") ~= nil then
            table.insert(list, p)
        end
    end
    if #list == 0 then log("No other players in server") return end
    playerIndex = playerIndex + 1
    if playerIndex > #list then playerIndex = 1 end
    local p = list[playerIndex]
    local h = p.Character:FindFirstChild("HumanoidRootPart")
    log("Going to " .. p.Name .. " " .. tostring(playerIndex) .. "/" .. tostring(#list))
    safeTeleport(h.Position)
end

local FOOD = {"burger", "pizza", "sandwich", "apple", "banana", "bread", "donut", "cake", "chicken", "soda", "cola", "food", "snack", "meat", "soup"}
local function isFoodName(n)
    local l = string.lower(n)
    for _, w in ipairs(FOOD) do
        if string.find(l, w, 1, true) then return true end
    end
    return false
end
local function isUsefulName(n)
    local l = string.lower(n)
    if isFoodName(n) then return true end
    if string.find(l, "gas", 1, true) then return true end
    if string.find(l, "fuel", 1, true) then return true end
    if string.find(l, "dynamite", 1, true) then return true end
    if string.find(l, "engine", 1, true) then return true end
    if string.find(l, "wheel", 1, true) then return true end
    if string.find(l, "gun", 1, true) then return true end
    return false
end
local function itemRoot(m)
    if m:IsA("BasePart") then return m end
    if m:IsA("Model") then
        if m.PrimaryPart ~= nil then return m.PrimaryPart end
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then return d end
        end
    end
    if m:IsA("Tool") then
        local h = m:FindFirstChild("Handle")
        if h ~= nil then return h end
    end
    return nil
end

local function clearESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character ~= nil then
            local hl = p.Character:FindFirstChild("DustyESP")
            if hl ~= nil then hl:Destroy() end
            local bb = p.Character:FindFirstChild("DustyTag")
            if bb ~= nil then bb:Destroy() end
        end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart") then
            local hl = d:FindFirstChild("DustyESP")
            if hl ~= nil then hl:Destroy() end
            local bb = d:FindFirstChild("DustyTag")
            if bb ~= nil then bb:Destroy() end
        end
    end
    log("ESP cleared")
end

local function addTag(parent, root, text, color)
    if parent:FindFirstChild("DustyTag") ~= nil then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "DustyTag"
    bb.Size = UDim2.new(0, 140, 0, 20)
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
    pcall(clearESP)
    local hrp = getHRP()
    if hrp == nil then log("ESP: no character") return end
    local count = 0
    if S.PlayerESP then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character ~= nil then
                local h = p.Character:FindFirstChild("HumanoidRootPart")
                if h ~= nil then
                    local hl = Instance.new("Highlight")
                    hl.Name = "DustyESP"
                    hl.FillColor = Color3.fromRGB(255, 60, 60)
                    hl.FillTransparency = 0.6
                    hl.Parent = p.Character
                    addTag(p.Character, h, p.Name, Color3.fromRGB(255, 80, 80))
                    count = count + 1
                end
            end
        end
    end
    if S.FoodESP or S.ItemESP then
        for _, d in ipairs(workspace:GetDescendants()) do
            if count > 80 then break end
            if d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart") then
                local want = false
                local food = isFoodName(d.Name)
                if S.FoodESP and food then want = true end
                if S.ItemESP and isUsefulName(d.Name) then want = true end
                if want then
                    local root = itemRoot(d)
                    if root ~= nil and (root.Position - hrp.Position).Magnitude < 800 then
                        if d:IsA("Model") or d:IsA("Tool") then
                            local hl = Instance.new("Highlight")
                            hl.Name = "DustyESP"
                            if food then hl.FillColor = Color3.fromRGB(60, 255, 90) else hl.FillColor = Color3.fromRGB(255, 170, 0) end
                            hl.FillTransparency = 0.6
                            hl.Parent = d
                        end
                        addTag(d, root, d.Name, Color3.fromRGB(255, 255, 255))
                        count = count + 1
                    end
                end
            end
        end
    end
    log("ESP: " .. tostring(count) .. " things tagged")
end

local function goToNearestFood()
    local hrp = getHRP()
    if hrp == nil then return end
    local best = nil
    local bestDist = 100000
    local bestPos = nil
    for _, d in ipairs(workspace:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart")) and isFoodName(d.Name) then
            local root = itemRoot(d)
            if root ~= nil then
                local dist = (root.Position - hrp.Position).Magnitude
                if dist < bestDist then bestDist = dist best = d bestPos = root.Position end
            end
        end
    end
    if best ~= nil then log("Food: " .. best.Name .. " " .. tostring(math.floor(bestDist)) .. "m") safeTeleport(bestPos) else log("No food found - drive to a building first") end
end

local function goToCar()
    local hrp = getHRP()
    if hrp == nil then return end
    local best = nil
    local bestDist = 100000
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("VehicleSeat") then
            local dist = (d.Position - hrp.Position).Magnitude
            if dist < bestDist then bestDist = dist best = d end
        end
    end
    if best ~= nil then log("Car " .. tostring(math.floor(bestDist)) .. "m") safeTeleport(best.Position) else log("No car found") end
end

local function tryEat()
    local hum = getHum()
    if hum == nil then return end
    for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
        if tool:IsA("Tool") and isFoodName(tool.Name) then
            hum:EquipTool(tool)
            task.wait(0.2)
            tool:Activate()
            log("Ate " .. tool.Name)
            return
        end
    end
    log("No food in backpack - go to nearest food first")
end

task.spawn(function()
    while isMine() do
        task.wait(0.1)
        local hum = getHum()
        local hrp = getHRP()
        if hum ~= nil and hrp ~= nil then
            if S.Speed then hum.WalkSpeed = 28 else hum.WalkSpeed = 16 end
            if S.Noclip and LocalPlayer.Character ~= nil then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
            if S.Fly then
                local dir = Vector3.new(0, 0, 0)
                local cam = workspace.CurrentCamera
                if cam ~= nil then
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
                if dir.Magnitude > 0 then hrp.Velocity = dir.Unit * 30 else hrp.Velocity = Vector3.new(0, 0, 0) end
            end
        end
    end
end)

task.spawn(function()
    while isMine() do
        task.wait(3)
        if S.AutoEat then pcall(tryEat) end
        if S.PlayerESP or S.ItemESP or S.FoodESP then pcall(updateESP) end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHum()
        if hum ~= nil then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- UI like Jailbreak: red header, pill tabs, red checkbox rows, red log
print("[Dusty v1.3] starting")
local pg = LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "DustyANTH"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg
print("[Dusty v1.3] gui parented")

local toast = Instance.new("TextLabel")
toast.Size = UDim2.new(0, 300, 0, 40)
toast.Position = UDim2.new(0.5, -150, 0, 20)
toast.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
toast.Text = "DUSTY v1.3 LOADED"
toast.TextColor3 = Color3.fromRGB(255, 255, 255)
toast.TextSize = 20
toast.Font = Enum.Font.GothamBold
toast.Parent = gui
task.spawn(function() task.wait(4) if toast ~= nil then toast:Destroy() end end)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 520, 0, 480)
main.Position = UDim2.new(0.5, -260, 0.5, -240)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
main.BorderSizePixel = 0
main.Parent = gui

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
header.BorderSizePixel = 0
header.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Dusty Trip | Public Version"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -36, 0, 6)
closeBtn.BackgroundColor3 = Color3.fromRGB(120, 15, 20)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 18
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = header

local logo = Instance.new("TextButton")
logo.Size = UDim2.new(0, 70, 0, 40)
logo.Position = UDim2.new(0, 10, 0.5, -20)
logo.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
logo.Text = "DUSTY"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 16
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui
closeBtn.MouseButton1Click:Connect(function() main.Visible = false logo.Visible = true end)
logo.MouseButton1Click:Connect(function() main.Visible = true logo.Visible = false end)

local tabNames = {"Main", "Teleports", "ESP", "Move"}
local tabFrames = {}
local tabBtns = {}
local function showTab(name)
    for n, f in pairs(tabFrames) do f.Visible = (n == name) end
    for n, b in pairs(tabBtns) do
        if n == name then b.BackgroundColor3 = Color3.fromRGB(185, 30, 35) else b.BackgroundColor3 = Color3.fromRGB(60, 60, 60) end
    end
end
for i, name in ipairs(tabNames) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 118, 0, 32)
    b.Position = UDim2.new(0, 10 + (i - 1) * 126, 0, 52)
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.Text = name
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 16
    b.Font = Enum.Font.GothamBold
    b.Parent = main
    tabBtns[name] = b
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -20, 0, 280)
    f.Position = UDim2.new(0, 10, 0, 92)
    f.BackgroundTransparency = 1
    f.Visible = false
    f.Parent = main
    tabFrames[name] = f
    b.MouseButton1Click:Connect(function() showTab(name) end)
end

local function makeRow(parent, text, y, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 38)
    b.Position = UDim2.new(0, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    b.Text = ""
    b.Parent = parent
    local box = Instance.new("TextLabel")
    box.Size = UDim2.new(0, 24, 0, 24)
    box.Position = UDim2.new(0, 10, 0, 7)
    box.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
    box.Text = ""
    box.Parent = b
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 44, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextSize = 16
    lbl.Font = Enum.Font.Gotham
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = b
    b.MouseButton1Click:Connect(function() pcall(cb) end)
    return b, box
end

local function makeToggle(parent, text, y, key, onChange)
    local b, box = makeRow(parent, text, y, function() end)
    local function refresh()
        if S[key] then box.Text = "✓" box.TextColor3 = Color3.fromRGB(255, 255, 255) else box.Text = "" end
    end
    refresh()
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        refresh()
        if onChange ~= nil then pcall(onChange) end
        log(text .. " " .. tostring(S[key]))
    end)
    return b
end

local function makeSection(parent, text, y)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.Position = UDim2.new(0, 0, 0, y)
    l.BackgroundTransparency = 1
    l.Text = "--- " .. text .. " ---"
    l.TextColor3 = Color3.fromRGB(170, 170, 170)
    l.TextSize = 14
    l.Font = Enum.Font.Gotham
    l.Parent = parent
end

-- Main tab
makeSection(tabFrames["Main"], "Go To", 0)
makeRow(tabFrames["Main"], "Go To Next Player", 25, goToNextPlayer)
makeRow(tabFrames["Main"], "Go To Nearest Food", 68, goToNearestFood)
makeRow(tabFrames["Main"], "Go To Car", 111, goToCar)
makeSection(tabFrames["Main"], "Eat", 160)
makeRow(tabFrames["Main"], "Eat Food Now", 185, tryEat)
makeToggle(tabFrames["Main"], "Auto Eat", 228, "AutoEat", nil)

-- Teleports tab
makeSection(tabFrames["Teleports"], "Teleport", 0)
makeRow(tabFrames["Teleports"], "Go To Next Player", 25, goToNextPlayer)
makeRow(tabFrames["Teleports"], "Go To Nearest Food", 68, goToNearestFood)
makeRow(tabFrames["Teleports"], "Go To Car", 111, goToCar)
makeSection(tabFrames["Teleports"], "Safety", 160)
makeToggle(tabFrames["Teleports"], "Safe Mode - stepwise teleports", 185, "SafeMode", nil)
makeRow(tabFrames["Teleports"], "Check Anti-Cheat", 228, function() log("No full bypass - Safe Mode ON, stepwise teleports") log("Dusty Trip checks teleport distance server-side, alt only") end)

-- ESP tab
makeSection(tabFrames["ESP"], "ESP", 0)
makeToggle(tabFrames["ESP"], "Food ESP - green", 25, "FoodESP", updateESP)
makeToggle(tabFrames["ESP"], "Item ESP - fuel / guns / engine", 68, "ItemESP", updateESP)
makeToggle(tabFrames["ESP"], "Player ESP - red", 111, "PlayerESP", updateESP)
makeRow(tabFrames["ESP"], "Clear ESP", 160, clearESP)

-- Move tab
makeSection(tabFrames["Move"], "Move", 0)
makeToggle(tabFrames["Move"], "Fly - WASD + Space / Ctrl", 25, "Fly", nil)
makeToggle(tabFrames["Move"], "Speed - 28", 68, "Speed", nil)
makeToggle(tabFrames["Move"], "Noclip", 111, "Noclip", nil)
makeToggle(tabFrames["Move"], "Inf Jump", 154, "InfJump", nil)

showTab("Main")

logBox = Instance.new("TextLabel")
logBox.Size = UDim2.new(1, -20, 0, 70)
logBox.Position = UDim2.new(0, 10, 0, 380)
logBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
logBox.Text = "Safe Mode ON. Use a small server, ALT only.\nDUSTY TRIP loaded."
logBox.TextColor3 = Color3.fromRGB(255, 80, 80)
logBox.TextSize = 14
logBox.Font = Enum.Font.Gotham
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.Parent = main

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        if main.Visible then logo.Visible = false end
    end
end)

log("DUSTY v1.3 LOADED - Safe Mode ON")
print("[Dusty v1.3] UI built")
