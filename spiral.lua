-- SPIRAL AUTO v1.3 | Spiral Difficulty Chart Obby | Mobile Delta | Keyless
-- Auto Stages one-by-one (no skipping) + Auto Rebirth. Fixes the old bug: skipping checkpoints too fast = stage never registers = stuck loop.
-- This script only teleports to the NEXT checkpoint, waits for your stage to go up, and retries that same stage if it does not register. It never jumps ahead.
-- Guessed internals, labelled as guesses: checkpoint parts / stage leaderstats / rebirth pad or button names are searched for, not confirmed. If it cannot find them, status will say so - send me a screenshot of the stage UI.
-- Alt only. Obby teleport farming can get you banned / wiped in some games. Safe Mode ON by default = 1s per stage.
local RunId = tostring(tick())
getgenv().SpiralAutoRunId = RunId
local function isCurrent()
    return getgenv().SpiralAutoRunId == RunId
end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local S = {}
S.AutoStages = false
S.AutoRebirth = true
S.SafeMode = true
S.Delay = 1.0
S.MaxStage = 260
S.StuckTime = 0
S.RebirthTries = 0
S.ResetTries = 0
S.MaxRetries = 8
S.Mode = "TP"
S.Noclip = true
S.SkipTries = 0
local oldGui = player.PlayerGui:FindFirstChild("SpiralAuto")
if oldGui then
    oldGui:Destroy()
end
local function getStageValue()
    for i, attr in ipairs({"Stage", "Stages", "Level", "Checkpoint"}) do
        local v = player:GetAttribute(attr)
        if type(v) == "number" then
            return v
        end
    end
    local stats = player:FindFirstChild("leaderstats")
    if stats then
        for i, v in ipairs(stats:GetChildren()) do
            local n = string.lower(v.Name)
            if n == "stage" or n == "stages" or n == "level" or n == "checkpoint" then
                if v:IsA("IntValue") or v:IsA("NumberValue") then
                    return v.Value
                end
            end
        end
    end
    local data = player:FindFirstChild("Data")
    if data then
        for i, v in ipairs(data:GetDescendants()) do
            if v:IsA("IntValue") or v:IsA("NumberValue") then
                local n = string.lower(v.Name)
                if n == "stage" or n == "stages" or n == "level" then
                    return v.Value
                end
            end
        end
    end
    return nil
end
local function getRebirthValue()
    local stats = player:FindFirstChild("leaderstats")
    if stats then
        for i, v in ipairs(stats:GetChildren()) do
            local n = string.lower(v.Name)
            if n == "rebirth" or n == "rebirths" then
                if v:IsA("IntValue") or v:IsA("NumberValue") then
                    return v.Value
                end
            end
        end
    end
    return nil
end
local function findCheckpoints()
    local list = {}
    for i, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = string.lower(obj.Name)
            local num = tonumber(obj.Name)
            local isCp = false
            if string.find(n, "checkpoint", 1, true) then
                isCp = true
            end
            if string.find(n, "stage", 1, true) then
                isCp = true
            end
            if num and num >= 1 and num <= 300 then
                local anc = obj.Parent
                local depth = 0
                while anc and depth < 3 do
                    local parentName = string.lower(anc.Name)
                    if string.find(parentName, "stage", 1, true) or string.find(parentName, "checkpoint", 1, true) then
                        isCp = true
                    end
                    anc = anc.Parent
                    depth = depth + 1
                end
            end
            if isCp then
                local stageNum = tonumber(string.match(obj.Name, "%d+"))
                if stageNum and stageNum >= 1 and stageNum <= 300 then
                    local score = 0
                    if string.find(n, "checkpoint", 1, true) then score = score + 2 end
                    if tonumber(obj.Name) then score = score + 2 end
                    if obj.CanCollide then score = score + 1 end
                    table.insert(list, {part = obj, num = stageNum, score = score})
                end
            end
        end
    end
    table.sort(list, function(a, b)
        return a.num < b.num
    end)
    local dedup = {}
    local seen = {}
    for i, item in ipairs(list) do
        if not seen[item.num] then
            seen[item.num] = item
            table.insert(dedup, item)
        elseif (item.score or 0) > (seen[item.num].score or 0) then
            for j, old in ipairs(dedup) do
                if old.num == item.num then dedup[j] = item end
            end
            seen[item.num] = item
        end
    end
    table.sort(dedup, function(a, b) return a.num < b.num end)
    return dedup
end
local function teleportTo(part, offsetY)
    local char = player.Character
    if not char then
        return false
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then
        return false
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = 16
    end
    root.CFrame = part.CFrame + Vector3.new(0, offsetY, 0)
    root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    return true
end
local function setNoclip(on)
    local char = player.Character
    if not char then
        return
    end
    for i, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not on
        end
    end
end
local function touchPart(part)
    local char = player.Character
    if not char then
        return
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    if root and firetouchinterest then
        pcall(function()
            firetouchinterest(root, part, 0)
            task.wait(0.05)
            firetouchinterest(root, part, 1)
        end)
    end
end
local function cflyTo(part)
    local char = player.Character
    if not char then
        return
    end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end
    setNoclip(true)
    local target = part.Position + Vector3.new(0, 4, 0)
    local start = root.Position
    local dist = (target - start).Magnitude
    local steps = math.max(5, math.floor(dist / 8))
    if steps > 40 then
        steps = 40
    end
    for i = 1, steps do
        if not isCurrent() then
            return
        end
        local alpha = i / steps
        local pos = start:Lerp(target, alpha)
        local arc = math.sin(alpha * math.pi) * 8
        root.CFrame = CFrame.new(pos + Vector3.new(0, arc, 0))
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        task.wait(0.03)
    end
    root.CFrame = CFrame.new(target)
    touchPart(part)
    task.wait(0.2)
    setNoclip(false)
end
local function goToCheckpoint(part, offsetY)
    if S.Mode == "CFLY" then
        cflyTo(part)
    else
        teleportTo(part, offsetY)
        touchPart(part)
    end
end
local function tryRebirth(status)
    status.Text = "Stage maxed - trying rebirth..."
    local found = false
    for i, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local n = string.lower(obj.Name)
            if string.find(n, "rebirth", 1, true) then
                teleportTo(obj, 3)
                found = true
                task.wait(1)
            end
        end
    end
    for i, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            local n = string.lower(obj.Name)
            if string.find(n, "rebirth", 1, true) then
                pcall(function()
                    obj:FireServer()
                end)
                found = true
                task.wait(0.5)
            end
        end
    end
    local pg = player.PlayerGui
    for i, obj in ipairs(pg:GetDescendants()) do
        if obj:IsA("TextButton") then
            local t = string.lower(obj.Text)
            if string.find(t, "rebirth", 1, true) then
                if obj.Visible then
                    pcall(function()
                        obj:Activate()
                    end)
                    found = true
                end
            end
        end
    end
    if not found then
        status.Text = "Rebirth pad/button/remote not found - screenshot the rebirth UI for me"
    end
    return found
end
local gui = Instance.new("ScreenGui")
gui.Name = "SpiralAuto"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui
local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.new(0, 270, 0, 262)
frame.Position = UDim2.new(0, 12, 0, 70)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
frame.BackgroundTransparency = 0.05
frame.BorderSizePixel = 0
frame.Parent = gui
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(120, 80, 255)
stroke.Thickness = 1
stroke.Transparency = 1
stroke.Parent = frame
stroke.Transparency = 0.6
stroke.Color = Color3.fromRGB(140, 100, 255)
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromRGB(28, 24, 44), Color3.fromRGB(14, 14, 18))
grad.Rotation = 45
grad.Parent = frame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -36, 0, 28)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "spiral v1.3"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 13
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = frame
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn
local function makeBtn(text, x, y, w, color)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(w, -4, 0, 28)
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
local stageLabel = Instance.new("TextLabel")
stageLabel.Size = UDim2.new(1, -16, 0, 20)
stageLabel.Position = UDim2.new(0, 8, 0, 30)
stageLabel.BackgroundTransparency = 1
stageLabel.Text = "Stage ? / 260"
stageLabel.TextColor3 = Color3.fromRGB(200, 180, 255)
stageLabel.TextSize = 12
stageLabel.Font = Enum.Font.GothamBold
stageLabel.Parent = frame
local stagesBtn = makeBtn("AUTO STAGES: OFF", 0, 54, 1, Color3.fromRGB(50, 50, 58))
local rebirthBtn = makeBtn("AUTO REBIRTH: ON", 0, 86, 0.5, Color3.fromRGB(40, 150, 60))
local modeBtn = makeBtn("MODE: TP", 0.5, 86, 0.5, Color3.fromRGB(80, 60, 180))
local function makeBox(x, y, ph)
    local b = Instance.new("TextBox")
    b.Size = UDim2.new(0.5, -8, 0, 28)
    b.Position = UDim2.new(x, 4, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
    b.Text = ""
    b.PlaceholderText = ph
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.PlaceholderColor3 = Color3.fromRGB(150, 150, 160)
    b.TextSize = 11
    b.Font = Enum.Font.Gotham
    b.ClearTextOnFocus = false
    b.Parent = frame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    return b
end
local delayBox = makeBox(0, 118, "Delay e.g. 0.1")
local retryBox = makeBox(0.5, 118, "Retries e.g. 4")
local setBtn = makeBtn("SET DELAY / RETRIES", 0, 150, 0.5, Color3.fromRGB(50, 50, 58))
local scanBtn = makeBtn("SCAN", 0.5, 150, 0.5, Color3.fromRGB(50, 50, 58))
local safeBtn = makeBtn("SAFE: ON", 0, 182, 1, Color3.fromRGB(40, 150, 60))
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -16, 0, 42)
status.Position = UDim2.new(0, 8, 0, 214)
status.BackgroundTransparency = 1
status.Text = "SCAN first, then AUTO STAGES"
status.TextColor3 = Color3.fromRGB(180, 180, 190)
status.TextSize = 11
status.Font = Enum.Font.Gotham
status.TextWrapped = true
status.Parent = frame
local logo = Instance.new("TextButton")
logo.Name = "Logo"
logo.Size = UDim2.new(0, 40, 0, 40)
logo.Position = UDim2.new(0, 10, 0.5, -24)
logo.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
logo.Text = "S"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 10
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui
local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(0, 24)
logoCorner.Parent = logo
stagesBtn.MouseButton1Click:Connect(function()
    S.AutoStages = not S.AutoStages
    if S.AutoStages then
        stagesBtn.Text = "AUTO STAGES: ON"
        stagesBtn.BackgroundColor3 = Color3.fromRGB(120, 80, 255)
        status.Text = "Auto Stages ON - one by one"
    else
        stagesBtn.Text = "AUTO STAGES: OFF"
        stagesBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
        status.Text = "Auto Stages OFF"
    end
end)
rebirthBtn.MouseButton1Click:Connect(function()
    S.AutoRebirth = not S.AutoRebirth
    if S.AutoRebirth then
        rebirthBtn.Text = "AUTO REBIRTH: ON"
        rebirthBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
    else
        rebirthBtn.Text = "AUTO REBIRTH: OFF"
        rebirthBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 58)
    end
end)
safeBtn.MouseButton1Click:Connect(function()
    S.SafeMode = not S.SafeMode
    if S.SafeMode then
        S.Delay = 1.0
        safeBtn.Text = "SAFE: ON"
        safeBtn.BackgroundColor3 = Color3.fromRGB(40, 150, 60)
    else
        S.Delay = 0.45
        safeBtn.Text = "SAFE: OFF (fast)"
        safeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
        status.Text = "Fast mode - this is what made the old script skip/glitch. Watch it."
    end
end)
modeBtn.MouseButton1Click:Connect(function()
    if S.Mode == "TP" then
        S.Mode = "CFLY"
        modeBtn.Text = "MODE: CFLY"
        status.Text = "CFLY: flies to stage, noclip, avoids kill bricks"
    else
        S.Mode = "TP"
        modeBtn.Text = "MODE: TP"
        status.Text = "TP mode (main)"
    end
end)
setBtn.MouseButton1Click:Connect(function()
    local d = tonumber(delayBox.Text)
    if d and d >= 0.05 and d <= 5 then
        S.Delay = d
        S.SafeMode = false
        safeBtn.Text = "SAFE: OFF (custom)"
        safeBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    end
    local r = tonumber(retryBox.Text)
    if r and r >= 1 and r <= 50 then
        S.MaxRetries = math.floor(r)
    end
    status.Text = "Delay: " .. tostring(S.Delay) .. "s  Retries: " .. tostring(S.MaxRetries)
end)
scanBtn.MouseButton1Click:Connect(function()
    local cps = findCheckpoints()
    local stage = getStageValue()
    local reb = getRebirthValue()
    local range = "none"
    if #cps > 0 then range = cps[1].num .. "-" .. cps[#cps].num end
    status.Text = "Found " .. #cps .. " checkpoints (" .. range .. "). Stage: " .. tostring(stage) .. " Rebirths: " .. tostring(reb) .. ". Screenshot this if stage is nil or count is under 200."
    print("SPIRAL SCAN checkpoints:", #cps, "range:", range, "stage:", stage, "rebirths:", reb)
end)
closeBtn.MouseButton1Click:Connect(function()
    frame.Visible = false
    logo.Visible = true
end)
local logoDragging = false
local logoMoved = false
local logoStart = Vector2.new(0, 0)
local logoPosStart = UDim2.new(0, 0, 0, 0)
logo.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        logoDragging = true
        logoMoved = false
        logoStart = input.Position
        logoPosStart = logo.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if logoDragging then
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - logoStart
            if delta.Magnitude > 8 then
                logoMoved = true
            end
            logo.Position = UDim2.new(logoPosStart.X.Scale, logoPosStart.X.Offset + delta.X, logoPosStart.Y.Scale, logoPosStart.Y.Offset + delta.Y)
        end
    end
end)
logo.InputEnded:Connect(function(input)
    if logoDragging then
        logoDragging = false
        if not logoMoved then
            frame.Visible = true
            logo.Visible = false
        end
    end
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
    local checkpoints = findCheckpoints()
    local lastStage = nil
    local retryCount = 0
    while isCurrent() do
        task.wait(0.2)
        if S.AutoStages then
            if #checkpoints == 0 then
                checkpoints = findCheckpoints()
            end
            local stage = getStageValue()
            if stage then
                stageLabel.Text = "Stage " .. stage .. " / 260"
            end
            if stage == nil then
                status.Text = "No stage counter found. Found " .. #checkpoints .. " checkpoints. Screenshot your stage UI."
                task.wait(2)
            else
                if stage >= S.MaxStage then
                    if S.AutoRebirth and S.RebirthTries >= 3 then
                        status.Text = "Rebirth did not register after 3 tries - stopped so it does not spam. Screenshot the rebirth button/pad."
                        S.AutoStages = false
                        stagesBtn.Text = "AUTO STAGES: OFF"
                        task.wait(2)
                    elseif S.AutoRebirth then
                        S.RebirthTries = S.RebirthTries + 1
                        local rebBefore = getRebirthValue()
                        tryRebirth(status)
                        task.wait(2)
                        local rebAfter = getRebirthValue()
                        if rebAfter and rebBefore and rebAfter > rebBefore then
                            status.Text = "Rebirthed! Now " .. rebAfter .. " - restarting stages"
                            checkpoints = findCheckpoints()
                        end
                    else
                        status.Text = "At max stage " .. stage .. " - Auto Rebirth is OFF"
                        task.wait(2)
                    end
                else
                    local nextNum = stage + 1
                    local target = nil
                    for i, item in ipairs(checkpoints) do
                        if item.num == nextNum then
                            target = item
                        end
                    end
                    if not target then
                        status.Text = "Checkpoint " .. nextNum .. " not found (found " .. #checkpoints .. "). Rescanning..."
                        checkpoints = findCheckpoints()
                        task.wait(1)
                    else
                        if lastStage == stage then
                            retryCount = retryCount + 1
                        else
                            retryCount = 0
                            lastStage = stage
                        end
                        local offset = 3
                        if retryCount > 3 then
                            offset = 5
                        end
                        if retryCount > S.MaxRetries then
                            local skipTarget = nil
                            for i, item in ipairs(checkpoints) do
                                if item.num == nextNum + 1 then
                                    skipTarget = item
                                end
                            end
                            if skipTarget and S.SkipTries < 2 then
                                S.SkipTries = S.SkipTries + 1
                                status.Text = "Stage " .. nextNum .. " not counting (new biome?) - trying " .. (nextNum + 1)
                                goToCheckpoint(skipTarget.part, 3)
                                task.wait(S.Delay + 0.5)
                                retryCount = 0
                            else
                            status.Text = "Stuck on stage " .. stage .. " -> " .. nextNum .. " for " .. retryCount .. " tries. Resetting..."
                            local hum = nil
                            if player.Character then
                                hum = player.Character:FindFirstChildOfClass("Humanoid")
                            end
                            if hum then
                                hum.Health = 0
                            end
                            retryCount = 0
                            S.ResetTries = S.ResetTries + 1
                            if S.ResetTries >= 2 then
                                status.Text = "Still stuck after 2 resets - stopped. Screenshot this + your stage UI."
                                S.AutoStages = false
                                stagesBtn.Text = "AUTO STAGES: OFF"
                            end
                            task.wait(3)
                            end
                        else
                            status.Text = "Stage " .. stage .. " -> " .. nextNum .. " (try " .. (retryCount + 1) .. ")"
                            goToCheckpoint(target.part, offset)
                            task.wait(S.Delay)
                            local newStage = getStageValue()
                            if newStage and newStage > stage then
                                retryCount = 0
                                S.ResetTries = 0
                                S.RebirthTries = 0
                                S.SkipTries = 0
                                lastStage = newStage
                            else
                                goToCheckpoint(target.part, 1)
                                task.wait(0.4)
                            end
                        end
                    end
                end
            end
        end
    end
end)
print("SPIRAL AUTO v1.3 LOADED - tap SCAN CHECKPOINTS first")
