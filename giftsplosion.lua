-- ANTH GIFTSPLOSION v4.1 - auto quest, clean UI. Daily gift cap is server-side.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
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
local S = {AutoQuest=false, AutoCollect=false, ESP=false, PlayerESP=false, Fly=false, Noclip=false, InfJump=false, AntiAFK=false, AutoPrompt=false, PromptESP=false, FPSBoost=false, StageLog=true, SpeedOn=false, Speed=16, Jump=50, FlySpeed=60, FlyUp=false, FlyDown=false}
local accent = Color3.fromRGB(220, 20, 60)
local function char()
    return LP.Character
end
local function hum()
    local c = char()
    if c then
        return c:FindFirstChildOfClass("Humanoid")
    end
end
local function hrp()
    local c = char()
    if c then
        return c:FindFirstChild("HumanoidRootPart")
    end
end
local keywords = {"gift","wrap","ribbon","topper","decor","material","chute","shipping","supply","craft","bin","bow"}
local scanCache = {}
local scanTime = 0
local function scanMaterials(force)
    if not force and tick() - scanTime < 4 then
        return scanCache
    end
    local out = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v.Size.Magnitude < 60 then
            local n = string.lower(v.Name)
            for _, k in ipairs(keywords) do
                if string.find(n, k, 1, true) then
                    if not char() or not v:IsDescendantOf(char()) then
                        table.insert(out, v)
                    end
                    break
                end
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
        return nil, 0
    end
    local best, bd = nil, 999999
    for _, v in ipairs(list) do
        if v.Parent then
            local d = (v.Position - h.Position).Magnitude
            if d < bd then
                bd, best = d, v
            end
        end
    end
    return best, bd
end
local function allPrompts()
    local out = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ProximityPrompt") and v.Parent and v.Parent:IsA("BasePart") then
            table.insert(out, v)
        end
    end
    return out
end
local function findPrompt(words)
    local parts = {}
    for _, v in ipairs(allPrompts()) do
        local t = string.lower(tostring(v.ObjectText) .. " " .. tostring(v.ActionText) .. " " .. v.Name .. " " .. v.Parent.Name)
        for _, w in ipairs(words) do
            if string.find(t, w, 1, true) then
                table.insert(parts, v.Parent)
                break
            end
        end
    end
    local part = nearest(parts)
    if part then
        for _, v in ipairs(allPrompts()) do
            if v.Parent == part then
                return v
            end
        end
    end
end
-- UI
local vp = workspace.CurrentCamera.ViewportSize
local W = math.min(278, vp.X - 16)
local H = math.min(348, vp.Y - 16)
local gui = Instance.new("ScreenGui")
gui.Name = "AnthGift"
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
main.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 6)
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(52, 52, 58)
stroke.Thickness = 1
stroke.Parent = main
local accentBar = Instance.new("Frame")
accentBar.Size = UDim2.new(1, 0, 0, 3)
accentBar.BackgroundColor3 = accent
accentBar.BorderSizePixel = 0
accentBar.Parent = main
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -52, 0, 22)
title.Position = UDim2.new(0, 14, 0, 10)
title.BackgroundTransparency = 1
title.Text = "Giftsplosion"
title.TextColor3 = Color3.fromRGB(245, 245, 245)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main
local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -52, 0, 14)
sub.Position = UDim2.new(0, 14, 0, 31)
sub.BackgroundTransparency = 1
sub.Text = "ANTH  ·  v4.1  ·  Auto Quest ready"
sub.TextColor3 = Color3.fromRGB(150, 150, 158)
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = main
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -38, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
closeBtn.Text = "–"
closeBtn.TextColor3 = Color3.fromRGB(220, 220, 220)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.Parent = main
corner(closeBtn, 5)
local logo = Instance.new("TextButton")
logo.Size = UDim2.new(0, 46, 0, 46)
logo.Position = UDim2.new(0, 12, 0, math.floor(vp.Y / 2))
logo.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
logo.Text = "GIFT"
logo.TextColor3 = accent
logo.Font = Enum.Font.GothamBold
logo.TextSize = 12
logo.Visible = false
logo.Parent = gui
corner(logo, 6)
local logoStroke = Instance.new("UIStroke")
logoStroke.Color = accent
logoStroke.Thickness = 1
logoStroke.Parent = logo
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 26)
status.Position = UDim2.new(0, 12, 1, -34)
status.BackgroundTransparency = 1
status.Text = "Ready — turn on Auto Quest."
status.TextColor3 = Color3.fromRGB(165, 165, 172)
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main
local function setStatus(t)
    status.Text = t
    print("[ANTH GIFT] " .. t)
end
local pages, tabBtns = {}, {}
local toggleLabels = {}
local tabNames = {"Quest", "Move", "Look", "Style"}
local content = Instance.new("Frame")
content.Size = UDim2.new(1, -20, 0, H - 126)
content.Position = UDim2.new(0, 10, 0, 84)
content.BackgroundTransparency = 1
content.Parent = main
local function makePage(name)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, 0, 1, 0)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 2
    f.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 88)
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.Visible = false
    f.Parent = content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.Parent = f
    pages[name] = f
    return f
end
local questPage, movePage, lookPage, stylePage = makePage("Quest"), makePage("Move"), makePage("Look"), makePage("Style")
local function section(page, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 18)
    l.BackgroundTransparency = 1
    l.Text = string.upper(text)
    l.TextColor3 = Color3.fromRGB(130, 130, 140)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 9
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = page
end
local function row(page, label, rightText, fn)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -4, 0, 38)
    b.BackgroundColor3 = Color3.fromRGB(32, 32, 36)
    b.Text = ""
    b.AutoButtonColor = true
    b.Parent = page
    corner(b, 5)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -74, 1, 0)
    l.Position = UDim2.new(0, 12, 0, 0)
    l.BackgroundTransparency = 1
    l.Text = label
    l.TextColor3 = Color3.fromRGB(238, 238, 238)
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = b
    local r = Instance.new("TextLabel")
    r.Size = UDim2.new(0, 58, 1, 0)
    r.Position = UDim2.new(1, -66, 0, 0)
    r.BackgroundTransparency = 1
    r.Text = rightText
    r.TextColor3 = Color3.fromRGB(150, 150, 158)
    r.Font = Enum.Font.GothamBold
    r.TextSize = 10
    r.TextXAlignment = Enum.TextXAlignment.Right
    r.Parent = b
    b.MouseButton1Click:Connect(fn)
    return b, l, r
end
local function toggle(page, label, key, fn)
    local b, l, r
    b, l, r = row(page, label, "OFF", function()
        S[key] = not S[key]
        r.Text = S[key] and "ON" or "OFF"
        r.TextColor3 = S[key] and accent or Color3.fromRGB(150, 150, 158)
        if fn then
            fn(S[key])
        end
    end)
    table.insert(toggleLabels, r)
    return b
end
local function goTo(part, label)
    local h = hrp()
    if part and h then
        h.CFrame = CFrame.new(part.Position + Vector3.new(0, 3, 4))
        setStatus("Went to " .. label .. ".")
    else
        setStatus("Couldn't find " .. label .. ".")
    end
end
local function holdPrompt(v)
    if not v or not v.Parent then
        return false
    end
    goTo(v.Parent, tostring(v.ObjectText))
    task.wait(0.35)
    pcall(function() v:InputHoldBegin() end)
    task.wait(math.max(v.HoldDuration, 0.3) + 0.4)
    pcall(function() v:InputHoldEnd() end)
    pcall(function() fireproximityprompt(v) end)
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
local function isShown(v)
    local cur = v
    while cur and cur ~= LP.PlayerGui do
        if cur:IsA("GuiObject") and not cur.Visible then
            return false
        end
        cur = cur.Parent
    end
    return v.AbsoluteSize.X > 4 and v.AbsolutePosition.X > -50
end
local function clickGui(words)
    for _, v in ipairs(LP.PlayerGui:GetDescendants()) do
        if (v:IsA("TextButton") or v:IsA("ImageButton")) and isShown(v) and not v:IsDescendantOf(gui) then
            local label = v:IsA("TextButton") and v.Text or ""
            local t = string.lower(v.Name .. " " .. label)
            for _, w in ipairs(words) do
                if string.find(t, w, 1, true) then
                    local pos = v.AbsolutePosition + v.AbsoluteSize / 2
                    pcall(function()
                        local vim = game:GetService("VirtualInputManager")
                        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                        task.wait(0.08)
                        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
                    end)
                    pcall(function() firesignal(v.MouseButton1Down) end)
                    pcall(function() firesignal(v.MouseButton1Up) end)
                    pcall(function() firesignal(v.MouseButton1Click) end)
                    pcall(function() firesignal(v.Activated) end)
                    setStatus("Clicked " .. v.Name .. ".")
                    return true
                end
            end
        end
    end
    return false
end
section(questPage, "Main")

local lastCraft = 0
local pickerDoneAt = 0
local function clickPickerTile()
    local vp2 = workspace.CurrentCamera.ViewportSize
    for _, v in ipairs(LP.PlayerGui:GetDescendants()) do
        if (v:IsA("TextButton") or v:IsA("ImageButton")) and isShown(v) and not v:IsDescendantOf(gui) then
            local label = v:IsA("TextButton") and v.Text or ""
            if label ~= "<" and label ~= ">" and v.AbsoluteSize.X > 40 and v.AbsoluteSize.Y > 40 and v.AbsolutePosition.Y > vp2.Y * 0.18 and v.AbsolutePosition.Y < vp2.Y * 0.75 then
                local pos = v.AbsolutePosition + v.AbsoluteSize / 2
                pcall(function()
                    local vim = game:GetService("VirtualInputManager")
                    vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                    task.wait(0.08)
                    vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
                end)
                pcall(function() firesignal(v.MouseButton1Click) end)
                pcall(function() firesignal(v.Activated) end)
                return true
            end
        end
    end
    return false
end
toggle(questPage, "Auto Quest — pick, wrap, ship", "AutoQuest", function(on)
    if not on then return end
    task.wait(0.6)
    main.Visible = false
    logo.Visible = true
    task.spawn(function()
        while alive() and S.AutoQuest do
            local q = questText()
            if string.find(q, "wrapping paper", 1, true) or string.find(q, "unlock more wrapping", 1, true) then
                setStatus("Picker open: picking paper, then Done.")
                clickPickerTile()
                task.wait(0.8)
                clickGui({"done"})
                pickerDoneAt = tick()
                task.wait(2)
            elseif tick() - pickerDoneAt < 20 then
                setStatus("Wrapped. Shipping only, no re-wrap.")
                local v = findPrompt({"chute", "ship", "send", "claim", "stack", "deliver", "give", "place", "drop", "exchange", "present"})
                if v then holdPrompt(v) end
                clickGui({"ship", "send", "claim", "confirm"})
                task.wait(2)
            elseif clickGui({"start wrapping"}) then
                setStatus("Clicked Start Wrapping.")
                task.wait(2)
            elseif string.find(q, "collect supplies", 1, true) then
                setStatus("Taking materials at the Supply Bin…")
                local v = findPrompt({"materials", "supply", "take"})
                if v then holdPrompt(v) else task.wait(2) end
            elseif string.find(q, "crafting", 1, true) or string.find(q, "wrap gift", 1, true) then
                if tick() - lastCraft > 20 then
                    lastCraft = tick()
                    setStatus("Going to the crafting area once…")
                    local tool = LP.Backpack:FindFirstChild("CraftSupplies")
                    if tool and hum() then hum():EquipTool(tool) end
                    local v = findPrompt({"craft", "wrap", "gift"})
                    if v then holdPrompt(v) end
                else
                    setStatus("Waiting for picker, not re-triggering craft.")
                end
                task.wait(2)
            elseif string.find(q, "ship", 1, true) or string.find(q, "send", 1, true) then
                setStatus("Shipping your gift…")
                local v = findPrompt({"chute", "ship", "send", "deliver", "give", "place", "drop", "exchange", "present", "stack"})
                if v then holdPrompt(v) end
                clickGui({"confirm", "ship", "send", "done"})
            else
                local v = findPrompt({"deliver", "give", "ship", "send", "place", "drop", "chute", "claim", "stack", "exchange"})
                if not v then
                    local prompts = allPrompts()
                    local parts = {}
                    for _, pr in ipairs(prompts) do table.insert(parts, pr.Parent) end
                    local part = nearest(parts)
                    if part then
                        for _, pr in ipairs(prompts) do if pr.Parent == part then v = pr break end end
                    end
                end
                if v then
                    setStatus("Quest unclear — going to prompt: " .. tostring(v.ObjectText) .. " / " .. tostring(v.ActionText))
                    holdPrompt(v)
                else
                    setStatus("No prompts found at all. Tap Diagnose.")
                    task.wait(2)
                end
                clickGui({"claim", "confirm", "done", "deliver", "give", "ship", "send"})
            end
            task.wait(1.4)
        end
    end)
end)
row(questPage, "Take materials now", "›", function()
    local v = findPrompt({"materials", "supply", "take"})
    if v then task.spawn(function() holdPrompt(v) end) else setStatus("No Materials prompt found.") end
end)
row(questPage, "Go to crafting area", "›", function()
    local v = findPrompt({"craft", "wrap"})
    if v then goTo(v.Parent, "crafting area") else setStatus("Crafting prompt not found.") end
end)
row(questPage, "Go to shipping chute", "›", function()
    local v = findPrompt({"chute", "ship", "send", "deliver", "give", "place", "drop", "exchange", "present", "stack"})
    if v then goTo(v.Parent, "shipping chute") else setStatus("Chute prompt not found.") end
end)
row(questPage, "Diagnose quest (log stage)", "›", function()
    local q = questText()
    local stage = "unknown"
    if string.find(q, "collect supplies", 1, true) then stage = "collect supplies"
    elseif string.find(q, "wrapping paper", 1, true) then stage = "wrapping picker"
    elseif string.find(q, "crafting", 1, true) then stage = "crafting"
    elseif string.find(q, "ship", 1, true) then stage = "shipping" end
    setStatus("Stage: " .. stage .. " · prompts " .. #allPrompts() .. " · materials " .. #scanMaterials(true))
end)
row(questPage, "Claim gift / confirm", "›", function()
    if not clickGui({"claim", "confirm", "collect gift", "open"}) then
        local v = findPrompt({"claim", "gift stack", "stack", "pile"})
        if v then task.spawn(function() holdPrompt(v) end) else setStatus("No claim button/prompt found.") end
    end
end)
row(questPage, "Go to nearest prompt (any)", "›", function()
    local prompts = allPrompts()
    local parts = {}
    for _, pr in ipairs(prompts) do table.insert(parts, pr.Parent) end
    local part = nearest(parts)
    if part then
        for _, pr in ipairs(prompts) do
            if pr.Parent == part then
                setStatus("Nearest prompt: " .. tostring(pr.ObjectText) .. " / " .. tostring(pr.ActionText))
                goTo(part, tostring(pr.ObjectText))
                break
            end
        end
    else
        setStatus("No prompts in map.")
    end
end)
row(questPage, "Go to gift stack / claim", "›", function()
    local v = findPrompt({"stack", "pile", "claim", "deliver", "exchange", "give"})
    if v then goTo(v.Parent, tostring(v.ObjectText)) else setStatus("Gift stack prompt not found.") end
end)
section(questPage, "Collect")
row(questPage, "Scan materials", "›", function()
    local list = scanMaterials(true)
    local near, d = nearest(list)
    if near then setStatus("Found " .. #list .. " parts. Nearest " .. near.Name .. ", " .. math.floor(d) .. " studs.") else setStatus("Found 0 material parts.") end
end)
toggle(questPage, "Auto collect materials", "AutoCollect", function(on)
    if not on then return end
    local visited = {}
    task.spawn(function()
        while alive() and S.AutoCollect do
            local fresh = {}
            for _, v in ipairs(scanMaterials()) do
                if not visited[v] or tick() - visited[v] > 25 then table.insert(fresh, v) end
            end
            local part = nearest(fresh)
            if part then
                visited[part] = tick()
                goTo(part, part.Name)
                task.wait(1)
            else
                task.wait(2)
            end
        end
    end)
end)
toggle(questPage, "Auto prompt nearby", "AutoPrompt", function(on)
    if not on then return end
    task.spawn(function()
        local cache, cacheTime = {}, 0
        while alive() and S.AutoPrompt do
            if tick() - cacheTime > 5 then cache, cacheTime = allPrompts(), tick() end
            local h = hrp()
            if h then
                for _, v in ipairs(cache) do
                    if v.Parent and (v.Parent.Position - h.Position).Magnitude < 14 then
                        pcall(function() fireproximityprompt(v) end)
                    end
                end
            end
            task.wait(1)
        end
    end)
end)
toggle(questPage, "Anti-AFK", "AntiAFK")
section(movePage, "Movement")
local upBtn, dnBtn
local function flyButton(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 50, 0, 50)
    b.Position = UDim2.new(1, -66, 1, y)
    b.BackgroundColor3 = Color3.fromRGB(24, 24, 26)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(240, 240, 240)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.Visible = false
    b.Parent = gui
    corner(b, 6)
    return b
end
upBtn, dnBtn = flyButton("UP", -176), flyButton("DN", -116)
upBtn.InputBegan:Connect(function() S.FlyUp = true end)
upBtn.InputEnded:Connect(function() S.FlyUp = false end)
dnBtn.InputBegan:Connect(function() S.FlyDown = true end)
dnBtn.InputEnded:Connect(function() S.FlyDown = false end)
toggle(movePage, "Fly", "Fly", function(on) upBtn.Visible, dnBtn.Visible = on, on end)
local savedCollide = {}
local function setNoclip(on)
    local c = char()
    if not c then return end
    if on then
        savedCollide = {}
        for _, v in ipairs(c:GetDescendants()) do
            if v:IsA("BasePart") then savedCollide[v], v.CanCollide = v.CanCollide, false end
        end
    else
        for v, val in pairs(savedCollide) do if v.Parent then v.CanCollide = val end end
        savedCollide = {}
    end
end
toggle(movePage, "Noclip", "Noclip", setNoclip)
toggle(movePage, "Infinite jump", "InfJump")
row(movePage, "Speed 32", "›", function() S.Speed, S.SpeedOn = 32, true setStatus("Speed 32.") end)
row(movePage, "Speed 50", "›", function() S.Speed, S.SpeedOn = 50, true setStatus("Speed 50.") end)
row(movePage, "Speed normal", "›", function()
    S.Speed, S.SpeedOn = 16, false
    local hu = hum() if hu then hu.WalkSpeed, hu.JumpPower = 16, 50 end
end)
row(movePage, "Jump 100", "›", function() S.Jump, S.SpeedOn = 100, true end)
row(movePage, "Fly speed 30 / 100", "›", function()
    S.FlySpeed = S.FlySpeed == 30 and 100 or 30
    setStatus("Fly speed " .. S.FlySpeed .. ".")
end)
row(movePage, "Go to nearest player", "›", function()
    local h, best, bd = hrp(), nil, 999999
    for _, pl in ipairs(Players:GetPlayers()) do
        if pl ~= LP and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart") and h then
            local d = (pl.Character.HumanoidRootPart.Position - h.Position).Magnitude
            if d < bd then bd, best = d, pl end
        end
    end
    if best then h.CFrame = best.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 4) end
end)
row(movePage, "Walk to Supply Bin", "›", function()
    local v = findPrompt({"materials", "supply"})
    if v and hum() then hum():MoveTo(v.Parent.Position) end
end)
row(movePage, "Rejoin server", "›", function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, LP)
end)
row(movePage, "Reset character", "›", function() local hu = hum() if hu then hu.Health = 0 end end)
section(lookPage, "ESP")
toggle(lookPage, "Material ESP", "ESP")
toggle(lookPage, "Player ESP", "PlayerESP")
toggle(lookPage, "Prompt ESP (all prompts)", "PromptESP")
toggle(lookPage, "FPS boost (strip textures)", "FPSBoost", function(on)
    if on then
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("Texture") or v:IsA("Decal") then
                v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then
                v.Enabled = false
            end
        end
        Lighting.GlobalShadows = false
        setStatus("FPS boost on. Rejoin to undo.")
    end
end)
section(lookPage, "Camera & light")
row(lookPage, "FOV 90 / 120 / normal", "›", function()
    local cam = workspace.CurrentCamera
    cam.FieldOfView = cam.FieldOfView == 70 and 90 or cam.FieldOfView == 90 and 120 or 70
    setStatus("FOV " .. cam.FieldOfView .. ".")
end)
row(lookPage, "Fullbright", "›", function() Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd = 2, 14, 100000 end)
row(lookPage, "Day / sunset / night", "›", function()
    Lighting.ClockTime = Lighting.ClockTime == 12 and 17.5 or Lighting.ClockTime == 17.5 and 0 or 12
end)
section(stylePage, "Colour")
local themes = {{"Crimson", Color3.fromRGB(220,20,60)}, {"Pink", Color3.fromRGB(255,70,160)}, {"Purple", Color3.fromRGB(165,90,255)}, {"Blue", Color3.fromRGB(50,150,255)}, {"Green", Color3.fromRGB(40,220,140)}, {"Gold", Color3.fromRGB(255,190,40)}}
for _, theme in ipairs(themes) do
    row(stylePage, theme[1], "●", function()
        accent = theme[2]
        accentBar.BackgroundColor3, logo.TextColor3, logoStroke.Color = accent, accent, accent
        for _, r in ipairs(toggleLabels) do
            if r.Text == "ON" then r.TextColor3 = accent end
        end
        setStatus("Colour: " .. theme[1] .. ".")
    end)
end
section(stylePage, "Text style")
local function safeFont(name)
    local ok, val = pcall(function() return Enum.Font[name] end)
    return ok and val or Enum.Font.GothamBold
end
for _, font in ipairs({{"Classy","Merriweather"},{"Modern","GothamBold"},{"Sharp","Oswald"},{"Mono","RobotoMono"},{"Fun","FredokaOne"}}) do
    row(stylePage, font[1], "Aa", function()
        for _, v in ipairs(gui:GetDescendants()) do
            if v:IsA("TextLabel") or v:IsA("TextButton") then pcall(function() v.Font = safeFont(font[2]) end) end
        end
        setStatus("Text style: " .. font[1] .. ".")
    end)
end
-- Tabs
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 30)
tabBar.Position = UDim2.new(0, 10, 0, 50)
tabBar.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
tabBar.BorderSizePixel = 0
tabBar.Parent = main
corner(tabBar, 5)
local function showPage(name)
    for n, p in pairs(pages) do p.Visible = n == name end
    for i, b in ipairs(tabBtns) do
        b.BackgroundColor3 = tabNames[i] == name and Color3.fromRGB(48, 48, 54) or Color3.fromRGB(30, 30, 34)
        b.TextColor3 = tabNames[i] == name and Color3.fromRGB(255,255,255) or Color3.fromRGB(150,150,158)
    end
end
for i, name in ipairs(tabNames) do
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1 / 4, -4, 1, -6)
    b.Position = UDim2.new((i - 1) / 4, 2, 0, 3)
    b.BackgroundColor3 = Color3.fromRGB(30, 30, 34)
    b.Text = name
    b.TextColor3 = Color3.fromRGB(150,150,158)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.Parent = tabBar
    corner(b, 4)
    tabBtns[i] = b
    b.MouseButton1Click:Connect(function() showPage(name) end)
end
showPage("Quest")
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
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    return function() return moved end
end
local dragHandle = Instance.new("TextButton")
dragHandle.Size = UDim2.new(1, -48, 0, 48)
dragHandle.BackgroundTransparency = 1
dragHandle.Text = ""
dragHandle.Parent = main
makeDraggable(main, dragHandle)
local logoMoved = makeDraggable(logo, logo)
closeBtn.MouseButton1Click:Connect(function() main.Visible, logo.Visible = false, true end)
logo.MouseButton1Click:Connect(function()
    if logoMoved() < 8 then main.Visible, logo.Visible = true, false end
end)
RunService.RenderStepped:Connect(function()
    if not alive() then return end
    local hu, h = hum(), hrp()
    if hu and S.SpeedOn then hu.WalkSpeed, hu.JumpPower = S.Speed, S.Jump end
    if S.Noclip and char() then
        for _, v in ipairs(char():GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end
    end
    if h and h.Position.Y < -60 then
        h.CFrame = CFrame.new(0, 80, 0)
        setStatus("Anti-void: rescued.")
    end
    if S.Fly and h and hu then
        local vel = hu.MoveDirection * S.FlySpeed
        if S.FlyUp or UIS:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, 40, 0) end
        if S.FlyDown then vel = vel + Vector3.new(0, -40, 0) end
        h.AssemblyLinearVelocity = vel
    end
end)
UIS.JumpRequest:Connect(function()
    if alive() and S.InfJump and hum() then hum():ChangeState(Enum.HumanoidStateType.Jumping) end
end)
local espMade, playerEspMade = {}, {}
task.spawn(function()
    while alive() do
        if S.ESP then
            for _, v in ipairs(scanMaterials()) do
                if v.Parent and not v:FindFirstChild("AnthGiftESP") then
                    local hl = Instance.new("Highlight")
                    hl.Name, hl.FillColor, hl.FillTransparency, hl.Parent = "AnthGiftESP", accent, 0.5, v
                    table.insert(espMade, hl)
                    local bb = Instance.new("BillboardGui")
                    bb.Name = "AnthGiftESPLabel"
                    bb.Size = UDim2.new(0, 110, 0, 22)
                    bb.StudsOffset = Vector3.new(0, 3, 0)
                    bb.AlwaysOnTop = true
                    bb.Parent = v
                    local bl = Instance.new("TextLabel")
                    bl.Size = UDim2.new(1, 0, 1, 0)
                    bl.BackgroundTransparency = 1
                    bl.Text = v.Name
                    bl.TextColor3 = Color3.fromRGB(255, 255, 255)
                    bl.TextStrokeTransparency = 0.4
                    bl.Font = Enum.Font.GothamBold
                    bl.TextSize = 10
                    bl.Parent = bb
                    table.insert(espMade, bb)
                end
            end
        elseif #espMade > 0 then
            for _, hl in ipairs(espMade) do if hl.Parent then hl:Destroy() end end
            espMade = {}
        end
        if S.PlayerESP then
            for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= LP and pl.Character and not pl.Character:FindFirstChild("AnthGiftPlayerESP") then
                    local hl = Instance.new("Highlight")
                    hl.Name, hl.FillColor, hl.FillTransparency, hl.Parent = "AnthGiftPlayerESP", accent, 0.6, pl.Character
                    table.insert(playerEspMade, hl)
                end
            end
        elseif #playerEspMade > 0 then
            for _, hl in ipairs(playerEspMade) do if hl.Parent then hl:Destroy() end end
            playerEspMade = {}
        end
        if S.PromptESP then
            for _, v in ipairs(allPrompts()) do
                if v.Parent and not v.Parent:FindFirstChild("AnthGiftPromptESP") then
                    local hl = Instance.new("Highlight")
                    hl.Name, hl.FillColor, hl.FillTransparency, hl.Parent = "AnthGiftPromptESP", Color3.fromRGB(255, 190, 40), 0.6, v.Parent
                    table.insert(espMade, hl)
                end
            end
        end
        if S.AntiAFK then
            pcall(function()
                game:GetService("VirtualUser"):CaptureController()
                game:GetService("VirtualUser"):ClickButton2(Vector2.new())
            end)
        end
        task.wait(2.5)
    end
end)
LP.CharacterAdded:Connect(function()
    if not alive() then return end
    savedCollide = {}
    task.wait(0.5)
    if S.Noclip then setNoclip(true) end
    upBtn.Visible, dnBtn.Visible = S.Fly, S.Fly
end)
setStatus("Ready — turn on Auto Quest.")
print("[ANTH GIFT] v4.1 loaded")
