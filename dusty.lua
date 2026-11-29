-- ANTH HUB | Dusty Trip v1.4
-- Cleaner UI, RGB animated header + border, tween to ANY distance (no cap),
-- finds weapons + fuel + parts + food + everything.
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
        local o2 = pg:FindFirstChild("AnthHubDusty")
        if o2 ~= nil then o2:Destroy() end
    end
end)

local S = {}
S.SafeMode = true
S.RGB = true
S.Fly = false
S.Speed = false
S.Noclip = false
S.InfJump = false
S.PlayerESP = false
S.ItemESP = false
S.FoodESP = false
S.WeaponESP = false
S.AutoEat = false
local playerIndex = 0
local logLines = {}
local logBox = nil
local function log(m)
    print("[Anth Hub Dusty v1.4] " .. m)
    table.insert(logLines, 1, m)
    if #logLines > 4 then table.remove(logLines, 5) end
    if logBox ~= nil then logBox.Text = table.concat(logLines, "\n") end
end

-- TELEPORT: no distance cap at all. Stepwise 50 studs, 0.15s each.
-- 1000m = 20 steps (~3s), 5000m = 100 steps (~15s). Logs progress.
local function safeTeleport(pos)
    local hrp = getHRP()
    if hrp == nil then log("No character yet - respawn first") return end
    local cur = hrp.CFrame.Position
    local dist = (pos - cur).Magnitude
    log("Teleport " .. tostring(math.floor(dist)) .. "m")
    if S.SafeMode then
        local steps = math.ceil(dist / 50)
        if steps < 1 then steps = 1 end
        for i = 1, steps do
            if not isMine() then return end
            local h2 = getHRP()
            if h2 == nil then return end
            local tw = TweenService:Create(h2, TweenInfo.new(0.15, Enum.EasingStyle.Linear), {CFrame = CFrame.new(cur:Lerp(pos, i / steps))})
            tw:Play()
            tw.Completed:Wait()
        end
    else
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
    local hrp2 = getHRP()
    if hrp2 ~= nil then log("Arrived, " .. tostring(math.floor((hrp2.CFrame.Position - pos).Magnitude)) .. "m off") end
end

local FOOD = {"burger", "pizza", "sandwich", "apple", "banana", "bread", "donut", "cake", "chicken", "soda", "cola", "food", "snack", "meat", "soup", "water", "milk", "juice", "steak", "taco"}
local WEAPONS = {"gun", "rifle", "pistol", "shotgun", "smg", "ak", "revolver", "uzi", "sniper", "sword", "katana", "axe", "machete", "knife", "bat", "dynamite", "grenade", "molotov", "crossbow", "bow", "spear", "hammer"}
local FUEL = {"gas", "fuel", "diesel", "oil", "jerry", "petrol", "canister"}
local PARTS = {"engine", "wheel", "tire", "radiator", "battery", "door", "seat", "steering", "hood", "bumper"}
local function hasWord(n, list)
    local l = string.lower(n)
    for _, w in ipairs(list) do
        if string.find(l, w, 1, true) then return true end
    end
    return false
end
local function isFoodName(n) return hasWord(n, FOOD) end
local function isWeaponName(n) return hasWord(n, WEAPONS) end
local function isUsefulName(n)
    if isFoodName(n) then return true end
    if isWeaponName(n) then return true end
    if hasWord(n, FUEL) then return true end
    if hasWord(n, PARTS) then return true end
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

local function goToNextPlayer()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character ~= nil and p.Character:FindFirstChild("HumanoidRootPart") ~= nil then table.insert(list, p) end
    end
    if #list == 0 then log("No other players in server") return end
    playerIndex = playerIndex + 1
    if playerIndex > #list then playerIndex = 1 end
    local p = list[playerIndex]
    log("Going to " .. p.Name .. " " .. tostring(playerIndex) .. "/" .. tostring(#list))
    safeTeleport(p.Character:FindFirstChild("HumanoidRootPart").Position)
end

local function goToNearest(check, label)
    local hrp = getHRP()
    if hrp == nil then return end
    local best = nil
    local bestDist = 100000000
    local bestPos = nil
    for _, d in ipairs(workspace:GetDescendants()) do
        if (d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart")) and check(d.Name) then
            local root = itemRoot(d)
            if root ~= nil then
                local dist = (root.Position - hrp.Position).Magnitude
                if dist < bestDist then bestDist = dist best = d bestPos = root.Position end
            end
        end
    end
    if best ~= nil then log(label .. ": " .. best.Name .. " " .. tostring(math.floor(bestDist)) .. "m") safeTeleport(bestPos) else log("No " .. label .. " found - drive to a building first") end
end
local function goToNearestFood() goToNearest(isFoodName, "Food") end
local function goToNearestWeapon() goToNearest(isWeaponName, "Weapon") end
local function goToNearestFuel() goToNearest(function(n) return hasWord(n, FUEL) end, "Fuel") end
local function goToNearestItem() goToNearest(isUsefulName, "Item") end

local function goToCar()
    local hrp = getHRP()
    if hrp == nil then return end
    local best = nil
    local bestDist = 100000000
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

local function addTag(parent, text, color)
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
                    addTag(p.Character, p.Name, Color3.fromRGB(255, 80, 80))
                    count = count + 1
                end
            end
        end
    end
    if S.FoodESP or S.ItemESP or S.WeaponESP then
        for _, d in ipairs(workspace:GetDescendants()) do
            if count > 100 then break end
            if d:IsA("Model") or d:IsA("Tool") or d:IsA("BasePart") then
                local want = false
                local col = Color3.fromRGB(255, 170, 0)
                if S.WeaponESP and isWeaponName(d.Name) then want = true col = Color3.fromRGB(180, 80, 255) end
                if S.FoodESP and isFoodName(d.Name) then want = true col = Color3.fromRGB(60, 255, 90) end
                if S.ItemESP and isUsefulName(d.Name) then want = true end
                if want then
                    local root = itemRoot(d)
                    if root ~= nil and (root.Position - hrp.Position).Magnitude < 1000 then
                        if d:IsA("Model") or d:IsA("Tool") then
                            local hl = Instance.new("Highlight")
                            hl.Name = "DustyESP"
                            hl.FillColor = col
                            hl.FillTransparency = 0.6
                            hl.Parent = d
                        end
                        addTag(d, d.Name, Color3.fromRGB(255, 255, 255))
                        count = count + 1
                    end
                end
            end
        end
    end
    log("ESP: " .. tostring(count) .. " things tagged")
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
        if S.PlayerESP or S.ItemESP or S.FoodESP or S.WeaponESP then pcall(updateESP) end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHum()
        if hum ~= nil then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- UI - ANTH HUB, cleaner, RGB header + border
print("[Anth Hub Dusty v1.4] starting")
local pg = LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "AnthHubDusty"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local toast = Instance.new("TextLabel")
toast.Size = UDim2.new(0, 300, 0, 40)
toast.Position = UDim2.new(0.5, -150, 0, 20)
toast.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
toast.Text = "ANTH HUB LOADED"
toast.TextColor3 = Color3.fromRGB(255, 255, 255)
toast.TextSize = 20
toast.Font = Enum.Font.GothamBold
toast.Parent = gui
task.spawn(function() task.wait(4) if toast ~= nil then toast:Destroy() end end)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 480, 0, 440)
main.Position = UDim2.new(0.5, -240, 0.5, -220)
main.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
main.BorderSizePixel = 0
main.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main
local stroke = Instance.new("UIStroke")
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(185, 30, 35)
stroke.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
header.BorderSizePixel = 0
header.Parent = main
local hCorner = Instance.new("UICorner")
hCorner.CornerRadius = UDim.new(0, 12)
hCorner.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "ANTH HUB  |  Dusty Trip"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -37, 0, 7)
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
logo.Text = "ANTH"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 16
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui
closeBtn.MouseButton1Click:Connect(function() main.Visible = false logo.Visible = true end)
logo.MouseButton1Click:Connect(function() main.Visible = true logo.Visible = false end)

-- RGB VFX: header + border cycle rainbow
task.spawn(function()
    local hue = 0
    while isMine() do
        task.wait(0.08)
        if S.RGB then
            hue = hue + 0.01
            if hue > 1 then hue = 0 end
            local c = Color3.fromHSV(hue, 0.85, 1)
            header.BackgroundColor3 = c
            stroke.Color = c
            logo.BackgroundColor3 = c
        else
            header.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
            stroke.Color = Color3.fromRGB(185, 30, 35)
        end
    end
end)

local tabNames = {"Main", "Teleports", "ESP", "Move"}
local tabFrames = {}
local tabBtns = {}
local function showTab(name)
    for n, f in pairs(tabFrames) do f.Visible = (n == name) end
    for n, b in pairs(tabBtns) do
        if n == name then b.BackgroundColor3 = Color3.fromRGB(185, 30, 35) else b.BackgroundColor3 = Color3.fromRGB(45, 45, 55) end
    end
end
for i, name in ipairs(tabNames) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 108, 0, 30)
    b.Position = UDim2.new(0, 12 + (i - 1) * 116, 0, 54)
    b.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    b.Text = name
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 15
    b.Font = Enum.Font.GothamBold
    b.Parent = main
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = b
    tabBtns[name] = b
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -24, 0, 260)
    f.Position = UDim2.new(0, 12, 0, 92)
    f.BackgroundTransparency = 1
    f.Visible = false
    f.Parent = main
    tabFrames[name] = f
    b.MouseButton1Click:Connect(function() showTab(name) end)
end

local function makeRow(parent, text, y, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 36)
    b.Position = UDim2.new(0, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
    b.Text = ""
    b.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    local box = Instance.new("TextLabel")
    box.Size = UDim2.new(0, 22, 0, 22)
    box.Position = UDim2.new(0, 10, 0, 7)
    box.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
    box.Text = ""
    box.Parent = b
    local bc2 = Instance.new("UICorner")
    bc2.CornerRadius = UDim.new(0, 6)
    bc2.Parent = box
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 42, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    lbl.TextSize = 15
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
    l.Size = UDim2.new(1, 0, 0, 18)
    l.Position = UDim2.new(0, 0, 0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(150, 150, 165)
    l.TextSize = 12
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
end

makeSection(tabFrames["Main"], "GO TO", 0)
makeRow(tabFrames["Main"], "Go To Next Player", 20, goToNextPlayer)
makeRow(tabFrames["Main"], "Go To Nearest Food", 62, goToNearestFood)
makeRow(tabFrames["Main"], "Go To Car", 104, goToCar)
makeSection(tabFrames["Main"], "EAT", 150)
makeRow(tabFrames["Main"], "Eat Food Now", 170, tryEat)
makeToggle(tabFrames["Main"], "Auto Eat", 212, "AutoEat", nil)

makeSection(tabFrames["Teleports"], "TELEPORT - ANY DISTANCE", 0)
makeRow(tabFrames["Teleports"], "Go To Next Player", 20, goToNextPlayer)
makeRow(tabFrames["Teleports"], "Go To Nearest Food", 62, goToNearestFood)
makeRow(tabFrames["Teleports"], "Go To Nearest Weapon", 104, goToNearestWeapon)
makeRow(tabFrames["Teleports"], "Go To Nearest Fuel", 146, goToNearestFuel)
makeRow(tabFrames["Teleports"], "Go To Nearest Item", 188, goToNearestItem)
makeRow(tabFrames["Teleports"], "Go To Car", 230, goToCar)

makeSection(tabFrames["ESP"], "ESP", 0)
makeToggle(tabFrames["ESP"], "Food ESP - green", 20, "FoodESP", updateESP)
makeToggle(tabFrames["ESP"], "Weapon ESP - purple", 62, "WeaponESP", updateESP)
makeToggle(tabFrames["ESP"], "Item ESP - fuel / parts / all", 104, "ItemESP", updateESP)
makeToggle(tabFrames["ESP"], "Player ESP - red", 146, "PlayerESP", updateESP)
makeRow(tabFrames["ESP"], "Clear ESP", 188, clearESP)

makeSection(tabFrames["Move"], "MOVE", 0)
makeToggle(tabFrames["Move"], "Fly - WASD + Space / Ctrl", 20, "Fly", nil)
makeToggle(tabFrames["Move"], "Speed - 28", 62, "Speed", nil)
makeToggle(tabFrames["Move"], "Noclip", 104, "Noclip", nil)
makeToggle(tabFrames["Move"], "Inf Jump", 146, "InfJump", nil)
makeToggle(tabFrames["Move"], "RGB UI - rainbow header + border", 188, "RGB", nil)
makeToggle(tabFrames["Move"], "Safe Mode - stepwise teleports", 230, "SafeMode", nil)

showTab("Main")

logBox = Instance.new("TextLabel")
logBox.Size = UDim2.new(1, -24, 0, 60)
logBox.Position = UDim2.new(0, 12, 0, 362)
logBox.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
logBox.Text = "Safe Mode ON. Use a small server, ALT only.\nANTH HUB loaded."
logBox.TextColor3 = Color3.fromRGB(255, 80, 80)
logBox.TextSize = 13
logBox.Font = Enum.Font.Gotham
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.Parent = main
local lc = Instance.new("UICorner")
lc.CornerRadius = UDim.new(0, 8)
lc.Parent = logBox

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        if main.Visible then logo.Visible = false end
    end
end)

log("ANTH HUB v1.4 LOADED - Safe Mode ON")
print("[Anth Hub Dusty v1.4] UI built")
