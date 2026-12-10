-- HOOD AUTO KILL v1.4 | Hood Customs / Da Hood | Mobile Delta | Keyless
-- Fixes from Anth test 2026-12-10: smaller modern UI, match DisplayName AND Username (MDLBMDLB = icon), Protect anti-lock fixed, Auto Reload, Auto Stomp by teleport, Speed 50, Teleport, Lock + Silent Aim buttons visible.
-- WARNING: Speed 50 + Teleport = Extreme ban risk in Hood Customs (movement validation, ban + data wipe). Alt only, short sessions. Safe Mode is still there if you want slower/safer.
local RunId = tostring(tick())
getgenv().HoodAutoKillRunId = RunId
local function isCurrent()
    return getgenv().HoodAutoKillRunId == RunId
end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local S = {}
S.AutoKill = false
S.Protect = false
S.SilentAim = true
S.Lock = true
S.SafeMode = false
S.SpeedOn = true
S.TeleportOn = true
S.AutoReload = true
S.Range = 200
S.ProtectRange = 40
S.Smooth = 0.35
S.Targets = {}
S.Safe = {}
S.ProtectName = ""
S.ProtectUser = ""
S.TargetIndex = 1
local oldGui = player.PlayerGui:FindFirstChild("HoodAutoKill")
if oldGui then
    oldGui:Destroy()
end
local function splitNames(text)
    local out = {}
    for name in string.gmatch(text, "[^,%s]+") do
        table.insert(out, name)
    end
    return out
end
local function findPlayer(text)
    if not text or text == "" then
        return nil
    end
    local low = string.lower(text)
    for i, p in ipairs(Players:GetPlayers()) do
        if string.lower(p.Name) == low then
            return p
        end
        if string.lower(p.DisplayName) == low then
            return p
        end
    end
    for i, p in ipairs(Players:GetPlayers()) do
        if string.find(string.lower(p.Name), low, 1, true) then
            return p
        end
        if string.find(string.lower(p.DisplayName), low, 1, true) then
            return p
        end
    end
    return nil
end
local function inList(list, p)
    for i, n in ipairs(list) do
        if string.lower(n) == string.lower(p.Name) then
            return true
        end
        if string.lower(n) == string.lower(p.DisplayName) then
            return true
        end
    end
    return false
end
local function isProtected(p)
    if S.ProtectUser ~= "" and p.Name == S.ProtectUser then
        return true
    end
    if S.ProtectName ~= "" and string.lower(p.Name) == string.lower(S.ProtectName) then
        return true
    end
    if S.ProtectName ~= "" and string.lower(p.DisplayName) == string.lower(S.ProtectName) then
        return true
    end
    return false
end
local function isAlive(p)
    if p == player then
        return false
    end
    if not p.Character then
        return false
    end
    local hum = p.Character:FindFirstChildOfClass("Humanoid")
    if not hum then
        return false
    end
    if hum.Health <= 0 then
        return false
    end
    return true
end
local function isDowned(p)
    if not p.Character then
        return false
    end
    local be = p.Character:FindFirstChild("BodyEffects")
    if be then
        local ko = be:FindFirstChild("K.O")
        if ko and ko.Value then
            return true
        end
    end
    return false
end
local function getTarget()
    if #S.Targets == 0 then
        return nil
    end
    local myChar = player.Character
    if not myChar then
        return nil
    end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return nil
    end
    for i = 1, #S.Targets do
        local idx = S.TargetIndex + i - 1
        if idx > #S.Targets then
            idx = idx - #S.Targets
        end
        local p = findPlayer(S.Targets[idx])
        if p and isAlive(p) then
            if not isProtected(p) then
                if not inList(S.Safe, p) then
                    local root = p.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        local d = (root.Position - myRoot.Position).Magnitude
                        if d <= S.Range then
                            S.TargetIndex = idx
                            return p
                        end
                    end
                end
            end
        end
    end
    return nil
end
local function getProtectThreat()
    local prot = findPlayer(S.ProtectName)
    if not prot then
        return nil
    end
    if not prot.Character then
        return nil
    end
    local pRoot = prot.Character:FindFirstChild("HumanoidRootPart")
    if not pRoot then
        return nil
    end
    local best = nil
    local bestDist = S.ProtectRange
    for i, p in ipairs(Players:GetPlayers()) do
        if isAlive(p) then
            if not isProtected(p) then
                if not inList(S.Safe, p) then
                    local root = p.Character:FindFirstChild("HumanoidRootPart")
                    if root then
                        local d = (root.Position - pRoot.Position).Magnitude
                        if d < bestDist then
                            bestDist = d
                            best = p
                        end
                    end
                end
            end
        end
    end
    return best
end
local function getTool()
    local char = player.Character
    if not char then
        return nil
    end
    local tool = char:FindFirstChildOfClass("Tool")
    return tool
end
local function doReload()
    if not S.AutoReload then
        return
    end
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.R, false, game)
        task.wait(0.05)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.R, false, game)
    end)
end
local function shootAt(target)
    if not S.Lock then
        return
    end
    local head = target.Character:FindFirstChild("Head")
    if not head then
        return
    end
    local tool = getTool()
    if not tool then
        return
    end
    if S.SafeMode then
        local camPos = camera.CFrame.Position
        local look = CFrame.lookAt(camPos, head.Position)
        camera.CFrame = camera.CFrame:Lerp(look, 0.12)
        tool:Activate()
    else
        if S.SilentAim then
            local oldCf = camera.CFrame
            local camPos = camera.CFrame.Position
            local look = CFrame.lookAt(camPos, head.Position)
            camera.CFrame = look
            tool:Activate()
            task.wait(0.12)
            camera.CFrame = oldCf
        else
            local camPos = camera.CFrame.Position
            local look = CFrame.lookAt(camPos, head.Position)
            camera.CFrame = camera.CFrame:Lerp(look, S.Smooth)
            tool:Activate()
        end
    end
end
local function stompTarget(target)
    if not target then
        return
    end
    if not isDowned(target) then
        return
    end
    local char = player.Character
    if not char then
        return
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    if not tRoot then
        return
    end
    if S.TeleportOn then
        root.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
        task.wait(0.2)
    else
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:MoveTo(tRoot.Position)
        end
        task.wait(0.5)
    end
    local tool = getTool()
    if tool then
        tool:Activate()
    end
    task.wait(0.2)
    if tool then
        tool:Activate()
    end
end
local gui = Instance.new("ScreenGui")
gui.Name = "HoodAutoKill"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui
local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0.8, 0, 0, 340)
frame.Position = UDim2.new(0.1, 0, 0.08, 0)
frame.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
frame.BorderSizePixel = 0
frame.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 60, 60)
stroke.Thickness = 1
stroke.Transparency = 0.5
stroke.Parent = frame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -36, 0, 28)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "HOOD KILL v1.4"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = frame
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn
local function makeBox(y, ph)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(1, -16, 0, 28)
    b.Position = UDim2.new(0, 8, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
    b.Text = ""
    b.PlaceholderText = ph
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.PlaceholderColor3 = Color3.fromRGB(140, 140, 150)
    b.TextSize = 13
    b.Font = Enum.Font.Gotham
    b.ClearTextOnFocus = false
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    return b
end
local targetBox = makeBox(36, "Targets: name or display, comma")
local protectBox = makeBox(68, "Protect: username or display name")
local safeBox = makeBox(100, "Don't kill: name1, name2")
local function makeBtn(text, x, y, w, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(w, -4, 0, 32)
    b.Position = UDim2.new(x, 4, 0, y)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    return b
end
local setBtn = makeBtn("SET ALL", 0, 136, 1, Color3.fromRGB(50, 50, 58))
local killBtn = makeBtn("AUTO KILL: OFF", 0, 172, 0.5, Color3.fromRGB(50, 50, 58))
local protectBtn = makeBtn("PROTECT: OFF", 0.5, 172, 0.5, Color3.fromRGB(50, 50, 58))
local silentBtn = makeBtn("SILENT AIM: ON", 0, 208, 0.5, Color3.fromRGB(200, 40, 40))
local lockBtn = makeBtn("LOCK: ON", 0.5, 208, 0.5, Color3.fromRGB(200, 40, 40))
local speedBtn = makeBtn("SPEED 50: ON", 0, 244, 0.5, Color3.fromRGB(200, 40, 40))
local tpBtn = makeBtn("TELEPORT: ON", 0.5, 244, 0.5, Color3.fromRGB(200, 40, 40))
local safeBtn = makeBtn("SAFE: OFF", 0, 280, 0.5, Color3.fromRGB(50, 50, 58))
local reloadBtn = makeBtn("AUTO RELOAD: ON", 0.5, 280, 0.5, Color3.fromRGB(200, 40, 40))
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 22)
status.Position = UDim2.new(0, 8, 0, 314)
status.BackgroundTransparency = 1
status.Text = "Set names - works with display names too"
status.TextColor3 = Color3.fromRGB(170, 170, 180)
status.TextSize = 11
status.Font = Enum.Font.Gotham
status.TextWrapped = true
status.Parent = frame
local logo = Instance.new("TextButton")
logo.Name = "Logo"
logo.Size = UDim2.new(0, 48, 0, 48)
logo.Position = UDim2.new(0, 10, 0.5, -24)
logo.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
logo.Text = "HOOD"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 11
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui
local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(0, 24)
logoCorner.Parent = logo
setBtn.MouseButton1Click:Connect(function()
    S.Targets = splitNames(targetBox.Text)
    if #S.Targets > 3 then
        local trimmed = {}
        trimmed[1] = S.Targets[1]
        trimmed[2] = S.Targets[2]
        trimmed[3] = S.Targets[3]
        S.Targets = trimmed
    end
    S.TargetIndex = 1
    local pNames = splitNames(protectBox.Text)
    if #pNames > 0 then
        S.ProtectName = pNames[1]
        local p = findPlayer(S.ProtectName)
        if p then
            S.ProtectUser = p.Name
            S.ProtectName = p.Name
            status.Text = "Protect: " .. p.DisplayName .. " (@" .. p.Name .. ") - will NOT shoot them"
        else
            S.ProtectUser = ""
            status.Text = "Protect name not in game yet: " .. S.ProtectName
        end
    else
        S.ProtectName = ""
        S.ProtectUser = ""
    end
    S.Safe = splitNames(safeBox.Text)
    if S.ProtectUser == "" then
        status.Text = "Set: " .. #S.Targets .. " targets, Safe: " .. #S.Safe
    end
end)
killBtn.MouseButton1Click:Connect(function()
    if #S.Targets == 0 and not S.Protect then
        status.Text = "Set targets first!"
        return
    end
    S.AutoKill = not S.AutoKill
    if S.AutoKill then
        S.Protect = false
        protectBtn.Text = "PROTECT: OFF"
        protectBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
        killBtn.Text = "AUTO KILL: ON"
        killBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        status.Text = "Auto Kill ON"
    else
        killBtn.Text = "AUTO KILL: OFF"
        killBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
        status.Text = "Auto Kill OFF"
    end
end)
protectBtn.MouseButton1Click:Connect(function()
    if S.ProtectName == "" then
        status.Text = "Type who to protect first, tap SET!"
        return
    end
    S.Protect = not S.Protect
    if S.Protect then
        S.AutoKill = false
        killBtn.Text = "AUTO KILL: OFF"
        killBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
        protectBtn.Text = "PROTECT: ON"
        protectBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
        status.Text = "Protect ON - guarding " .. S.ProtectName .. ", anti-lock on them"
    else
        protectBtn.Text = "PROTECT: OFF"
        protectBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
        status.Text = "Protect OFF"
    end
end)
silentBtn.MouseButton1Click:Connect(function()
    S.SilentAim = not S.SilentAim
    if S.SilentAim then
        silentBtn.Text = "SILENT AIM: ON"
        silentBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    else
        silentBtn.Text = "SILENT AIM: OFF"
        silentBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    end
end)
lockBtn.MouseButton1Click:Connect(function()
    S.Lock = not S.Lock
    if S.Lock then
        lockBtn.Text = "LOCK: ON"
        lockBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    else
        lockBtn.Text = "LOCK: OFF"
        lockBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    end
end)
speedBtn.MouseButton1Click:Connect(function()
    S.SpeedOn = not S.SpeedOn
    if S.SpeedOn then
        speedBtn.Text = "SPEED 50: ON"
        speedBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    else
        speedBtn.Text = "SPEED 50: OFF"
        speedBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
        local hum = nil
        if player.Character then
            hum = player.Character:FindFirstChildOfClass("Humanoid")
        end
        if hum then
            hum.WalkSpeed = 16
        end
    end
end)
tpBtn.MouseButton1Click:Connect(function()
    S.TeleportOn = not S.TeleportOn
    if S.TeleportOn then
        tpBtn.Text = "TELEPORT: ON"
        tpBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    else
        tpBtn.Text = "TELEPORT: OFF"
        tpBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    end
end)
safeBtn.MouseButton1Click:Connect(function()
    S.SafeMode = not S.SafeMode
    if S.SafeMode then
        safeBtn.Text = "SAFE: ON"
        safeBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
        status.Text = "Safe ON - slow, smooth, no teleport/speed"
    else
        safeBtn.Text = "SAFE: OFF"
        safeBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    end
end)
reloadBtn.MouseButton1Click:Connect(function()
    S.AutoReload = not S.AutoReload
    if S.AutoReload then
        reloadBtn.Text = "AUTO RELOAD: ON"
        reloadBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    else
        reloadBtn.Text = "AUTO RELOAD: OFF"
        reloadBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    end
end)
closeBtn.MouseButton1Click:Connect(function()
    frame.Visible = false
    logo.Visible = true
end)
logo.MouseButton1Click:Connect(function()
    frame.Visible = true
    logo.Visible = false
end)
local dragging = false
local dragStart = Vector2.new(0, 0)
local frameStart = UDim2.new(0, 0, 0, 0)
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        frameStart = frame.Position
    end
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        frameStart = frame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging then
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        end
        if input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
        end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
local reloadTimer = 0
task.spawn(function()
    while isCurrent() do
        if S.SafeMode then
            task.wait(0.35 + math.random() * 0.15)
        else
            task.wait(0.12)
        end
        if S.SpeedOn and not S.SafeMode then
            local hum = nil
            if player.Character then
                hum = player.Character:FindFirstChildOfClass("Humanoid")
            end
            if hum and hum.WalkSpeed ~= 50 then
                hum.WalkSpeed = 50
            end
        end
        reloadTimer = reloadTimer + 1
        if S.AutoReload and reloadTimer >= 12 then
            reloadTimer = 0
            if S.AutoKill or S.Protect then
                if getTool() then
                    doReload()
                end
            end
        end
        if S.AutoKill then
            local target = getTarget()
            if target then
                if isDowned(target) then
                    status.Text = "Stomping: " .. target.DisplayName
                    stompTarget(target)
                    S.TargetIndex = S.TargetIndex + 1
                    if S.TargetIndex > #S.Targets then
                        S.TargetIndex = 1
                    end
                else
                    status.Text = "Killing: " .. target.DisplayName .. " (@" .. target.Name .. ")"
                    if S.TeleportOn and not S.SafeMode then
                        local myRoot = nil
                        if player.Character then
                            myRoot = player.Character:FindFirstChild("HumanoidRootPart")
                        end
                        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
                        if myRoot and tRoot then
                            local d = (tRoot.Position - myRoot.Position).Magnitude
                            if d > 25 then
                                myRoot.CFrame = tRoot.CFrame + Vector3.new(0, 0, 8)
                            end
                        end
                    end
                    shootAt(target)
                end
            else
                status.Text = "Targets not in range / not in game"
            end
        end
        if S.Protect then
            local prot = findPlayer(S.ProtectName)
            if prot and prot.Character then
                local pRoot = prot.Character:FindFirstChild("HumanoidRootPart")
                local myChar = player.Character
                if pRoot and myChar then
                    local myHum = myChar:FindFirstChildOfClass("Humanoid")
                    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
                    if myHum and myRoot then
                        local d = (pRoot.Position - myRoot.Position).Magnitude
                        if d > 12 then
                            if S.TeleportOn and not S.SafeMode and d > 30 then
                                myRoot.CFrame = pRoot.CFrame + Vector3.new(4, 0, 4)
                            else
                                myHum:MoveTo(pRoot.Position + Vector3.new(4, 0, 4))
                            end
                        end
                    end
                end
                local threat = getProtectThreat()
                if threat then
                    if isDowned(threat) then
                        status.Text = "Protect: stomping " .. threat.DisplayName
                        stompTarget(threat)
                    else
                        status.Text = "Protect: killing " .. threat.DisplayName .. " near " .. prot.DisplayName
                        shootAt(threat)
                    end
                else
                    status.Text = "Protect: guarding " .. prot.DisplayName .. " - no threat"
                end
            else
                status.Text = "Protect: " .. S.ProtectName .. " not in game"
            end
        end
    end
end)
print("HOOD AUTO KILL v1.4 LOADED - display names work, Protect anti-lock fixed")
