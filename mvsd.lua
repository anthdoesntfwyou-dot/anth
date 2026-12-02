-- MVSD | ANTH Hub v1.0
-- Murderers VS Sheriffs Duels by RED21 Games - Solara PC
-- Aimlock + Silent Aim (click-snap, NO hook - Solara does not support hookmetamethod)
-- + ShiftLock, Hitbox Extender, ESP, Triggerbot, Fly / Speed / Noclip
-- Aimlock / ShiftLock / Silent Aim ONLY lock onto ENEMIES, never teammates.
-- When a target dies, it auto-switches to the next alive enemy.
-- Safe Mode ON by default. Alt only - MVSD already banned Anth's main for farming.
-- No full anti-cheat bypass exists.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

if _G.ANTH_MVSD_RUNID == nil then _G.ANTH_MVSD_RUNID = 0 end
_G.ANTH_MVSD_RUNID = _G.ANTH_MVSD_RUNID + 1
local RunId = _G.ANTH_MVSD_RUNID
local function isMine() return _G.ANTH_MVSD_RUNID == RunId end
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
        local o = pg:FindFirstChild("AnthMVSD")
        if o ~= nil then o:Destroy() end
    end
end)

local S = {}
S.SafeMode = true
S.RGB = true
S.Aimlock = false
S.SilentAim = false
S.ShiftLock = false
S.Triggerbot = false
S.Hitbox = false
S.PlayerESP = false
S.WallCheck = true
S.IgnoreTeammates = true
S.Fly = false
S.Speed = false
S.Noclip = false
S.InfJump = false
S.AimPart = "Head"
S.SilentFOV = 120
local AimKey = Enum.KeyCode.Q
local waitingForKey = false
local currentTarget = nil
local logLines = {}
local logBox = nil
local targetLabel = nil
local function log(m)
    print("[MVSD v1.0] " .. m)
    table.insert(logLines, 1, m)
    if #logLines > 4 then table.remove(logLines, 5) end
    if logBox ~= nil then logBox.Text = table.concat(logLines, "\n") end
end

local function isEnemy(p)
    if p == LocalPlayer then return false end
    if p.Character == nil then return false end
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if hum == nil then return false end
    if hum.Health <= 0 then return false end
    if S.IgnoreTeammates then
        if p.Team ~= nil and LocalPlayer.Team ~= nil and p.Team == LocalPlayer.Team then return false end
    end
    return true
end

local function getTarget()
    local best = nil
    local bestDist = 100000
    local myHrp = getHRP()
    if myHrp == nil then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local part = p.Character:FindFirstChild(S.AimPart)
            if part == nil then part = p.Character:FindFirstChild("HumanoidRootPart") end
            if part ~= nil then
                local dist = (part.Position - myHrp.Position).Magnitude
                if dist < bestDist then
                    if S.WallCheck then
                        local params = RaycastParams.new()
                        params.FilterDescendantsInstances = {LocalPlayer.Character}
                        params.FilterType = Enum.RaycastFilterType.Exclude
                        local ray = workspace:Raycast(myHrp.Position, part.Position - myHrp.Position, params)
                        if ray ~= nil and ray.Instance ~= nil and ray.Instance:IsDescendantOf(p.Character) == false then
                            -- wall in the way, skip
                        else
                            bestDist = dist
                            best = p
                        end
                    else
                        bestDist = dist
                        best = p
                    end
                end
            end
        end
    end
    return best
end

local function getClosestToMouse()
    local best = nil
    local bestDist = S.SilentFOV
    local myHrp = getHRP()
    if myHrp == nil then return nil end
    local mousePos = UserInputService:GetMouseLocation()
    local cam = workspace.CurrentCamera
    if cam == nil then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local part = p.Character:FindFirstChild(S.AimPart)
            if part == nil then part = p.Character:FindFirstChild("HumanoidRootPart") end
            if part ~= nil then
                local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                if onScreen then
                    local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
                    if d < bestDist then bestDist = d best = p end
                end
            end
        end
    end
    return best
end

-- Hitbox Extender: expand enemy Head + HRP, store originals, restore on off
local hitboxOriginals = {}
local function applyHitbox()
    if not S.Hitbox then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            for _, name in ipairs({"Head", "HumanoidRootPart"}) do
                local part = p.Character:FindFirstChild(name)
                if part ~= nil and part:IsA("BasePart") then
                    local key = p.Name .. "_" .. name
                    if hitboxOriginals[key] == nil then hitboxOriginals[key] = part.Size end
                    part.Size = Vector3.new(5, 5, 5)
                    part.Transparency = 0.6
                    part.CanCollide = false
                end
            end
        end
    end
end
local function restoreHitbox()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character ~= nil then
            for _, name in ipairs({"Head", "HumanoidRootPart"}) do
                local part = p.Character:FindFirstChild(name)
                if part ~= nil and part:IsA("BasePart") then
                    local key = p.Name .. "_" .. name
                    local orig = hitboxOriginals[key]
                    if orig ~= nil then
                        part.Size = orig
                        part.Transparency = 0
                    end
                end
            end
        end
    end
    hitboxOriginals = {}
end

-- ESP
local function clearESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character ~= nil then
            local hl = p.Character:FindFirstChild("MVSD_ESP")
            if hl ~= nil then hl:Destroy() end
            local bb = p.Character:FindFirstChild("MVSD_Tag")
            if bb ~= nil then bb:Destroy() end
        end
    end
end
local function updateESP()
    if not isMine() then return end
    pcall(clearESP)
    if not S.PlayerESP then return end
    local myHrp = getHRP()
    for _, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            local hrp = p.Character:FindFirstChild("HumanoidRootPart")
            if hum ~= nil and hrp ~= nil then
                local hl = Instance.new("Highlight")
                hl.Name = "MVSD_ESP"
                hl.FillColor = Color3.fromRGB(255, 60, 60)
                hl.FillTransparency = 0.6
                hl.Parent = p.Character
                local bb = Instance.new("BillboardGui")
                bb.Name = "MVSD_Tag"
                bb.Size = UDim2.new(0, 140, 0, 20)
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.AlwaysOnTop = true
                bb.Parent = p.Character
                local d = 0
                if myHrp ~= nil then d = math.floor((hrp.Position - myHrp.Position).Magnitude) end
                local tl = Instance.new("TextLabel")
                tl.Size = UDim2.new(1, 0, 1, 0)
                tl.BackgroundTransparency = 1
                tl.Text = p.Name .. " " .. tostring(math.floor(hum.Health)) .. "hp " .. tostring(d) .. "m"
                tl.TextColor3 = Color3.fromRGB(255, 80, 80)
                tl.TextScaled = true
                tl.Font = Enum.Font.GothamBold
                tl.Parent = bb
            end
        end
    end
end

-- Main aim loop: aimlock + shiftlock, auto-switch on death
RunService.RenderStepped:Connect(function()
    if not isMine() then return end
    -- if current target died / left, drop it so getTarget picks the next one
    if currentTarget ~= nil then
        if not isEnemy(currentTarget) then currentTarget = nil end
    end
    local locking = S.Aimlock
    if not locking and S.ShiftLock then
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then locking = true end
    end
    if not locking then
        if targetLabel ~= nil then targetLabel.Text = "Target: none" end
        return
    end
    local target = getTarget()
    currentTarget = target
    if target == nil then
        if targetLabel ~= nil then targetLabel.Text = "Target: none - no enemy in sight" end
        return
    end
    local part = target.Character:FindFirstChild(S.AimPart)
    if part == nil then part = target.Character:FindFirstChild("HumanoidRootPart") end
    if part == nil then return end
    local hum = target.Character:FindFirstChildOfClass("Humanoid")
    local hp = 0
    if hum ~= nil then hp = math.floor(hum.Health) end
    if targetLabel ~= nil then targetLabel.Text = "Target: " .. target.Name .. " " .. tostring(hp) .. "hp" end
    local cam = workspace.CurrentCamera
    if cam == nil then return end
    local look = CFrame.lookAt(cam.CFrame.Position, part.Position)
    if S.SafeMode then
        cam.CFrame = cam.CFrame:Lerp(look, 0.35)
    else
        cam.CFrame = look
    end
    if S.Triggerbot then
        local tool = nil
        local c = LocalPlayer.Character
        if c ~= nil then tool = c:FindFirstChildOfClass("Tool") end
        if tool ~= nil then pcall(function() tool:Activate() end) end
    end
end)

-- Silent Aim click-snap: NO hook, Solara-safe. On click, snap to enemy near cursor, shoot, snap back.
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if waitingForKey then
        AimKey = input.KeyCode
        waitingForKey = false
        log("Aimlock key: " .. tostring(AimKey))
        return
    end
    if input.KeyCode == AimKey then
        S.Aimlock = not S.Aimlock
        log("Aimlock " .. tostring(S.Aimlock))
        return
    end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not S.SilentAim then return end
    if S.Aimlock then return end
    local target = getClosestToMouse()
    if target == nil then return end
    local part = target.Character:FindFirstChild(S.AimPart)
    if part == nil then part = target.Character:FindFirstChild("HumanoidRootPart") end
    if part == nil then return end
    local cam = workspace.CurrentCamera
    if cam == nil then return end
    local old = cam.CFrame
    cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position)
    task.spawn(function()
        task.wait(0.15)
        local cam2 = workspace.CurrentCamera
        if cam2 ~= nil then cam2.CFrame = old end
    end)
end)

-- Loops: ESP / Hitbox / Fly / Speed / Noclip / Anti-AFK
task.spawn(function()
    while isMine() do
        task.wait(2)
        if S.PlayerESP then pcall(updateESP) else pcall(clearESP) end
        if S.Hitbox then pcall(applyHitbox) end
    end
end)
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
UserInputService.JumpRequest:Connect(function()
    if S.InfJump then
        local hum = getHum()
        if hum ~= nil then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- UI - MVSD Hub, RGB, tabs, PlayerGui only
print("[MVSD v1.0] starting")
local pg = LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "AnthMVSD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local toast = Instance.new("TextLabel")
toast.Size = UDim2.new(0, 300, 0, 40)
toast.Position = UDim2.new(0.5, -150, 0, 20)
toast.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
toast.Text = "MVSD HUB LOADED"
toast.TextColor3 = Color3.fromRGB(255, 255, 255)
toast.TextSize = 20
toast.Font = Enum.Font.GothamBold
toast.Parent = gui
task.spawn(function() task.wait(4) if toast ~= nil then toast:Destroy() end end)

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 480, 0, 460)
main.Position = UDim2.new(0.5, -240, 0.5, -230)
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
title.Text = "MVSD HUB  |  Murders vs Sheriffs"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 18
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
logo.Text = "MVSD"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 16
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui
closeBtn.MouseButton1Click:Connect(function() main.Visible = false logo.Visible = true end)
logo.MouseButton1Click:Connect(function() main.Visible = true logo.Visible = false end)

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

targetLabel = Instance.new("TextLabel")
targetLabel.Size = UDim2.new(1, -24, 0, 20)
targetLabel.Position = UDim2.new(0, 12, 0, 50)
targetLabel.BackgroundTransparency = 1
targetLabel.Text = "Target: none"
targetLabel.TextColor3 = Color3.fromRGB(255, 200, 60)
targetLabel.TextSize = 15
targetLabel.Font = Enum.Font.GothamBold
targetLabel.TextXAlignment = Enum.TextXAlignment.Left
targetLabel.Parent = main

local tabNames = {"Combat", "Aim", "ESP", "Move"}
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
    b.Position = UDim2.new(0, 12 + (i - 1) * 116, 0, 74)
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
    f.Size = UDim2.new(1, -24, 0, 250)
    f.Position = UDim2.new(0, 12, 0, 112)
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
    return b, box, lbl
end
local function makeToggle(parent, text, y, key, onChange)
    local b, box, lbl = makeRow(parent, text, y, function() end)
    local function refresh()
        if S[key] then box.Text = "✓" else box.Text = "" end
    end
    refresh()
    b.MouseButton1Click:Connect(function()
        S[key] = not S[key]
        refresh()
        if onChange ~= nil then pcall(onChange) end
        log(text .. " " .. tostring(S[key]))
    end)
    return b, box, lbl, refresh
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

-- Combat tab
makeSection(tabFrames["Combat"], "COMBAT - ENEMIES ONLY", 0)
makeToggle(tabFrames["Combat"], "Hitbox Extender - 5x head / body", 20, "Hitbox", function() if not S.Hitbox then restoreHitbox() end end)
makeToggle(tabFrames["Combat"], "Triggerbot - auto fire on target", 62, "Triggerbot", nil)
makeToggle(tabFrames["Combat"], "Safe Mode - smooth aim, capped speed", 104, "SafeMode", nil)
makeRow(tabFrames["Combat"], "Check Anti-Cheat", 146, function() log("No full bypass - Safe Mode ON, alt only") log("MVSD banned a main before for farming, use alt") end)

-- Aim tab
makeSection(tabFrames["Aim"], "AIM - ENEMIES ONLY, AUTO-SWITCH", 0)
local aimBtn, aimBox, aimLbl, aimRefresh = makeToggle(tabFrames["Aim"], "Aimlock: OFF", 20, "Aimlock", nil)
local keyBtn, keyBox, keyLbl = makeRow(tabFrames["Aim"], "Change Aimlock Key: Q", 62, function() end)
keyBtn.MouseButton1Click:Connect(function() waitingForKey = true keyLbl.Text = "Press any key..." end)
task.spawn(function()
    while isMine() do
        task.wait(0.2)
        if not waitingForKey then keyLbl.Text = "Change Aimlock Key: " .. tostring(AimKey) end
        if S.Aimlock then aimLbl.Text = "Aimlock: ON" else aimLbl.Text = "Aimlock: OFF" end
    end
end)
makeToggle(tabFrames["Aim"], "Silent Aim - click-snap, no shift-lock", 104, "SilentAim", nil)
makeToggle(tabFrames["Aim"], "ShiftLock - hold LeftShift to lock", 146, "ShiftLock", nil)
local partBtn, partBox, partLbl = makeRow(tabFrames["Aim"], "Aim Part: Head", 188, function() end)
partBtn.MouseButton1Click:Connect(function()
    if S.AimPart == "Head" then S.AimPart = "HumanoidRootPart" else S.AimPart = "Head" end
    partLbl.Text = "Aim Part: " .. S.AimPart
end)
makeToggle(tabFrames["Aim"], "Ignore Teammates: ON", 230, "IgnoreTeammates", nil)

-- ESP tab
makeSection(tabFrames["ESP"], "ESP", 0)
makeToggle(tabFrames["ESP"], "Player ESP - red, name / HP / dist", 20, "PlayerESP", updateESP)
makeToggle(tabFrames["ESP"], "Wall Check - don't aim through walls", 62, "WallCheck", nil)
makeRow(tabFrames["ESP"], "Clear ESP", 104, clearESP)

-- Move tab
makeSection(tabFrames["Move"], "MOVE", 0)
makeToggle(tabFrames["Move"], "Fly - WASD + Space / Ctrl", 20, "Fly", nil)
makeToggle(tabFrames["Move"], "Speed - 28", 62, "Speed", nil)
makeToggle(tabFrames["Move"], "Noclip", 104, "Noclip", nil)
makeToggle(tabFrames["Move"], "Inf Jump", 146, "InfJump", nil)
makeToggle(tabFrames["Move"], "RGB UI - rainbow header + border", 188, "RGB", nil)

showTab("Combat")

logBox = Instance.new("TextLabel")
logBox.Size = UDim2.new(1, -24, 0, 60)
logBox.Position = UDim2.new(0, 12, 0, 372)
logBox.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
logBox.Text = "Safe Mode ON. Use a small server, ALT only.\nMVSD HUB loaded."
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

log("MVSD HUB v1.0 LOADED - Safe Mode ON")
print("[MVSD v1.0] UI built")
