-- THIASES SCRIPT | MM2 Duels Aimlock + Silent Aim v1.2
-- Aimlock only for Murder Mystery 2 Duels. Camera locks to nearest enemy.
-- Changeable keybind: click Change Keybind, press any key, that key toggles aimlock.
-- Default key: Q. RightShift hides / shows UI.
-- RGB UI: rainbow header + border. PlayerGui only, Solara / Delta.
-- Alt only. Aimlock can still get flagged, MM2 checks aim snaps server-side.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

if _G.THIASES_RUNID == nil then _G.THIASES_RUNID = 0 end
_G.THIASES_RUNID = _G.THIASES_RUNID + 1
local RunId = _G.THIASES_RUNID
local function isMine() return _G.THIASES_RUNID == RunId end

pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg ~= nil then
        local o = pg:FindFirstChild("ThiasesMM2")
        if o ~= nil then o:Destroy() end
    end
end)

local S = {}
S.Aimlock = false
S.RGB = true
S.Smooth = true
S.WallCheck = true
S.IgnoreTeammates = true
S.SilentAim = false
S.SilentFOV = 120
S.AimPart = "Head"
local AimKey = Enum.KeyCode.Q
local waitingForKey = false
local currentTarget = nil

local function getTarget()
    local best = nil
    local bestDist = 100000
    local myHrp = nil
    local myChar = LocalPlayer.Character
    if myChar ~= nil then myHrp = myChar:FindFirstChild("HumanoidRootPart") end
    if myHrp == nil then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character ~= nil then
            local isTeammate = false
            if S.IgnoreTeammates then
                if p.Team ~= nil and LocalPlayer.Team ~= nil and p.Team == LocalPlayer.Team then isTeammate = true end
            end
            if not isTeammate then
            local part = p.Character:FindFirstChild(S.AimPart)
            if part == nil then part = p.Character:FindFirstChild("HumanoidRootPart") end
            local hum = p.Character:FindFirstChildOfClass("Humanoid")
            if part ~= nil and hum ~= nil and hum.Health > 0 then
                local dist = (part.Position - myHrp.Position).Magnitude
                if dist < bestDist then
                    if S.WallCheck then
                        local ray = workspace:Raycast(myHrp.Position, part.Position - myHrp.Position, RaycastParams.new())
                        if ray ~= nil and ray.Instance ~= nil and ray.Instance:IsDescendantOf(p.Character) == false then
                            -- wall in the way, skip this player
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
    end
    return best
end

-- SILENT AIM: when ON, your mouse Hit / Target is redirected to the closest
-- enemy near your cursor, so you shoot them without shift-lock / without aiming.
-- This hooks Mouse.Hit via hookmetamethod. If your executor does not support
-- hookmetamethod, Silent Aim will not work - use Aimlock (Q) instead.
local mouse = LocalPlayer:GetMouse()
local silentHookOk = false
local function getClosestToMouse()
    local best = nil
    local bestDist = S.SilentFOV
    local myHrp = nil
    local myChar = LocalPlayer.Character
    if myChar ~= nil then myHrp = myChar:FindFirstChild("HumanoidRootPart") end
    if myHrp == nil then return nil end
    local mousePos = UserInputService:GetMouseLocation()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character ~= nil then
            local isTeammate = false
            if S.IgnoreTeammates and p.Team ~= nil and LocalPlayer.Team ~= nil and p.Team == LocalPlayer.Team then isTeammate = true end
            if not isTeammate then
                local part = p.Character:FindFirstChild(S.AimPart)
                if part == nil then part = p.Character:FindFirstChild("HumanoidRootPart") end
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if part ~= nil and hum ~= nil and hum.Health > 0 then
                    local cam = workspace.CurrentCamera
                    if cam ~= nil then
                        local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                        if onScreen then
                            local d = (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude
                            if d < bestDist then bestDist = d best = p end
                        end
                    end
                end
            end
        end
    end
    return best
end
local function silentTargetPart()
    if not S.SilentAim then return nil end
    local target = getClosestToMouse()
    if target == nil then return nil end
    local part = target.Character:FindFirstChild(S.AimPart)
    if part == nil then part = target.Character:FindFirstChild("HumanoidRootPart") end
    return part
end
pcall(function()
    if hookmetamethod ~= nil then
        local oldIndex = nil
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if self == mouse and S.SilentAim and (key == "Hit" or key == "Target") then
                local part = silentTargetPart()
                if part ~= nil then
                    if key == "Hit" then return part.CFrame end
                    if key == "Target" then return part end
                end
            end
            return oldIndex(self, key)
        end)
        silentHookOk = true
    end
end)

RunService.RenderStepped:Connect(function()
    if not isMine() then return end
    if not S.Aimlock then currentTarget = nil return end
    local target = getTarget()
    currentTarget = target
    if target == nil then return end
    local part = target.Character:FindFirstChild(S.AimPart)
    if part == nil then part = target.Character:FindFirstChild("HumanoidRootPart") end
    if part == nil then return end
    local cam = workspace.CurrentCamera
    if cam == nil then return end
    local look = CFrame.lookAt(cam.CFrame.Position, part.Position)
    if S.Smooth then
        cam.CFrame = cam.CFrame:Lerp(look, 0.35)
    else
        cam.CFrame = look
    end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if waitingForKey then
        AimKey = input.KeyCode
        waitingForKey = false
        return
    end
    if input.KeyCode == AimKey then
        S.Aimlock = not S.Aimlock
    end
end)

-- UI - RGB, PlayerGui only
print("[Thiases] starting")
local pg = LocalPlayer:WaitForChild("PlayerGui")
local gui = Instance.new("ScreenGui")
gui.Name = "ThiasesMM2"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = pg

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 340, 0, 340)
main.Position = UDim2.new(0.5, -170, 0.5, -130)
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
title.Text = "THIASES SCRIPT"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 19
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -20, 0, 16)
sub.Position = UDim2.new(0, 12, 0, 50)
sub.BackgroundTransparency = 1
sub.Text = "MM2 Duels | Aimlock"
sub.TextColor3 = Color3.fromRGB(150, 150, 165)
sub.TextSize = 13
sub.Font = Enum.Font.Gotham
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = main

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
logo.Size = UDim2.new(0, 80, 0, 40)
logo.Position = UDim2.new(0, 10, 0.5, -20)
logo.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
logo.Text = "THIASES"
logo.TextColor3 = Color3.fromRGB(255, 255, 255)
logo.TextSize = 14
logo.Font = Enum.Font.GothamBold
logo.Visible = false
logo.Parent = gui
closeBtn.MouseButton1Click:Connect(function() main.Visible = false logo.Visible = true end)
logo.MouseButton1Click:Connect(function() main.Visible = true logo.Visible = false end)

-- RGB VFX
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

local function makeRow(text, y, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 36)
    b.Position = UDim2.new(0, 12, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
    b.Text = ""
    b.Parent = main
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = b
    local box = Instance.new("TextLabel")
    box.Size = UDim2.new(0, 22, 0, 22)
    box.Position = UDim2.new(0, 10, 0, 7)
    box.BackgroundColor3 = Color3.fromRGB(185, 30, 35)
    box.Text = ""
    box.Parent = b
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = box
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

local aimBtn, aimBox, aimLbl = makeRow("Aimlock: OFF  (press Q)", 76, function() end)
local function refreshAim()
    if S.Aimlock then
        aimBox.Text = "✓"
        aimLbl.Text = "Aimlock: ON  (press " .. tostring(AimKey) .. " to turn off)"
    else
        aimBox.Text = ""
        aimLbl.Text = "Aimlock: OFF  (press " .. tostring(AimKey) .. ")"
    end
end
refreshAim()
aimBtn.MouseButton1Click:Connect(function()
    S.Aimlock = not S.Aimlock
    refreshAim()
end)
-- keep the label in sync when the keybind toggles it
task.spawn(function()
    while isMine() do
        task.wait(0.2)
        refreshAim()
    end
end)

local keyBtn, keyBox, keyLbl = makeRow("Change Keybind: Q", 120, function() end)
keyBtn.MouseButton1Click:Connect(function()
    waitingForKey = true
    keyLbl.Text = "Press any key..."
end)
task.spawn(function()
    while isMine() do
        task.wait(0.2)
        if not waitingForKey then
            keyLbl.Text = "Change Keybind: " .. tostring(AimKey)
        end
    end
end)

local partBtn, partBox, partLbl = makeRow("Aim Part: Head", 164, function() end)
partBtn.MouseButton1Click:Connect(function()
    if S.AimPart == "Head" then S.AimPart = "HumanoidRootPart" else S.AimPart = "Head" end
    partLbl.Text = "Aim Part: " .. S.AimPart
end)

local teamBtn, teamBox, teamLbl = makeRow("Ignore Teammates: ON", 208, function() end)
teamBtn.MouseButton1Click:Connect(function()
    S.IgnoreTeammates = not S.IgnoreTeammates
    if S.IgnoreTeammates then teamLbl.Text = "Ignore Teammates: ON" teamBox.Text = "✓" else teamLbl.Text = "Ignore Teammates: OFF" teamBox.Text = "" end
end)
teamBox.Text = "✓"

local silentBtn, silentBox, silentLbl = makeRow("Silent Aim: OFF", 252, function() end)
silentBtn.MouseButton1Click:Connect(function()
    S.SilentAim = not S.SilentAim
    if S.SilentAim then
        silentLbl.Text = "Silent Aim: ON - shoot normally, no shift-lock"
        silentBox.Text = "✓"
        if not silentHookOk then silentLbl.Text = "Silent Aim: ON - hook not supported, use Aimlock" end
    else
        silentLbl.Text = "Silent Aim: OFF"
        silentBox.Text = ""
    end
end)

local rgbBtn, rgbBox, rgbLbl = makeRow("RGB UI: ON", 296, function() end)
rgbBtn.MouseButton1Click:Connect(function()
    S.RGB = not S.RGB
    if S.RGB then rgbLbl.Text = "RGB UI: ON" rgbBox.Text = "✓" else rgbLbl.Text = "RGB UI: OFF" rgbBox.Text = "" end
end)
rgbBox.Text = "✓"

local note = Instance.new("TextLabel")
note.Size = UDim2.new(1, -24, 0, 16)
note.Position = UDim2.new(0, 12, 0, 324)
note.BackgroundTransparency = 1
note.Text = "RightShift hides UI | Alt only"
note.TextColor3 = Color3.fromRGB(150, 150, 165)
note.TextSize = 12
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

print("[Thiases] THIASES SCRIPT loaded - press Q for aimlock")
