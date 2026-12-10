-- HOOD AUTO KILL v1.3 SAFE | Hood Customs / Da Hood | Mobile Delta | Keyless
-- Anti-cheat recheck 2026-12-10: Hood Customs bans exploiting + full data wipe. Speed/teleport = Extreme risk, movement validation. Aimbot/ESP = Extreme, server-side stats.
-- Removed for v1.3: CFrame teleport stomp (teleport flag), No Reload ammo tampering (server-side, ineffective + flag), 0.05s fire spam (fire-rate stats), 200-stud locks.
-- Safe Mode ON by default: smooth aim only, 0.35s shots with jitter, walk-to stomp, 80-stud range, 25-stud protect range. Turn Safe Mode OFF at your own risk.
local RunId = tostring(tick())
getgenv().HoodAutoKillRunId = RunId
local function isCurrent()
    return getgenv().HoodAutoKillRunId == RunId
end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local S = {}
S.AutoKill = false
S.Protect = false
S.SilentAim = true
S.SafeMode = true
S.Range = 80
S.ProtectRange = 25
S.Smooth = 0.12
S.Targets = {}
S.Safe = {}
S.ProtectName = ""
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
local function inList(list, name)
    for i, n in ipairs(list) do
        if string.lower(n) == string.lower(name) then
            return true
        end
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
        local name = S.Targets[idx]
        local p = Players:FindFirstChild(name)
        if p and isAlive(p) then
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
    return nil
end
local function getProtectThreat()
    if S.ProtectName == "" then
        return nil
    end
    local prot = Players:FindFirstChild(S.ProtectName)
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
            if p.Name ~= S.ProtectName then
                if not inList(S.Safe, p.Name) then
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
local function shootAt(target)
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
        camera.CFrame = camera.CFrame:Lerp(look, S.Smooth)
        tool:Activate()
    else
        if S.SilentAim then
            local oldCf = camera.CFrame
            local camPos = camera.CFrame.Position
            local look = CFrame.lookAt(camPos, head.Position)
            camera.CFrame = look
            tool:Activate()
            task.wait(0.15)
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
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:MoveTo(tRoot.Position)
    end
    task.wait(0.5)
    local myRoot2 = char:FindFirstChild("HumanoidRootPart")
    if myRoot2 and tRoot then
        local d = (tRoot.Position - myRoot2.Position).Magnitude
        if d < 8 then
            local tool = getTool()
            if tool then
                tool:Activate()
            end
        end
    end
end
local gui = Instance.new("ScreenGui")
gui.Name = "HoodAutoKill"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui
local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0.88, 0, 0, 430)
frame.Position = UDim2.new(0.06, 0, 0.08, 0)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.BorderSizePixel = 0
frame.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = frame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 36)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "HOOD AUTO KILL v1.3 SAFE"
title.TextColor3 = Color3.fromRGB(255, 60, 60)
title.TextScaled = true
title.Font = Enum.Font.SourceSansBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -35, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Parent = frame
local targetBox = Instance.new("TextBox")
targetBox.Size = UDim2.new(1, -20, 0, 36)
targetBox.Position = UDim2.new(0, 10, 0, 42)
targetBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
targetBox.Text = ""
targetBox.PlaceholderText = "Targets: name1, name2, name3"
targetBox.TextColor3 = Color3.fromRGB(255, 255, 255)
targetBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
targetBox.TextScaled = true
targetBox.Font = Enum.Font.SourceSans
targetBox.ClearTextOnFocus = false
targetBox.Parent = frame
local protectBox = Instance.new("TextBox")
protectBox.Size = UDim2.new(1, -20, 0, 36)
protectBox.Position = UDim2.new(0, 10, 0, 84)
protectBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
protectBox.Text = ""
protectBox.PlaceholderText = "Protect: username to guard"
protectBox.TextColor3 = Color3.fromRGB(255, 255, 255)
protectBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
protectBox.TextScaled = true
protectBox.Font = Enum.Font.SourceSans
protectBox.ClearTextOnFocus = false
protectBox.Parent = frame
local safeBox = Instance.new("TextBox")
safeBox.Size = UDim2.new(1, -20, 0, 36)
safeBox.Position = UDim2.new(0, 10, 0, 126)
safeBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
safeBox.Text = ""
safeBox.PlaceholderText = "Don't kill: name1, name2"
safeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
safeBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
safeBox.TextScaled = true
safeBox.Font = Enum.Font.SourceSans
safeBox.ClearTextOnFocus = false
safeBox.Parent = frame
local setBtn = Instance.new("TextButton")
setBtn.Size = UDim2.new(1, -20, 0, 36)
setBtn.Position = UDim2.new(0, 10, 0, 168)
setBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
setBtn.Text = "SET TARGETS / PROTECT / SAFE"
setBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
setBtn.TextScaled = true
setBtn.Font = Enum.Font.SourceSansBold
setBtn.Parent = frame
local killBtn = Instance.new("TextButton")
killBtn.Size = UDim2.new(1, -20, 0, 46)
killBtn.Position = UDim2.new(0, 10, 0, 210)
killBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
killBtn.Text = "AUTO KILL: OFF"
killBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
killBtn.TextScaled = true
killBtn.Font = Enum.Font.SourceSansBold
killBtn.Parent = frame
local protectBtn = Instance.new("TextButton")
protectBtn.Size = UDim2.new(1, -20, 0, 46)
protectBtn.Position = UDim2.new(0, 10, 0, 262)
protectBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
protectBtn.Text = "PROTECT: OFF"
protectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
protectBtn.TextScaled = true
protectBtn.Font = Enum.Font.SourceSansBold
protectBtn.Parent = frame
local silentBtn = Instance.new("TextButton")
silentBtn.Size = UDim2.new(0.48, -5, 0, 38)
silentBtn.Position = UDim2.new(0, 10, 0, 314)
silentBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
silentBtn.Text = "SILENT AIM: ON"
silentBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
silentBtn.TextScaled = true
silentBtn.Font = Enum.Font.SourceSansBold
silentBtn.Parent = frame
local reloadBtn = Instance.new("TextButton")
reloadBtn.Size = UDim2.new(0.48, -5, 0, 38)
reloadBtn.Position = UDim2.new(0.52, 5, 0, 314)
reloadBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
reloadBtn.Text = "SAFE MODE: ON"
reloadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
reloadBtn.TextScaled = true
reloadBtn.Font = Enum.Font.SourceSansBold
reloadBtn.Parent = frame
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 60)
status.Position = UDim2.new(0, 10, 0, 358)
status.BackgroundTransparency = 1
status.Text = "Set names, equip gun, tap AUTO KILL or PROTECT"
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.TextScaled = true
status.Font = Enum.Font.SourceSans
status.TextWrapped = true
status.Parent = frame
local logo = Instance.new("TextButton")
logo.Name = "Logo"
logo.Size = UDim2.new(0, 60, 0, 60)
logo.Position = UDim2.new(0, 10, 0.5, -30)
logo.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
logo.Text = "HOOD"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextScaled = true
logo.Font = Enum.Font.SourceSansBold
logo.Visible = false
logo.Parent = gui
local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(0, 30)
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
    else
        S.ProtectName = ""
    end
    S.Safe = splitNames(safeBox.Text)
    status.Text = "Set: " .. #S.Targets .. " targets, Protect: " .. S.ProtectName .. ", Safe: " .. #S.Safe
end)
killBtn.MouseButton1Click:Connect(function()
    if #S.Targets == 0 then
        status.Text = "Set targets first!"
        return
    end
    S.AutoKill = not S.AutoKill
    if S.AutoKill then
        S.Protect = false
        protectBtn.Text = "PROTECT: OFF"
        protectBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        killBtn.Text = "AUTO KILL: ON"
        killBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        status.Text = "Auto Kill ON - hunting targets"
    else
        killBtn.Text = "AUTO KILL: OFF"
        killBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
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
        killBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        protectBtn.Text = "PROTECT: ON"
        protectBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
        status.Text = "Protect ON - guarding " .. S.ProtectName
    else
        protectBtn.Text = "PROTECT: OFF"
        protectBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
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
        silentBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    end
end)
reloadBtn.MouseButton1Click:Connect(function()
    S.SafeMode = not S.SafeMode
    if S.SafeMode then
        S.Range = 80
        S.ProtectRange = 25
        S.Smooth = 0.12
        reloadBtn.Text = "SAFE MODE: ON"
        reloadBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
        status.Text = "Safe Mode ON - slow smooth shots, walk stomp"
    else
        S.Range = 200
        S.ProtectRange = 40
        S.Smooth = 0.35
        reloadBtn.Text = "SAFE MODE: OFF"
        reloadBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        status.Text = "Safe Mode OFF - aggressive, high ban risk"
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
task.spawn(function()
    while isCurrent() do
        if S.SafeMode then
            task.wait(0.35 + math.random() * 0.15)
        else
            task.wait(0.12)
        end
        if S.AutoKill then
            local target = getTarget()
            if target then
                if isDowned(target) then
                    status.Text = "Stomping: " .. target.Name
                    stompTarget(target)
                    S.TargetIndex = S.TargetIndex + 1
                    if S.TargetIndex > #S.Targets then
                        S.TargetIndex = 1
                    end
                else
                    status.Text = "Killing: " .. target.Name
                    shootAt(target)
                end
            else
                status.Text = "Targets not in range / not in game"
            end
        end
        if S.Protect then
            local prot = Players:FindFirstChild(S.ProtectName)
            if prot and prot.Character then
                local pRoot = prot.Character:FindFirstChild("HumanoidRootPart")
                local myChar = player.Character
                if pRoot and myChar then
                    local myHum = myChar:FindFirstChildOfClass("Humanoid")
                    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
                    if myHum and myRoot then
                        local d = (pRoot.Position - myRoot.Position).Magnitude
                        if d > 12 then
                            myHum:MoveTo(pRoot.Position + Vector3.new(4, 0, 4))
                        end
                    end
                end
                local threat = getProtectThreat()
                if threat then
                    if isDowned(threat) then
                        status.Text = "Protect: stomping " .. threat.Name
                        stompTarget(threat)
                    else
                        status.Text = "Protect: killing " .. threat.Name .. " near " .. S.ProtectName
                        shootAt(threat)
                    end
                else
                    status.Text = "Protect: guarding " .. S.ProtectName .. " - no threat close"
                end
            else
                status.Text = "Protect: " .. S.ProtectName .. " not in game"
            end
        end
    end
end)
print("HOOD AUTO KILL v1.3 SAFE LOADED - Safe Mode ON, set targets / protect first")
