-- ANTH OCEAN UI v2.0 - animated water background showcase
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local RunId = tostring(math.random(100000, 999999)) .. tostring(tick())
getgenv().ANTH_OCEAN_RUN = RunId
local function alive()
    return getgenv().ANTH_OCEAN_RUN == RunId
end
for _, v in ipairs(LP.PlayerGui:GetChildren()) do
    if v.Name == "AnthOcean" then
        v:Destroy()
    end
end
local vp = workspace.CurrentCamera.ViewportSize
local W = math.min(300, vp.X - 16)
local H = math.min(372, vp.Y - 16)
local gui = Instance.new("ScreenGui")
gui.Name = "AnthOcean"
gui.ResetOnSpawn = false
gui.Parent = LP.PlayerGui
local function corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
end
local main = Instance.new("Frame")
main.Size = UDim2.new(0, W, 0, H)
main.Position = UDim2.new(0, math.floor((vp.X - W) / 2), 0, math.floor((vp.Y - H) / 2))
main.BackgroundColor3 = Color3.fromRGB(6, 42, 72)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
corner(main, 14)
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 140, 190)),
    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(8, 80, 130)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 28, 58)),
})
grad.Rotation = 90
grad.Parent = main
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(120, 220, 255)
stroke.Thickness = 1
stroke.Transparency = 0.35
stroke.Parent = main
-- light rays
local rays = {}
for i = 1, 4 do
    local ray = Instance.new("Frame")
    ray.Size = UDim2.new(0, 26 + i * 8, 1.4, 0)
    ray.Position = UDim2.new(0, 18 + i * 58, 0, -60)
    ray.Rotation = 18
    ray.BackgroundColor3 = Color3.fromRGB(170, 235, 255)
    ray.BackgroundTransparency = 0.88
    ray.BorderSizePixel = 0
    ray.Parent = main
    table.insert(rays, ray)
end
-- bubbles
local bubbles = {}
for i = 1, 26 do
    local size = math.random(4, 14)
    local b = Instance.new("Frame")
    b.Size = UDim2.new(0, size, 0, size)
    b.Position = UDim2.new(0, math.random(6, W - 16), 0, math.random(0, H))
    b.BackgroundColor3 = Color3.fromRGB(200, 245, 255)
    b.BackgroundTransparency = math.random(55, 82) / 100
    b.BorderSizePixel = 0
    b.Parent = main
    corner(b, 99)
    local bs = Instance.new("UIStroke")
    bs.Color = Color3.fromRGB(220, 250, 255)
    bs.Transparency = 0.55
    bs.Thickness = 1
    bs.Parent = b
    table.insert(bubbles, {frame = b, speed = math.random(14, 42), sway = math.random(4, 14), phase = math.random() * 6.28, x = b.Position.X.Offset})
end
-- waves at bottom: rows of circles moving in sine
local waveLayers = {}
for layer = 1, 3 do
    local dots = {}
    for i = 1, 22 do
        local d = Instance.new("Frame")
        local size = 34
        d.Size = UDim2.new(0, size, 0, size)
        d.Position = UDim2.new(0, (i - 1) * 16 - 10, 1, -26 - layer * 10)
        d.BackgroundColor3 = layer == 1 and Color3.fromRGB(90, 205, 245) or layer == 2 and Color3.fromRGB(35, 145, 205) or Color3.fromRGB(12, 90, 150)
        d.BackgroundTransparency = 0.28 + layer * 0.14
        d.BorderSizePixel = 0
        d.Parent = main
        corner(d, 99)
        table.insert(dots, d)
    end
    table.insert(waveLayers, dots)
end

-- fish silhouettes
local fishes = {}
for i = 1, 5 do
    local f = Instance.new("TextLabel")
    f.Size = UDim2.new(0, 44, 0, 22)
    f.Position = UDim2.new(0, math.random(0, W), 0, math.random(70, H - 90))
    f.BackgroundTransparency = 1
    f.Text = "><>"
    f.TextColor3 = Color3.fromRGB(4, 36, 62)
    f.TextTransparency = 0.45
    f.Font = Enum.Font.GothamBold
    f.TextSize = math.random(13, 22)
    f.Parent = main
    table.insert(fishes, {frame = f, speed = math.random(12, 30), y = f.Position.Y.Offset, phase = math.random() * 6.28})
end
-- jellyfish
local jellies = {}
for i = 1, 3 do
    local j = Instance.new("TextLabel")
    j.Size = UDim2.new(0, 34, 0, 34)
    j.Position = UDim2.new(0, math.random(20, W - 50), 0, math.random(90, H - 120))
    j.BackgroundTransparency = 1
    j.Text = "🪼"
    j.TextSize = 24
    j.TextTransparency = 0.25
    j.Parent = main
    table.insert(jellies, {frame = j, x = j.Position.X.Offset, y = j.Position.Y.Offset, phase = math.random() * 6.28})
end
-- foam sparkles on surface
local foam = {}
for i = 1, 18 do
    local d = Instance.new("Frame")
    local size = math.random(3, 7)
    d.Size = UDim2.new(0, size, 0, size)
    d.Position = UDim2.new(0, math.random(4, W - 10), 0, math.random(4, 44))
    d.BackgroundColor3 = Color3.fromRGB(235, 252, 255)
    d.BackgroundTransparency = 0.35
    d.BorderSizePixel = 0
    d.Parent = main
    corner(d, 99)
    table.insert(foam, {frame = d, phase = math.random() * 6.28})
end

-- glass panel content
local panel = Instance.new("Frame")
panel.Size = UDim2.new(1, -24, 0, H - 108)
panel.Position = UDim2.new(0, 12, 0, 78)
panel.BackgroundColor3 = Color3.fromRGB(4, 30, 52)
panel.BackgroundTransparency = 0.42
panel.BorderSizePixel = 0
panel.Parent = main
corner(panel, 12)
local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(160, 230, 255)
panelStroke.Transparency = 0.65
panelStroke.Parent = panel
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -56, 0, 28)
title.Position = UDim2.new(0, 16, 0, 14)
title.BackgroundTransparency = 1
title.Text = "ANTH  OCEAN"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -56, 0, 16)
sub.Position = UDim2.new(0, 16, 0, 42)
sub.BackgroundTransparency = 1
sub.Text = "animated water background  ·  v2.0"
sub.TextColor3 = Color3.fromRGB(185, 230, 250)
sub.Font = Enum.Font.Gotham
sub.TextSize = 11
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = main
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -42, 0, 14)
closeBtn.BackgroundColor3 = Color3.fromRGB(8, 60, 96)
closeBtn.BackgroundTransparency = 0.25
closeBtn.Text = "–"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15
closeBtn.Parent = main
corner(closeBtn, 9)
local logo = Instance.new("TextButton")
logo.Size = UDim2.new(0, 50, 0, 50)
logo.Position = UDim2.new(0, 12, 0, math.floor(vp.Y / 2))
logo.BackgroundColor3 = Color3.fromRGB(8, 80, 130)
logo.Text = "🌊"
logo.TextSize = 20
logo.Visible = false
logo.Parent = gui
corner(logo, 14)
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 18)
status.Position = UDim2.new(0, 12, 1, -26)
status.BackgroundTransparency = 1
status.Text = "Drag me. Tap – to minimise."
status.TextColor3 = Color3.fromRGB(210, 242, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.Parent = main
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.Parent = panel
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 12)
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 12)
pad.Parent = panel
local function row(label)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = Color3.fromRGB(10, 70, 110)
    b.BackgroundTransparency = 0.28
    b.Text = ""
    b.Parent = panel
    corner(b, 10)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -64, 1, 0)
    l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(255, 255, 255)
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 13
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = b
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, 40, 0, 20)
    pill.Position = UDim2.new(1, -52, 0.5, -10)
    pill.BackgroundColor3 = Color3.fromRGB(20, 50, 72)
    pill.BorderSizePixel = 0
    pill.Parent = b
    corner(pill, 99)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(190, 225, 240)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    corner(knob, 99)
    local on = false
    b.MouseButton1Click:Connect(function()
        on = not on
        pill.BackgroundColor3 = on and Color3.fromRGB(40, 200, 235) or Color3.fromRGB(20, 50, 72)
        knob.Position = on and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        status.Text = label .. (on and "  ON" or "  OFF")
    end)
end
row("Auto Farm")
row("ESP")
row("Fly")
row("Speed")
row("Anti-AFK")
local function makeDraggable(frame, handle)
    local dragging, startPos, framePos, moved = false, nil, nil, 0
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging, moved, startPos, framePos = true, 0, input.Position, frame.AbsolutePosition
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - startPos
            moved = math.max(moved, math.abs(delta.X) + math.abs(delta.Y))
            local v2 = workspace.CurrentCamera.ViewportSize
            frame.Position = UDim2.new(0, math.clamp(framePos.X + delta.X, 0, v2.X - frame.AbsoluteSize.X), 0, math.clamp(framePos.Y + delta.Y, 0, v2.Y - frame.AbsoluteSize.Y))
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    return function() return moved end
end
local dragHandle = Instance.new("TextButton")
dragHandle.Size = UDim2.new(1, -52, 0, 66)
dragHandle.BackgroundTransparency = 1
dragHandle.Text = ""
dragHandle.Parent = main
makeDraggable(main, dragHandle)
local logoMoved = makeDraggable(logo, logo)
closeBtn.MouseButton1Click:Connect(function()
    main.Visible, logo.Visible = false, true
end)
logo.MouseButton1Click:Connect(function()
    if logoMoved() < 8 then
        main.Visible, logo.Visible = true, false
    end
end)
local t0 = tick()
RunService.RenderStepped:Connect(function()
    if not alive() or not main.Visible then
        return
    end
    local t = tick() - t0
    for _, b in ipairs(bubbles) do
        local y = b.frame.Position.Y.Offset - b.speed * 0.016
        if y < -18 then
            y = H + 6
            b.x = math.random(6, W - 16)
        end
        local x = b.x + math.sin(t * 1.6 + b.phase) * b.sway
        b.frame.Position = UDim2.new(0, x, 0, y)
    end
    for layer, dots in ipairs(waveLayers) do
        for i, d in ipairs(dots) do
            local baseY = H - 26 - layer * 10
            local y = baseY + math.sin(t * (1.1 + layer * 0.35) + i * 0.55) * (5 + layer * 2)
            d.Position = UDim2.new(0, (i - 1) * 16 - 10 + math.sin(t * 0.7 + layer) * 6, 0, y)
        end
    end
    for i, ray in ipairs(rays) do
        ray.BackgroundTransparency = 0.86 + math.sin(t * 0.8 + i * 1.4) * 0.05
    end
    grad.Rotation = 90 + math.sin(t * 0.35) * 7
    for _, f in ipairs(fishes) do
        local x = f.frame.Position.X.Offset + f.speed * 0.016
        if x > W + 10 then x = -50 end
        f.frame.Position = UDim2.new(0, x, 0, f.y + math.sin(t * 2 + f.phase) * 6)
    end
    for _, j in ipairs(jellies) do
        j.frame.Position = UDim2.new(0, j.x + math.sin(t * 0.6 + j.phase) * 10, 0, j.y + math.sin(t * 0.9 + j.phase) * 14)
        j.frame.TextTransparency = 0.2 + math.abs(math.sin(t + j.phase)) * 0.25
    end
    for _, d in ipairs(foam) do
        d.frame.BackgroundTransparency = 0.25 + math.abs(math.sin(t * 1.8 + d.phase)) * 0.55
    end
end)
print("[ANTH OCEAN] v2.0 loaded")
