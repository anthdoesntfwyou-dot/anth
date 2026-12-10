-- HOOD AUTO KILL v1.0 | Hood Customs / Da Hood | Mobile Delta | Keyless
-- Auto Kill only: aimlock + auto shoot + auto stomp. No fly, no speed, no hitbox.
-- Alt account only. Da Hood bans for this.
local RunId = tostring(tick())
getgenv().HoodAutoKillRunId = RunId
local function isCurrent()
    return getgenv().HoodAutoKillRunId == RunId
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera
local S = {}
S.AutoKill = false
S.AimPart = "HumanoidRootPart"
S.Range = 120
S.Smooth = 0.2
local oldGui = player.PlayerGui:FindFirstChild("HoodAutoKill")
if oldGui then
    oldGui:Destroy()
end
local function isEnemy(p)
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
local function getClosest()
    local best = nil
    local bestDist = S.Range
    local myChar = player.Character
    if not myChar then
        return nil
    end
    local myRoot = myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then
        return nil
    end
    for i, p in ipairs(Players:GetPlayers()) do
        if isEnemy(p) then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local d = (root.Position - myRoot.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = p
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
local function stompTarget(target)
    if not target then
        return
    end
    local char = player.Character
    if not char then
        return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then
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
    local tHum = target.Character:FindFirstChildOfClass("Humanoid")
    if not tHum then
        return
    end
    if tHum.Health <= 0 then
        return
    end
    if tHum:GetState() == Enum.HumanoidStateType.Physics then
        return
    end
    local downed = target.Character:FindFirstChild("BodyEffects")
    if downed then
        local ko = downed:FindFirstChild("K.O")
        if ko and ko.Value then
            root.CFrame = tRoot.CFrame + Vector3.new(0, 3, 0)
            task.wait(0.3)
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
frame.Size = UDim2.new(0.85, 0, 0, 170)
frame.Position = UDim2.new(0.075, 0, 0.3, 0)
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
title.Text = "HOOD AUTO KILL"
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
local killBtn = Instance.new("TextButton")
killBtn.Size = UDim2.new(1, -20, 0, 50)
killBtn.Position = UDim2.new(0, 10, 0, 45)
killBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
killBtn.Text = "AUTO KILL: OFF"
killBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
killBtn.TextScaled = true
killBtn.Font = Enum.Font.SourceSansBold
killBtn.Parent = frame
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 30)
status.Position = UDim2.new(0, 10, 0, 105)
status.BackgroundTransparency = 1
status.Text = "Equip a gun, tap AUTO KILL"
status.TextColor3 = Color3.fromRGB(180, 180, 180)
status.TextScaled = true
status.Font = Enum.Font.SourceSans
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
killBtn.MouseButton1Click:Connect(function()
    S.AutoKill = not S.AutoKill
    if S.AutoKill then
        killBtn.Text = "AUTO KILL: ON"
        killBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        status.Text = "Auto Kill ON - hunting"
    else
        killBtn.Text = "AUTO KILL: OFF"
        killBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        status.Text = "Auto Kill OFF"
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
        task.wait(0.1)
        if S.AutoKill then
            local target = getClosest()
            if target then
                status.Text = "Target: " .. target.Name
                local part = target.Character:FindFirstChild(S.AimPart)
                if part then
                    local targetPos = part.Position
                    local camPos = camera.CFrame.Position
                    local look = CFrame.lookAt(camPos, targetPos)
                    camera.CFrame = camera.CFrame:Lerp(look, S.Smooth)
                    local tool = getTool()
                    if tool then
                        tool:Activate()
                    end
                    stompTarget(target)
                end
            else
                status.Text = "No target in range"
            end
        end
    end
end)
print("HOOD AUTO KILL v1.0 LOADED - tap AUTO KILL")
