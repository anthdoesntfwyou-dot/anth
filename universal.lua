-- ANTH UNIVERSAL v1.0 - Red Hub style, admin + fling, everyone-side where possible
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local LP = Players.LocalPlayer
local RunId = tostring(math.random(100000, 999999)) .. tostring(tick())
getgenv().ANTH_UNIVERSAL_RUN = RunId
local function alive()
    return getgenv().ANTH_UNIVERSAL_RUN == RunId
end
for _, v in ipairs(LP.PlayerGui:GetChildren()) do
    if v.Name == "AnthUniversal" then
        v:Destroy()
    end
end
local S = {}
S.Fly = false
S.Noclip = false
S.ESP = false
S.InfJump = false
S.Speed = 16
S.Jump = 50
S.Flinging = false
S.BH = false
S.TOR = false
S.Target = ""
local function char()
    return LP.Character
end
local function hum()
    local c = char()
    if c then
        return c:FindFirstChildOfClass("Humanoid")
    end
    return nil
end
local function hrp()
    local c = char()
    if c then
        return c:FindFirstChild("HumanoidRootPart")
    end
    return nil
end
local function findPlayer(name)
    if not name or name == "" then
        return nil
    end
    local low = string.lower(name)
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            if string.lower(p.Name) == low or string.lower(p.DisplayName) == low then
                return p
            end
        end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP then
            if string.find(string.lower(p.Name), low, 1, true) or string.find(string.lower(p.DisplayName), low, 1, true) then
                return p
            end
        end
    end
    return nil
end
local function nearestPlayer()
    local h = hrp()
    if not h then
        return nil
    end
    local best = nil
    local bd = 99999
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local t = p.Character:FindFirstChild("HumanoidRootPart")
            if t then
                local d = (t.Position - h.Position).Magnitude
                if d < bd then
                    bd = d
                    best = p
                end
            end
        end
    end
    return best
end
local function getUnanchored(center, range)
    local out = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and not v.Anchored then
            if v.Size.X <= 20 and v.Size.Y <= 20 and v.Size.Z <= 20 then
                local c = char()
                if not c or not v:IsDescendantOf(c) then
                    if (v.Position - center).Magnitude <= range then
                        table.insert(out, v)
                    end
                end
            end
        end
    end
    return out
end
-- UI Red Hub style
local gui = Instance.new("ScreenGui")
gui.Name = "AnthUniversal"
gui.ResetOnSpawn = false
gui.Parent = LP.PlayerGui
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 410)
main.Position = UDim2.new(0.5, -180, 0.5, -205)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
main.BorderSizePixel = 0
main.Parent = gui
local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 16)
mc.Parent = main
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 70, 120)
stroke.Thickness = 1.5
stroke.Parent = main
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 0, 34)
title.Position = UDim2.new(0, 14, 0, 6)
title.BackgroundTransparency = 1
title.Text = "ANTH  UNIVERSAL"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -70, 0, 16)
sub.Position = UDim2.new(0, 14, 0, 30)
sub.BackgroundTransparency = 1
sub.Text = "v1.0  •  admin + fling  •  everyone-side"
sub.TextColor3 = Color3.fromRGB(160, 160, 175)
sub.Font = Enum.Font.Gotham
sub.TextSize = 11
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = main
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -44, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
closeBtn.Text = "—"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Parent = main
local cc = Instance.new("UICorner")
cc.CornerRadius = UDim.new(0, 10)
cc.Parent = closeBtn
local logo = Instance.new("TextButton")
logo.Size = UDim2.new(0, 56, 0, 56)
logo.Position = UDim2.new(0, 12, 0.5, -28)
logo.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
logo.Text = "ANTH"
logo.TextColor3 = Color3.fromRGB(255, 70, 120)
logo.Font = Enum.Font.GothamBold
logo.TextSize = 13
logo.Visible = false
logo.Parent = gui
local lc = Instance.new("UICorner")
lc.CornerRadius = UDim.new(0, 16)
lc.Parent = logo
local ls = Instance.new("UIStroke")
ls.Color = Color3.fromRGB(255, 70, 120)
ls.Thickness = 1.5
ls.Parent = logo
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 18)
status.Position = UDim2.new(0, 10, 1, -58)
status.BackgroundTransparency = 1
status.Text = "Ready. Type a target, tap Fling."
status.TextColor3 = Color3.fromRGB(180, 180, 195)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.Parent = main
local function setStatus(t)
    status.Text = t
    print("[ANTH UNIVERSAL] " .. t)
end
local pages = {}
local tabBtns = {}
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 0, 292)
content.Position = UDim2.new(0, 10, 0, 54)
content.BackgroundTransparency = 1
content.Parent = main
local function makePage(name)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 3
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.Visible = false
    f.Parent = content
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 162, 0, 58)
    grid.CellPadding = UDim2.new(0, 8, 0, 8)
    grid.Parent = f
    pages[name] = f
    return f
end
local homePage = makePage("Home")
local adminPage = makePage("Admin")
local trollPage = makePage("Trolls")
local movePage = makePage("Move")
local visualPage = makePage("Visuals")
local function card(page, label, accent, fn)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    b.Text = ""
    b.Parent = page
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 14)
    c.Parent = b
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 5, 1, -16)
    bar.Position = UDim2.new(0, 8, 0, 8)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.Parent = b
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 3)
    bc.Parent = bar
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -24, 1, -8)
    t.Position = UDim2.new(0, 20, 0, 4)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 13
    t.TextWrapped = true
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = b
    b.MouseButton1Click:Connect(fn)
    return b, t
end
local function toggleCard(page, label, accent, key, fn)
    local b = nil
    local t = nil
    b, t = card(page, label .. ": OFF", accent, function()
        S[key] = not S[key]
        if S[key] then
            t.Text = label .. ": ON"
        else
            t.Text = label .. ": OFF"
        end
        if fn then
            fn(S[key])
        end
    end)
    return b
end
local pink = Color3.fromRGB(255, 70, 120)
local purple = Color3.fromRGB(165, 90, 255)
local blue = Color3.fromRGB(70, 160, 255)
local green = Color3.fromRGB(70, 220, 140)
local orange = Color3.fromRGB(255, 160, 60)
-- Target box on Trolls + Home
local function targetBox(page)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0, 162, 0, 58)
    box.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
    box.PlaceholderText = "Target name..."
    box.Text = ""
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.PlaceholderColor3 = Color3.fromRGB(140, 140, 155)
    box.Font = Enum.Font.Gotham
    box.TextSize = 13
    box.Parent = page
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 14)
    c.Parent = box
    box.FocusLost:Connect(function()
        S.Target = box.Text
        setStatus("Target set: " .. box.Text)
    end)
    return box
end
-- FLING core: classic spin-fling into target, everyone sees it
local function flingPlayer(target)
    if S.Flinging then
        return
    end
    if not target or not target.Character then
        setStatus("No target found. Check the name.")
        return
    end
    local th = target.Character:FindFirstChild("HumanoidRootPart")
    local h = hrp()
    local hu = hum()
    if not th or not h or not hu then
        setStatus("Target has no character right now.")
        return
    end
    S.Flinging = true
    setStatus("Flinging " .. target.DisplayName .. " (@" .. target.Name .. ")")
    local oldPos = h.CFrame
    local spin = Instance.new("BodyAngularVelocity")
    spin.MaxTorque = Vector3.new(0, 999999, 0)
    spin.AngularVelocity = Vector3.new(0, 120, 0)
    spin.Parent = h
    local start = tick()
    while alive() and tick() - start < 1.6 do
        if not target.Character then
            break
        end
        local t2 = target.Character:FindFirstChild("HumanoidRootPart")
        if not t2 then
            break
        end
        h.CFrame = t2.CFrame * CFrame.new(0, 0, 0)
        h.AssemblyLinearVelocity = Vector3.new(0, 60, 0)
        task.wait(0.03)
    end
    spin:Destroy()
    h.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    h.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    h.CFrame = oldPos + Vector3.new(0, 5, 0)
    S.Flinging = false
    setStatus("Fling done: " .. target.DisplayName)
end
local function flingAll()
    task.spawn(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                flingPlayer(p)
                task.wait(0.4)
            end
        end
        setStatus("Fling All done.")
    end)
end
local function physics(mode)
    task.spawn(function()
        local h = hrp()
        if not h then
            return
        end
        local center = h.Position + h.CFrame.LookVector * 25
        local parts = getUnanchored(center, 500)
        setStatus(mode .. ": " .. tostring(#parts) .. " loose parts")
        if mode == "explode" or mode == "nuke" then
            local ex = Instance.new("Explosion")
            ex.Position = center
            ex.BlastRadius = 40
            ex.BlastPressure = 1000000
            ex.Parent = workspace
            for _, v in ipairs(parts) do
                v.AssemblyLinearVelocity = (v.Position - center).Unit * 180 + Vector3.new(0, 120, 0)
            end
            return
        end
        local t0 = tick()
        while alive() and tick() - t0 < 12 do
            for _, v in ipairs(parts) do
                if v.Parent then
                    local dir = center - v.Position
                    if mode == "blackhole" then
                        v.AssemblyLinearVelocity = dir.Unit * math.min(200, dir.Magnitude * 3)
                    elseif mode == "tornado" then
                        local side = Vector3.new(-dir.Z, 0, dir.X)
                        v.AssemblyLinearVelocity = side.Unit * 90 + Vector3.new(0, 70, 0) + dir.Unit * 30
                    elseif mode == "magnet" then
                        local hh = hrp()
                        if hh then
                            v.AssemblyLinearVelocity = (hh.Position - v.Position).Unit * 80
                        end
                    end
                end
            end
            task.wait(0.1)
        end
        setStatus(mode .. " stopped.")
    end)
end
-- HOME
targetBox(homePage)
card(homePage, "Fling Target", pink, function()
    flingPlayer(findPlayer(S.Target))
end)
card(homePage, "Fling Nearest", pink, function()
    flingPlayer(nearestPlayer())
end)
card(homePage, "FLING ALL", pink, flingAll)
card(homePage, "Go To Target", blue, function()
    local p = findPlayer(S.Target)
    local h = hrp()
    if p and p.Character and h then
        local t = p.Character:FindFirstChild("HumanoidRootPart")
        if t then
            h.CFrame = t.CFrame * CFrame.new(0, 0, 4)
            setStatus("Teleported to " .. p.DisplayName)
        end
    else
        setStatus("No target found.")
    end
end)
card(homePage, "Blackhole", purple, function()
    physics("blackhole")
end)
card(homePage, "Tornado", purple, function()
    physics("tornado")
end)
-- TROLLS
targetBox(trollPage)
card(trollPage, "Fling Target", pink, function()
    flingPlayer(findPlayer(S.Target))
end)
card(trollPage, "FLING ALL", pink, flingAll)
card(trollPage, "Fling Nearest", pink, function()
    flingPlayer(nearestPlayer())
end)
card(trollPage, "Nuke / Explode", orange, function()
    physics("nuke")
end)
card(trollPage, "Magnet Parts", purple, function()
    physics("magnet")
end)
card(trollPage, "Blackhole", purple, function()
    physics("blackhole")
end)
card(trollPage, "Tornado", purple, function()
    physics("tornado")
end)
card(trollPage, "Launch Me", orange, function()
    local h = hrp()
    if h then
        h.AssemblyLinearVelocity = Vector3.new(0, 220, 0)
    end
end)
-- ADMIN
local cmdBox = Instance.new("TextBox")
cmdBox.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
cmdBox.PlaceholderText = ";fly  ;speed 50  ;goto name"
cmdBox.Text = ""
cmdBox.TextColor3 = Color3.fromRGB(255, 255, 255)
cmdBox.PlaceholderColor3 = Color3.fromRGB(140, 140, 155)
cmdBox.Font = Enum.Font.Gotham
cmdBox.TextSize = 12
cmdBox.Parent = adminPage
local cmdc = Instance.new("UICorner")
cmdc.CornerRadius = UDim.new(0, 14)
cmdc.Parent = cmdBox
local runCommand = nil
card(adminPage, "RUN Command", green, function()
    if runCommand then
        runCommand(cmdBox.Text)
    end
end)
card(adminPage, "Invisible", blue, function()
    local c = char()
    if c then
        for _, v in ipairs(c:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Transparency = 1
            end
        end
        setStatus("Invisible ON (others see you gone)")
    end
end)
card(adminPage, "Visible", blue, function()
    local c = char()
    if c then
        for _, v in ipairs(c:GetDescendants()) do
            if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
                v.Transparency = 0
            end
        end
        setStatus("Visible again")
    end
end)
card(adminPage, "Big", purple, function()
    local hu = hum()
    if hu then
        pcall(function()
            hu.BodyHeightScale.Value = 2
            hu.BodyWidthScale.Value = 2
            hu.BodyDepthScale.Value = 2
            hu.HeadScale.Value = 2
        end)
    end
end)
card(adminPage, "Tiny", purple, function()
    local hu = hum()
    if hu then
        pcall(function()
            hu.BodyHeightScale.Value = 0.5
            hu.BodyWidthScale.Value = 0.5
            hu.BodyDepthScale.Value = 0.5
            hu.HeadScale.Value = 0.5
        end)
    end
end)
card(adminPage, "Normal Size", purple, function()
    local hu = hum()
    if hu then
        pcall(function()
            hu.BodyHeightScale.Value = 1
            hu.BodyWidthScale.Value = 1
            hu.BodyDepthScale.Value = 1
            hu.HeadScale.Value = 1
        end)
    end
end)
card(adminPage, "Headless", pink, function()
    local c = char()
    if c then
        local head = c:FindFirstChild("Head")
        if head then
            head.Transparency = 1
            local face = head:FindFirstChildOfClass("Decal")
            if face then
                face.Transparency = 1
            end
        end
        setStatus("Headless")
    end
end)
card(adminPage, "Reset", orange, function()
    local hu = hum()
    if hu then
        hu.Health = 0
    end
end)
card(adminPage, "Rejoin", orange, function()
    TeleportService:Teleport(game.PlaceId, LP)
end)
card(adminPage, "Sit", blue, function()
    local hu = hum()
    if hu then
        hu.Sit = true
    end
end)
-- MOVE
toggleCard(movePage, "Fly", blue, "Fly", function(on)
    setStatus("Fly " .. tostring(on) .. " - joystick / WASD + jump")
end)
toggleCard(movePage, "Noclip", blue, "Noclip")
toggleCard(movePage, "Inf Jump", blue, "InfJump")
card(movePage, "Speed 50", green, function()
    S.Speed = 50
    setStatus("Speed 50 (flag risk in some games)")
end)
card(movePage, "Speed 16", green, function()
    S.Speed = 16
    setStatus("Speed normal")
end)
card(movePage, "Jump 100", green, function()
    S.Jump = 100
end)
card(movePage, "Jump 50", green, function()
    S.Jump = 50
end)
-- VISUALS (only you see these)
toggleCard(visualPage, "Player ESP", purple, "ESP")
card(visualPage, "Fullbright", orange, function()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    setStatus("Fullbright (only you see it)")
end)
card(visualPage, "Sunset", orange, function()
    Lighting.ClockTime = 18
    Lighting.Brightness = 1.5
    setStatus("Sunset (only you see it)")
end)
card(visualPage, "Night", blue, function()
    Lighting.ClockTime = 0
    setStatus("Night (only you see it)")
end)
card(visualPage, "Day", blue, function()
    Lighting.ClockTime = 12
    Lighting.Brightness = 1
end)
-- Bottom tab bar like Red Hub
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 38)
tabBar.Position = UDim2.new(0, 10, 1, -46)
tabBar.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
tabBar.BorderSizePixel = 0
tabBar.Parent = main
local tbc = Instance.new("UICorner")
tbc.CornerRadius = UDim.new(0, 14)
tbc.Parent = tabBar
local tabNames = {"Home", "Admin", "Trolls", "Move", "Visuals"}
local tabAccents = {pink, green, pink, blue, purple}
local function showPage(name)
    for n, p in pairs(pages) do
        p.Visible = n == name
    end
    for i, b in ipairs(tabBtns) do
        if tabNames[i] == name then
            b.TextColor3 = tabAccents[i]
        else
            b.TextColor3 = Color3.fromRGB(170, 170, 185)
        end
    end
end
for i, name in ipairs(tabNames) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.2, 0, 1, 0)
    b.Position = UDim2.new((i - 1) * 0.2, 0, 0, 0)
    b.BackgroundTransparency = 1
    b.Text = name
    b.TextColor3 = Color3.fromRGB(170, 170, 185)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Parent = tabBar
    tabBtns[i] = b
    b.MouseButton1Click:Connect(function()
        showPage(name)
    end)
end
showPage("Home")
-- Drag main + logo
local function makeDraggable(frame, handle)
    local dragging = false
    local startPos = nil
    local framePos = nil
    local moved = 0
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            moved = 0
            startPos = input.Position
            framePos = frame.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - startPos
            moved = math.max(moved, math.abs(delta.X) + math.abs(delta.Y))
            local cam = workspace.CurrentCamera
            local vp = cam.ViewportSize
            local nx = math.clamp(framePos.X.Offset + delta.X, -frame.AbsoluteSize.X + 60, vp.X - 60)
            local ny = math.clamp(framePos.Y.Offset + delta.Y, 0, vp.Y - 50)
            frame.Position = UDim2.new(framePos.X.Scale, nx, framePos.Y.Scale, ny)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    return function()
        return moved
    end
end
makeDraggable(main, title)
local logoMoved = makeDraggable(logo, logo)
closeBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    logo.Visible = true
end)
logo.MouseButton1Click:Connect(function()
    if logoMoved() < 8 then
        main.Visible = true
        logo.Visible = false
    end
end)
-- Commands
runCommand = function(text)
    local t = string.gsub(text or "", "^[;!/?.:]", "")
    local parts = {}
    for w in string.gmatch(t, "%S+") do
        table.insert(parts, w)
    end
    local cmd = string.lower(parts[1] or "")
    local arg = parts[2] or ""
    if cmd == "fling" then
        if string.lower(arg) == "all" then
            flingAll()
        elseif arg ~= "" then
            flingPlayer(findPlayer(arg))
        else
            flingPlayer(nearestPlayer())
        end
    elseif cmd == "goto" or cmd == "to" then
        local p = findPlayer(arg)
        local h = hrp()
        if p and p.Character and h then
            local th = p.Character:FindFirstChild("HumanoidRootPart")
            if th then
                h.CFrame = th.CFrame * CFrame.new(0, 0, 4)
            end
        end
    elseif cmd == "fly" then
        S.Fly = true
        setStatus("Fly ON")
    elseif cmd == "unfly" then
        S.Fly = false
    elseif cmd == "speed" then
        S.Speed = tonumber(arg) or 16
        setStatus("Speed " .. tostring(S.Speed))
    elseif cmd == "jump" then
        S.Jump = tonumber(arg) or 50
    elseif cmd == "noclip" then
        S.Noclip = true
    elseif cmd == "clip" then
        S.Noclip = false
    elseif cmd == "blackhole" then
        physics("blackhole")
    elseif cmd == "tornado" then
        physics("tornado")
    elseif cmd == "nuke" or cmd == "explode" then
        physics("nuke")
    elseif cmd == "rejoin" then
        TeleportService:Teleport(game.PlaceId, LP)
    elseif cmd == "reset" then
        local hu = hum()
        if hu then
            hu.Health = 0
        end
    elseif cmd == "ping" then
        setStatus("ANTH UNIVERSAL v1.0 working")
    else
        setStatus("Commands: ;fling name/all ;goto name ;fly ;speed 50 ;noclip ;blackhole ;tornado ;nuke ;ping")
    end
end
LP.Chatted:Connect(function(msg)
    if string.sub(msg, 1, 1) == ";" then
        runCommand(msg)
    end
end)
-- Loops: fly / noclip / speed / esp / infjump
RunService.RenderStepped:Connect(function()
    if not alive() then
        return
    end
    local hu = hum()
    local h = hrp()
    if hu then
        hu.WalkSpeed = S.Speed
        hu.JumpPower = S.Jump
    end
    if S.Noclip and char() then
        for _, v in ipairs(char():GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
    if S.Fly and h and hu then
        local cam = workspace.CurrentCamera
        local move = hu.MoveDirection
        local vel = move * 60
        if UIS:IsKeyDown(Enum.KeyCode.Space) then
            vel = vel + Vector3.new(0, 40, 0)
        end
        h.AssemblyLinearVelocity = vel
    end
end)
UIS.JumpRequest:Connect(function()
    if S.InfJump then
        local hu = hum()
        if hu then
            hu:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)
task.spawn(function()
    while alive() do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP and p.Character then
                local hl = p.Character:FindFirstChild("AnthESP")
                if S.ESP and not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "AnthESP"
                    hl.FillColor = pink
                    hl.FillTransparency = 0.6
                    hl.Parent = p.Character
                elseif not S.ESP and hl then
                    hl:Destroy()
                end
            end
        end
        task.wait(1)
    end
end)
setStatus("ANTH UNIVERSAL v1.0 loaded. ;ping to test.")
print("[ANTH UNIVERSAL] v1.0 loaded")
