-- ANTH GIFTSPLOSION v2.2 - helper, material ESP/collect, fly/speed. Daily gift cap is server-side.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local LP = Players.LocalPlayer
local RunId = tostring(math.random(100000, 999999)) .. tostring(tick())
getgenv().ANTH_GIFT_RUN = RunId
local function alive()
    return getgenv().ANTH_GIFT_RUN == RunId
end
for _, v in ipairs(LP.PlayerGui:GetChildren()) do
    if v.Name == "AnthGift" then
        v:Destroy()
    end
end
local S = {}
S.Fly = false
S.Noclip = false
S.ESP = false
S.AutoCollect = false
S.AntiAFK = false
S.Speed = 16
S.Jump = 50
S.SpeedOn = false
S.FlyUp = false
S.FlyDown = false
S.PlayerESP = false
S.InfJump = false
S.AutoPrompt = false
S.FlySpeed = 60
S.AutoQuest = false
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
local keywords = {"gift", "wrap", "ribbon", "topper", "decor", "material", "chute", "shipping", "supply", "craft", "bin", "bow"}
local function isMaterial(obj)
    local n = string.lower(obj.Name)
    for _, k in ipairs(keywords) do
        if string.find(n, k, 1, true) then
            return true
        end
    end
    return false
end
local scanCache = {}
local scanTime = 0
local function scanMaterials(force)
    if not force and tick() - scanTime < 4 then
        return scanCache
    end
    local out = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Size.Magnitude < 60 and isMaterial(v) then
            local c = char()
            if not c or not v:IsDescendantOf(c) then
                table.insert(out, v)
            end
        end
    end
    scanCache = out
    scanTime = tick()
    return out
end
local function nearest(list)
    local h = hrp()
    if not h then
        return nil
    end
    local best = nil
    local bd = 999999
    for _, v in ipairs(list) do
        if v.Parent then
        local d = (v.Position - h.Position).Magnitude
        if d < bd then
            bd = d
            best = v
        end
        end
    end
    return best, bd
end
local function findByWords(words)
    local list = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Size.Magnitude < 80 then
            local n = string.lower(v.Name)
            for _, w in ipairs(words) do
                if string.find(n, w, 1, true) then
                    table.insert(list, v)
                    break
                end
            end
        end
    end
    return nearest(list)
end
-- UI
local cam = workspace.CurrentCamera
local vp = cam.ViewportSize
local W = math.min(262, vp.X - 16)
local H = math.min(322, vp.Y - 16)
local gui = Instance.new("ScreenGui")
gui.Name = "AnthGift"
gui.ResetOnSpawn = false
gui.Parent = LP.PlayerGui
local main = Instance.new("Frame")
main.Size = UDim2.new(0, W, 0, H)
main.Position = UDim2.new(0, math.floor((vp.X - W) / 2), 0, math.floor((vp.Y - H) / 2))
main.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
main.BorderSizePixel = 0
main.Parent = gui
local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0, 4)
mc.Parent = main
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(220, 20, 60)
stroke.Thickness = 1.5
stroke.Parent = main
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -70, 0, 34)
title.Position = UDim2.new(0, 14, 0, 6)
title.BackgroundTransparency = 1
title.Text = "ANTH  GIFTSPLOSION"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -70, 0, 16)
sub.Position = UDim2.new(0, 14, 0, 30)
sub.BackgroundTransparency = 1
sub.Text = "v2.2  •  Dec 17-31  •  open Dec 21 / 26 / 31"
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
cc.CornerRadius = UDim.new(0, 3)
cc.Parent = closeBtn
local logo = Instance.new("TextButton")
logo.Size = UDim2.new(0, 46, 0, 46)
logo.Position = UDim2.new(0, 12, 0, math.floor(vp.Y / 2))
logo.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
logo.Text = "GIFT"
logo.TextColor3 = Color3.fromRGB(220, 20, 60)
logo.Font = Enum.Font.GothamBold
logo.TextSize = 13
logo.Visible = false
logo.Parent = gui
local lc = Instance.new("UICorner")
lc.CornerRadius = UDim.new(0, 4)
lc.Parent = logo
local ls = Instance.new("UIStroke")
ls.Color = Color3.fromRGB(220, 20, 60)
ls.Thickness = 1.5
ls.Parent = logo
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 30)
status.Position = UDim2.new(0, 10, 1, -76)
status.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
status.Text = "Ready. Tap SCAN first."
status.TextColor3 = Color3.fromRGB(180, 180, 195)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextWrapped = true
status.Parent = main
local stc = Instance.new("UICorner")
stc.CornerRadius = UDim.new(0, 3)
stc.Parent = status
local function setStatus(t)
    status.Text = t
    print("[ANTH GIFT] " .. t)
end
local pages = {}
local tabBtns = {}
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 0, H - 140)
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
    grid.CellSize = UDim2.new(0, math.floor((W - 28) / 2), 0, 42)
    grid.CellPadding = UDim2.new(0, 8, 0, 8)
    grid.Parent = f
    pages[name] = f
    return f
end
local homePage = makePage("Home")
local movePage = makePage("Move")
local visualPage = makePage("Visuals")
local stylePage = makePage("Style")
local function card(page, label, accent, fn)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = Color3.fromRGB(38, 38, 38)
    b.Text = ""
    b.Parent = page
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 4)
    c.Parent = b
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 5, 1, -16)
    bar.Position = UDim2.new(0, 8, 0, 8)
    bar.BackgroundColor3 = accent
    bar.BorderSizePixel = 0
    bar.Parent = b
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 1)
    bc.Parent = bar
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -24, 1, -8)
    t.Position = UDim2.new(0, 20, 0, 4)
    t.BackgroundTransparency = 1
    t.Text = label
    t.TextColor3 = Color3.fromRGB(255, 255, 255)
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12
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
local function goTo(part, label)
    local h = hrp()
    if part and h then
        h.CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0))
        setStatus("Teleported: " .. label .. " (" .. part.Name .. ")")
    else
        setStatus("Not found: " .. label .. " - name may differ, tap SCAN")
    end
end
local function touchPrompts(part)
    if not part then
        return
    end
    for _, v in ipairs(part:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            pcall(function()
                fireproximityprompt(v)
            end)
        end
    end
    local p = part:FindFirstChildOfClass("ProximityPrompt")
    if p then
        pcall(function()
            fireproximityprompt(p)
        end)
    end
end
card(homePage, "SCAN Materials", green, function()
    local list = scanMaterials(true)
    local near, d = nearest(list)
    if near then
        setStatus("Found " .. tostring(#list) .. " gift/material parts. Nearest: " .. near.Name .. " " .. tostring(math.floor(d)) .. " studs")
    else
        setStatus("Found 0 - internals guessed by name, screenshot names for me")
    end
end)
card(homePage, "Go Nearest Material", pink, function()
    goTo(nearest(scanMaterials()), "nearest material")
end)
local visited = {}
toggleCard(homePage, "Auto Collect", pink, "AutoCollect", function(on)
    if on then
        task.spawn(function()
            while alive() and S.AutoCollect do
                local fresh = {}
                for _, v in ipairs(scanMaterials()) do
                    if not visited[v] or tick() - visited[v] > 25 then
                        table.insert(fresh, v)
                    end
                end
                local part = nearest(fresh)
                if part and hrp() then
                    visited[part] = tick()
                    goTo(part, "collecting")
                    task.wait(0.4)
                    touchPrompts(part)
                    task.wait(1.2)
                else
                    task.wait(2)
                end
            end
        end)
    end
end)
toggleCard(homePage, "Material ESP", purple, "ESP")
card(homePage, "Go To HQ / Gift", blue, function()
    goTo(findByWords({"hq", "headquarters", "mystery", "pickup"}), "HQ")
end)
card(homePage, "Go Shipping Chute", blue, function()
    goTo(findByWords({"chute", "shipping", "ship", "send"}), "chute")
end)
card(homePage, "Go Gift Stack", orange, function()
    goTo(findByWords({"stack", "pile", "claim", "reward"}), "gift stack")
end)
toggleCard(homePage, "Anti-AFK", green, "AntiAFK")


-- AUTO QUEST from Anth screenshots: Supply Bin Materials Take, Collect Supplies, Wrap Gift crafting area
local function allPrompts()
    local out = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and v.Parent and v.Parent:IsA("BasePart") then
            table.insert(out, v)
        end
    end
    return out
end
local function promptText(v)
    return string.lower(tostring(v.ObjectText) .. " " .. tostring(v.ActionText) .. " " .. v.Name .. " " .. v.Parent.Name)
end
local function findPrompt(words)
    local list = {}
    for _, v in ipairs(allPrompts()) do
        local t = promptText(v)
        for _, w in ipairs(words) do
            if string.find(t, w, 1, true) then
                table.insert(list, v.Parent)
                break
            end
        end
    end
    local part = nearest(list)
    if part then
        for _, v in ipairs(allPrompts()) do
            if v.Parent == part then
                return v
            end
        end
    end
    return nil
end
local function holdPrompt(v)
    if not v or not v.Parent then
        return false
    end
    local h = hrp()
    if h then
        h.CFrame = CFrame.new(v.Parent.Position + Vector3.new(0, 3, 4))
    end
    task.wait(0.4)
    pcall(function()
        v:InputHoldBegin()
    end)
    task.wait(math.max(v.HoldDuration, 0.3) + 0.4)
    pcall(function()
        v:InputHoldEnd()
    end)
    pcall(function()
        fireproximityprompt(v)
    end)
    task.wait(0.6)
    return true
end
local function questText()
    local out = ""
    for _, v in ipairs(LP.PlayerGui:GetDescendants()) do
        if v:IsA("TextLabel") and v.Visible and not v:IsDescendantOf(gui) then
            out = out .. " " .. string.lower(v.Text)
        end
    end
    return out
end
local function clickGui(words)
    for _, v in ipairs(LP.PlayerGui:GetDescendants()) do
        if (v:IsA("TextButton") or v:IsA("ImageButton")) and v.Visible and not v:IsDescendantOf(gui) then
            local label = ""
            if v:IsA("TextButton") then
                label = v.Text
            end
            local t = string.lower(v.Name .. " " .. label)
            for _, w in ipairs(words) do
                if string.find(t, w, 1, true) then
                    pcall(function()
                        firesignal(v.MouseButton1Click)
                    end)
                    pcall(function()
                        v:Activate()
                    end)
                    setStatus("Clicked: " .. v.Name)
                    return true
                end
            end
        end
    end
    return false
end
toggleCard(homePage, "AUTO QUEST", pink, "AutoQuest", function(on)
    if on then
        task.spawn(function()
            while alive() and S.AutoQuest do
                local q = questText()
                if string.find(q, "collect supplies", 1, true) or string.find(q, "ribbon", 1, true) then
                    setStatus("Quest: taking materials at Supply Bin")
                    local v = findPrompt({"materials", "supply", "take"})
                    if v then
                        holdPrompt(v)
                    else
                        setStatus("No Materials Take prompt found")
                        task.wait(2)
                    end
                elseif string.find(q, "crafting", 1, true) or string.find(q, "wrap gift", 1, true) then
                    setStatus("Quest: go crafting / wrap")
                    local v = findPrompt({"craft", "wrap", "gift"})
                    if v then
                        holdPrompt(v)
                    end
                    task.wait(1)
                    clickGui({"confirm", "done", "wrap", "next", "ship", "send"})
                elseif string.find(q, "ship", 1, true) or string.find(q, "send", 1, true) then
                    setStatus("Quest: shipping gift")
                    local v = findPrompt({"chute", "ship", "send"})
                    if v then
                        holdPrompt(v)
                    end
                    clickGui({"confirm", "ship", "send", "done"})
                else
                    setStatus("Quest: taking materials / checking")
                    local v = findPrompt({"materials", "take"})
                    if v then
                        holdPrompt(v)
                    end
                    clickGui({"claim", "confirm", "done"})
                end
                task.wait(1.5)
            end
        end)
    end
end)
card(homePage, "Take Materials Now", green, function()
    local v = findPrompt({"materials", "supply", "take"})
    if v then
        setStatus("Taking materials...")
        task.spawn(function()
            holdPrompt(v)
            setStatus("Took materials (check Collect Supplies list)")
        end)
    else
        setStatus("No Materials Take prompt - go near Supply Bin")
    end
end)
card(homePage, "Go Crafting Area", blue, function()
    local v = findPrompt({"craft", "wrap"})
    if v then
        goTo(v.Parent, "crafting")
    else
        goTo(findByWords({"craft", "wrap", "table"}), "crafting")
    end
end)

-- EXTRA FEATURES v2.2
local TweenService = game:GetService("TweenService")
card(homePage, "Walk To Nearest", green, function()
    local part = nearest(scanMaterials())
    local hu = hum()
    if part and hu then
        hu:MoveTo(part.Position)
        setStatus("Walking to " .. part.Name)
    else
        setStatus("No material found - SCAN first")
    end
end)
card(homePage, "Tween To Nearest", purple, function()
    local part = nearest(scanMaterials())
    local h = hrp()
    if part and h then
        local tw = TweenService:Create(h, TweenInfo.new(1.2, Enum.EasingStyle.Linear), {CFrame = CFrame.new(part.Position + Vector3.new(0, 4, 0))})
        tw:Play()
        setStatus("Tweening to " .. part.Name)
    end
end)
card(homePage, "Go Nearest Prompt", orange, function()
    local list = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and v.Parent and v.Parent:IsA("BasePart") then
            table.insert(list, v.Parent)
        end
    end
    goTo(nearest(list), "nearest prompt")
end)
toggleCard(homePage, "Auto Prompt", orange, "AutoPrompt", function(on)
    if on then
        task.spawn(function()
            local promptCache = {}
            local promptTime = 0
            while alive() and S.AutoPrompt do
                if tick() - promptTime > 5 then
                    promptCache = {}
                    for _, v in ipairs(workspace:GetDescendants()) do
                        if v:IsA("ProximityPrompt") and v.Parent and v.Parent:IsA("BasePart") then
                            table.insert(promptCache, v)
                        end
                    end
                    promptTime = tick()
                end
                local h = hrp()
                if h then
                    for _, v in ipairs(promptCache) do
                        if v.Parent and (v.Parent.Position - h.Position).Magnitude < 14 then
                            pcall(function()
                                fireproximityprompt(v)
                            end)
                        end
                    end
                end
                task.wait(1)
            end
        end)
    end
end)
card(homePage, "Count Prompts", blue, function()
    local n = 0
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") then
            n = n + 1
        end
    end
    setStatus(tostring(n) .. " prompts in map, " .. tostring(#scanMaterials(true)) .. " material parts")
end)
card(homePage, "Go Nearest Player", blue, function()
    local h = hrp()
    local best = nil
    local bd = 999999
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") and h then
            local d = (pl.Character.HumanoidRootPart.Position - h.Position).Magnitude
            if d < bd then
                bd = d
                best = pl
            end
        end
    end
    if best and h then
        h.CFrame = best.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4)
        setStatus("Teleported to " .. best.DisplayName)
    else
        setStatus("No other player found")
    end
end)
card(homePage, "Reset Character", pink, function()
    local hu = hum()
    if hu then
        hu.Health = 0
    end
end)

-- MOVE
local upBtn = Instance.new("TextButton")
upBtn.Size = UDim2.new(0, 54, 0, 54)
upBtn.Position = UDim2.new(1, -70, 1, -180)
upBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
upBtn.Text = "UP"
upBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
upBtn.Font = Enum.Font.GothamBold
upBtn.Visible = false
upBtn.Parent = gui
local dnBtn = Instance.new("TextButton")
dnBtn.Size = UDim2.new(0, 54, 0, 54)
dnBtn.Position = UDim2.new(1, -70, 1, -116)
dnBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 38)
dnBtn.Text = "DN"
dnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
dnBtn.Font = Enum.Font.GothamBold
dnBtn.Visible = false
dnBtn.Parent = gui
upBtn.InputBegan:Connect(function()
    S.FlyUp = true
end)
upBtn.InputEnded:Connect(function()
    S.FlyUp = false
end)
dnBtn.InputBegan:Connect(function()
    S.FlyDown = true
end)
dnBtn.InputEnded:Connect(function()
    S.FlyDown = false
end)
local savedCollide = {}
local function setNoclip(on)
    local c = char()
    if not c then
        return
    end
    if on then
        savedCollide = {}
        for _, v in ipairs(c:GetDescendants()) do
            if v:IsA("BasePart") then
                savedCollide[v] = v.CanCollide
                v.CanCollide = false
            end
        end
    else
        for v, val in pairs(savedCollide) do
            if v.Parent then
                v.CanCollide = val
            end
        end
        savedCollide = {}
    end
end
toggleCard(movePage, "Fly", blue, "Fly", function(on)
    upBtn.Visible = on
    dnBtn.Visible = on
    setStatus("Fly " .. tostring(on) .. " - joystick + UP/DN")
end)
toggleCard(movePage, "Noclip", blue, "Noclip", function(on)
    setNoclip(on)
end)
card(movePage, "Speed 50", green, function()
    S.Speed = 50
    S.SpeedOn = true
    setStatus("Speed 50")
end)
card(movePage, "Speed Normal", green, function()
    S.Speed = 16
    S.SpeedOn = false
    local hu = hum()
    if hu then
        hu.WalkSpeed = 16
        hu.JumpPower = 50
    end
end)
card(movePage, "Jump 100", green, function()
    S.Jump = 100
    S.SpeedOn = true
end)
card(movePage, "Center UI", orange, function()
    local v2 = workspace.CurrentCamera.ViewportSize
    main.Position = UDim2.new(0, math.floor((v2.X - W) / 2), 0, math.floor((v2.Y - H) / 2))
end)

toggleCard(movePage, "Infinite Jump", purple, "InfJump")
card(movePage, "Speed 32", green, function()
    S.Speed = 32
    S.SpeedOn = true
    setStatus("Speed 32")
end)
card(movePage, "Speed 80", pink, function()
    S.Speed = 80
    S.SpeedOn = true
    setStatus("Speed 80 - flag risk")
end)
card(movePage, "Fly Speed 30", blue, function()
    S.FlySpeed = 30
    setStatus("Fly speed 30")
end)
card(movePage, "Fly Speed 100", blue, function()
    S.FlySpeed = 100
    setStatus("Fly speed 100")
end)
card(movePage, "Sit / Stand", orange, function()
    local hu = hum()
    if hu then
        hu.Sit = not hu.Sit
    end
end)

-- VISUALS
card(visualPage, "Fullbright", orange, function()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    setStatus("Fullbright (only you see it)")
end)
card(visualPage, "Day", blue, function()
    Lighting.ClockTime = 12
    Lighting.Brightness = 1
end)
card(visualPage, "Night", purple, function()
    Lighting.ClockTime = 0
end)

toggleCard(visualPage, "Player ESP", pink, "PlayerESP")
card(visualPage, "FOV 90", blue, function()
    workspace.CurrentCamera.FieldOfView = 90
end)
card(visualPage, "FOV 120", blue, function()
    workspace.CurrentCamera.FieldOfView = 120
end)
card(visualPage, "FOV Normal", green, function()
    workspace.CurrentCamera.FieldOfView = 70
end)
card(visualPage, "Sunset", orange, function()
    Lighting.ClockTime = 17.5
    Lighting.Brightness = 1.5
end)
-- STYLE: themes + fonts apply to whole UI
local themes = {}
themes.Crimson = Color3.fromRGB(220, 20, 60)
themes.Pink = Color3.fromRGB(255, 70, 160)
themes.Purple = Color3.fromRGB(165, 90, 255)
themes.Blue = Color3.fromRGB(50, 150, 255)
themes.Green = Color3.fromRGB(40, 220, 140)
themes.Gold = Color3.fromRGB(255, 190, 40)
local function applyTheme(color, name)
    for _, v in ipairs(gui:GetDescendants()) do
        if v:IsA("UIStroke") then
            v.Color = color
        end
        if v:IsA("Frame") and v.Size.X.Offset == 5 then
            v.BackgroundColor3 = color
        end
    end
    logo.TextColor3 = color
    setStatus("Theme: " .. name)
end
local themeOrder = {"Crimson", "Pink", "Purple", "Blue", "Green", "Gold"}
for _, name in ipairs(themeOrder) do
    local color = themes[name]
    card(stylePage, name, color, function()
        applyTheme(color, name)
    end)
end
local function safeFont(name)
    local ok, val = pcall(function()
        return Enum.Font[name]
    end)
    if ok and val then
        return val
    end
    return Enum.Font.GothamBold
end
local fonts = {}
fonts.Classy = safeFont("Merriweather")
fonts.Modern = safeFont("GothamBold")
fonts.Sharp = safeFont("Oswald")
fonts.Mono = safeFont("RobotoMono")
fonts.Fun = safeFont("FredokaOne")
local fontOrder = {"Classy", "Modern", "Sharp", "Mono", "Fun"}
for _, name in ipairs(fontOrder) do
    card(stylePage, name .. " Text", purple, function()
        for _, v in ipairs(gui:GetDescendants()) do
            if v:IsA("TextLabel") or v:IsA("TextButton") then
                pcall(function()
                    v.Font = fonts[name]
                end)
            end
        end
        setStatus("Text style: " .. name)
    end)
end
card(stylePage, "Crimson + Classy", themes.Crimson, function()
    applyTheme(themes.Crimson, "Crimson")
    for _, v in ipairs(gui:GetDescendants()) do
        if v:IsA("TextLabel") or v:IsA("TextButton") then
            pcall(function()
                v.Font = fonts.Classy
            end)
        end
    end
end)

-- Tabs
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 38)
tabBar.Position = UDim2.new(0, 10, 1, -46)
tabBar.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
tabBar.BorderSizePixel = 0
tabBar.Parent = main
local tbc = Instance.new("UICorner")
tbc.CornerRadius = UDim.new(0, 4)
tbc.Parent = tabBar
local tabNames = {"Home", "Move", "Visuals", "Style"}
local tabAccents = {pink, blue, purple, orange}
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
    b.Size = UDim2.new(1 / 4, 0, 1, 0)
    b.Position = UDim2.new((i - 1) / 4, 0, 0, 0)
    b.BackgroundTransparency = 1
    b.Text = name
    b.TextColor3 = Color3.fromRGB(170, 170, 185)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Parent = tabBar
    tabBtns[i] = b
    b.MouseButton1Click:Connect(function()
        showPage(name)
    end)
end
showPage("Home")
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
            framePos = frame.AbsolutePosition
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - startPos
            moved = math.max(moved, math.abs(delta.X) + math.abs(delta.Y))
            local v2 = workspace.CurrentCamera.ViewportSize
            local nx = math.clamp(framePos.X + delta.X, 0, v2.X - frame.AbsoluteSize.X)
            local ny = math.clamp(framePos.Y + delta.Y, 0, v2.Y - frame.AbsoluteSize.Y)
            frame.Position = UDim2.new(0, nx, 0, ny)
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
local dragHandle = Instance.new("TextButton")
dragHandle.Size = UDim2.new(1, -56, 0, 50)
dragHandle.Position = UDim2.new(0, 0, 0, 0)
dragHandle.BackgroundTransparency = 1
dragHandle.Text = ""
dragHandle.Parent = main
makeDraggable(main, dragHandle)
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
RunService.RenderStepped:Connect(function()
    if not alive() then
        return
    end
    local hu = hum()
    local h = hrp()
    if hu and S.SpeedOn then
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
        local vel = hu.MoveDirection * S.FlySpeed
        if S.FlyUp or UIS:IsKeyDown(Enum.KeyCode.Space) then
            vel = vel + Vector3.new(0, 40, 0)
        end
        if S.FlyDown then
            vel = vel + Vector3.new(0, -40, 0)
        end
        h.AssemblyLinearVelocity = vel
    end
end)
local espMade = {}
task.spawn(function()
    while alive() do
        if S.ESP then
            for _, v in ipairs(scanMaterials()) do
                if v.Parent and not v:FindFirstChild("AnthGiftESP") then
                    local hl = Instance.new("Highlight")
                    hl.Name = "AnthGiftESP"
                    hl.FillColor = pink
                    hl.FillTransparency = 0.5
                    hl.Parent = v
                    table.insert(espMade, hl)
                end
            end
        elseif #espMade > 0 then
            for _, hl in ipairs(espMade) do
                if hl.Parent then
                    hl:Destroy()
                end
            end
            espMade = {}
        end
        if S.AntiAFK then
            pcall(function()
                game:GetService("VirtualUser"):CaptureController()
                game:GetService("VirtualUser"):ClickButton2(Vector2.new())
            end)
        end
        task.wait(3)
    end
end)
LP.CharacterAdded:Connect(function()
    if not alive() then
        return
    end
    savedCollide = {}
    task.wait(0.5)
    if S.Noclip then
        setNoclip(true)
    end
    if S.Fly then
        upBtn.Visible = true
        dnBtn.Visible = true
    end
end)

UIS.JumpRequest:Connect(function()
    if alive() and S.InfJump then
        local hu = hum()
        if hu then
            hu:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)
local playerEspMade = {}
task.spawn(function()
    while alive() do
        if S.PlayerESP then
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LP and pl.Character and not pl.Character:FindFirstChild("AnthGiftPlayerESP") then
                    local hl = Instance.new("Highlight")
                    hl.Name = "AnthGiftPlayerESP"
                    hl.FillColor = Color3.fromRGB(220, 20, 60)
                    hl.FillTransparency = 0.6
                    hl.Parent = pl.Character
                    table.insert(playerEspMade, hl)
                end
            end
        elseif #playerEspMade > 0 then
            for _, hl in ipairs(playerEspMade) do
                if hl.Parent then
                    hl:Destroy()
                end
            end
            playerEspMade = {}
        end
        task.wait(2)
    end
end)
setStatus("ANTH GIFTSPLOSION v2.2 loaded. Tap SCAN first.")
print("[ANTH GIFT] v2.2 loaded")
