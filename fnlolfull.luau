if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = workspace
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")
local camera = Workspace.CurrentCamera

local function JoinTeam()
    if not player.Team or (player.Team ~= game.Teams.Marines and player.Team ~= game.Teams.Pirates) then
        pcall(function()
            ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("SetTeam", "Marines")
        end)
    end
end
JoinTeam()

local saveFile = "RDVfruitNotifier_FullUI_V5.json"
local savedSettings = {
    ESP = false, AutoStore = false, Nearest = true,
    RarityColor = false, AutoRejoin = false, AntiAFK = true,
}
if isfile(saveFile) then
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(saveFile)) end)
    if ok and typeof(data) == "table" then
        for k, v in pairs(data) do savedSettings[k] = v end
    end
end
local function saveSettings()
    pcall(function() writefile(saveFile, HttpService:JSONEncode(savedSettings)) end)
end

local fruitsList = {
    "Fruit ", "Rocket Fruit", "Spin Fruit", "Ghost Fruit", "Spring Fruit",
    "Bomb Fruit", "Spike Fruit", "Smoke Fruit", "Blade Fruit", "Sand Fruit",
    "Ice Fruit", "Dark Fruit", "Diamond Fruit", "Light Fruit", "Rubber Fruit",
    "Barrier Fruit", "Magma Fruit", "Phoenix Fruit", "Love Fruit", "Spider Fruit",
    "Sound Fruit", "Buddha Fruit", "Quake Fruit", "Gravity Fruit", "Control Fruit",
    "T-Rex Fruit", "Mammoth Fruit", "Spirit Fruit", "Venom Fruit", "Shadow Fruit",
    "Rumble Fruit", "Portal Fruit", "Blizzard Fruit", "Dragon Fruit", "Leopard Fruit",
    "Dough Fruit", "Dragon (West) Fruit", "Dragon (East) Fruit", "Kitsune Fruit",
    "Gas Fruit", "Flame Fruit", "Yeti Fruit", "Creation Fruit", "Eagle Fruit",
    "Lightning Fruit"
}

local rarityColor = {
    ["Kitsune Fruit"] = Color3.fromRGB(255, 80, 255),
    ["Leopard Fruit"] = Color3.fromRGB(255, 50, 50),
    ["Dragon Fruit"] = Color3.fromRGB(255, 100, 100),
    ["Dragon (West) Fruit"] = Color3.fromRGB(255, 100, 100),
    ["Dragon (East) Fruit"] = Color3.fromRGB(255, 100, 100),
    ["Dough Fruit"] = Color3.fromRGB(255, 190, 90),
    ["Venom Fruit"] = Color3.fromRGB(200, 80, 255),
    ["Shadow Fruit"] = Color3.fromRGB(120, 120, 255),
    ["Spirit Fruit"] = Color3.fromRGB(200, 200, 255),
    ["Control Fruit"] = Color3.fromRGB(255, 220, 120),
    ["T-Rex Fruit"] = Color3.fromRGB(255, 160, 80),
    ["Mammoth Fruit"] = Color3.fromRGB(255, 180, 120),
    ["Portal Fruit"] = Color3.fromRGB(150, 100, 255),
    ["Rumble Fruit"] = Color3.fromRGB(255, 255, 80),
    ["Blizzard Fruit"] = Color3.fromRGB(150, 220, 255),
    ["Gas Fruit"] = Color3.fromRGB(200, 200, 200),
    ["Buddha Fruit"] = Color3.fromRGB(255, 215, 0),
    ["Quake Fruit"] = Color3.fromRGB(220, 220, 220),
    ["Gravity Fruit"] = Color3.fromRGB(160, 160, 255),
    ["Phoenix Fruit"] = Color3.fromRGB(255, 140, 60),
    ["Magma Fruit"] = Color3.fromRGB(255, 100, 0),
}

local function isFruitName(name)
    return table.find(fruitsList, name) or name == "Fruit " or name:find("Fruit") ~= nil
end

local function isSpawnFruit(name)
    return name == "Fruit " or name == "Fruit"
end

local function isDroppedFruit(name)
    return isFruitName(name) and not isSpawnFruit(name)
end

local function displayName(name)
    if name == "Fruit " then return "Spawned Fruit" end
    return name
end

local function getFruitColor(name)
    if savedSettings.RarityColor and rarityColor[name] then
        return rarityColor[name]
    end
    return Color3.new(1, 1, 1)
end

local unloaded = false
local activeConnections = {}
local function track(conn)
    table.insert(activeConnections, conn)
    return conn
end

local old = player:WaitForChild("PlayerGui"):FindFirstChild("FruitNotifierFullUI")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FruitNotifierFullUI"
gui.Parent = player:WaitForChild("PlayerGui")
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999

local queueFrame = Instance.new("Frame")
queueFrame.Size = UDim2.new(0, 720, 0, 400)
queueFrame.Position = UDim2.new(0.5, -360, 0, 18)
queueFrame.BackgroundTransparency = 1
queueFrame.Parent = gui

local queueLayout = Instance.new("UIListLayout")
queueLayout.SortOrder = Enum.SortOrder.LayoutOrder
queueLayout.Padding = UDim.new(0, 4)
queueLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
queueLayout.VerticalAlignment = Enum.VerticalAlignment.Top
queueLayout.Parent = queueFrame

local nearestLabel = Instance.new("TextLabel")
nearestLabel.Size = UDim2.new(0, 420, 0, 28)
nearestLabel.Position = UDim2.new(0.5, -210, 0, 14)
nearestLabel.BackgroundTransparency = 1
nearestLabel.Text = ""
nearestLabel.TextColor3 = Color3.new(1, 1, 1)
nearestLabel.Font = Enum.Font.Gotham
nearestLabel.TextSize = 20
nearestLabel.TextStrokeTransparency = 0.35
nearestLabel.TextXAlignment = Enum.TextXAlignment.Center
nearestLabel.Parent = gui

local detectLabel = Instance.new("TextLabel")
detectLabel.Size = UDim2.new(0, 520, 0, 34)
detectLabel.Position = UDim2.new(0.5, -260, 1, -230)
detectLabel.BackgroundTransparency = 1
detectLabel.Text = ""
detectLabel.TextColor3 = Color3.new(1, 1, 1)
detectLabel.Font = Enum.Font.Gotham
detectLabel.TextSize = 26
detectLabel.TextStrokeTransparency = 0.35
detectLabel.TextXAlignment = Enum.TextXAlignment.Center
detectLabel.Parent = gui

local notifications = {}
local orderCounter = 0

local function makeNotification(isDropped)
    orderCounter = orderCounter + 1

    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(0, 720, 0, 52)
    holder.BackgroundTransparency = 1
    holder.LayoutOrder = orderCounter
    holder.ClipsDescendants = false
    holder.Parent = queueFrame

    local inner = Instance.new("Frame")
    inner.Size = UDim2.new(1, 0, 1, 0)
    inner.BackgroundTransparency = 1
    inner.Position = UDim2.new(0, 0, 0, -52)
    inner.Parent = holder

    local topLine = Instance.new("TextLabel")
    topLine.Size = UDim2.new(1, 0, 0, 24)
    topLine.BackgroundTransparency = 1
    topLine.Text = isDropped
        and "A DROPPED BLOX FRUIT HAS SPAWNED IN THE GAME!"
        or "A BLOX FRUIT HAS SPAWNED IN THE GAME!"
    topLine.TextColor3 = Color3.fromRGB(120, 255, 120)
    topLine.Font = Enum.Font.Gotham
    topLine.TextSize = 22
    topLine.TextStrokeTransparency = 0.3
    topLine.TextXAlignment = Enum.TextXAlignment.Center
    topLine.Parent = inner

    local secondLine = Instance.new("TextLabel")
    secondLine.Size = UDim2.new(1, 0, 0, 24)
    secondLine.Position = UDim2.new(0, 0, 0, 24)
    secondLine.BackgroundTransparency = 1
    secondLine.Text = "Radar activated."
    secondLine.TextColor3 = Color3.new(1, 1, 1)
    secondLine.Font = Enum.Font.Gotham
    secondLine.TextSize = 22
    secondLine.TextStrokeTransparency = 0.3
    secondLine.TextXAlignment = Enum.TextXAlignment.Center
    secondLine.Parent = inner

    return holder, inner
end

local function pushNotification(isDropped)
    local holder, inner = makeNotification(isDropped)
    table.insert(notifications, holder)

    TweenService:Create(
        inner,
        TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {Position = UDim2.new(0, 0, 0, 0)}
    ):Play()

    task.delay(5, function()
        for i, f in ipairs(notifications) do
            if f == holder then
                table.remove(notifications, i)
                break
            end
        end

        if holder and holder.Parent then
            TweenService:Create(
                inner,
                TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {Position = UDim2.new(0, 0, 0, -52)}
            ):Play()

            task.delay(0.25, function()
                if holder then holder:Destroy() end
            end)
        end
    end)
end

local function mkBtn(text, y, col, sz)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 95, 0, sz or 30)
    b.Position = UDim2.new(1, -105, 0, y)
    b.BackgroundColor3 = col
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = gui
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local tpBtn = mkBtn("TP", 12, Color3.fromRGB(255, 90, 90), 34)
local espBtn = mkBtn("ESP: " .. (savedSettings.ESP and "On" or "Off"), 52, Color3.fromRGB(80, 200, 100))
local autoBtn = mkBtn("Store: " .. (savedSettings.AutoStore and "On" or "Off"), 86, Color3.fromRGB(80, 140, 255))
local hopBtn = mkBtn("Hop", 120, Color3.fromRGB(190, 110, 255))
local rejoinBtn = mkBtn("Rejoin", 154, Color3.fromRGB(255, 160, 60))
local nearestBtn = mkBtn("Nearest: " .. (savedSettings.Nearest and "On" or "Off"), 188, Color3.fromRGB(100, 200, 255))
local rarityBtn = mkBtn("Rarity: " .. (savedSettings.RarityColor and "On" or "Off"), 222, Color3.fromRGB(255, 120, 200))
local afkBtn = mkBtn("AntiAFK: " .. (savedSettings.AntiAFK and "On" or "Off"), 256, Color3.fromRGB(120, 220, 120))
local autoRejoinBtn = mkBtn("AutoRejoin: " .. (savedSettings.AutoRejoin and "On" or "Off"), 290, Color3.fromRGB(255, 180, 80))
local hideBtn = mkBtn("Hide UI", 324, Color3.fromRGB(60, 60, 70))
local unloadBtn = mkBtn("Unload", 358, Color3.fromRGB(200, 60, 60))

local pingLabel = Instance.new("TextLabel")
pingLabel.Size = UDim2.new(0, 120, 0, 26)
pingLabel.Position = UDim2.new(0, 205, 0, 12)
pingLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
pingLabel.BackgroundTransparency = 0.2
pingLabel.Text = "Ping: —"
pingLabel.TextColor3 = Color3.new(1, 1, 1)
pingLabel.Font = Enum.Font.GothamBold
pingLabel.TextSize = 14
pingLabel.Parent = gui
Instance.new("UICorner", pingLabel).CornerRadius = UDim.new(0, 8)

local showBtn = Instance.new("TextButton")
showBtn.Size = UDim2.new(0, 95, 0, 30)
showBtn.Position = UDim2.new(1, -105, 0, 12)
showBtn.BackgroundColor3 = Color3.fromRGB(255, 90, 90)
showBtn.Text = "Show UI"
showBtn.TextColor3 = Color3.new(1, 1, 1)
showBtn.Font = Enum.Font.GothamBold
showBtn.TextSize = 13
showBtn.Visible = false
showBtn.Parent = gui
Instance.new("UICorner", showBtn).CornerRadius = UDim.new(0, 8)

local buttonsList = {
    tpBtn, espBtn, autoBtn, hopBtn, rejoinBtn,
    nearestBtn, rarityBtn, afkBtn, autoRejoinBtn, hideBtn, unloadBtn
}

local function setUIHidden(hidden)
    for _, b in ipairs(buttonsList) do b.Visible = not hidden end
    pingLabel.Visible = not hidden
    showBtn.Visible = hidden
end

hideBtn.MouseButton1Click:Connect(function() setUIHidden(true) end)
showBtn.MouseButton1Click:Connect(function() setUIHidden(false) end)

track(UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Home then
        local anyVisible = false
        for _, b in ipairs(buttonsList) do
            if b.Visible then anyVisible = true; break end
        end
        setUIHidden(anyVisible)
    end
end))

local espObjects = {}
local function clearESP()
    for _, obj in pairs(espObjects) do
        if obj and obj.Parent then obj:Destroy() end
    end
    table.clear(espObjects)
end

local function addESP(fruit)
    local handle = fruit:FindFirstChild("Handle") or fruit:FindFirstChildWhichIsA("BasePart")
    if not handle then return end
    local col = getFruitColor(fruit.Name)

    local hl = Instance.new("Highlight")
    hl.Parent = fruit
    hl.Adornee = fruit
    hl.FillTransparency = 1
    hl.OutlineColor = col
    hl.OutlineSize = 2
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 140, 0, 28)
    bb.Adornee = handle
    bb.AlwaysOnTop = true
    bb.MaxDistance = 1000
    bb.Parent = fruit

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 1, 0)
    l.BackgroundTransparency = 1
    l.Text = displayName(fruit.Name)
    l.TextColor3 = col
    l.Font = Enum.Font.Gotham
    l.TextSize = 16
    l.TextStrokeTransparency = 0.2
    l.Parent = bb

    table.insert(espObjects, hl)
    table.insert(espObjects, bb)
end

local function updateESP()
    clearESP()
    if not savedSettings.ESP or unloaded then return end
    for _, fruit in ipairs(Workspace:GetChildren()) do
        if isFruitName(fruit.Name) and fruit:FindFirstChild("Handle") then
            addESP(fruit)
        end
    end
end

local function setESP(state)
    savedSettings.ESP = state
    espBtn.Text = "ESP: " .. (state and "On" or "Off")
    saveSettings()
    updateESP()
end

local function findNearest()
    if not humanoidRootPart or not humanoidRootPart.Parent then
        character = player.Character
        if character then humanoidRootPart = character:FindFirstChild("HumanoidRootPart") end
    end
    if not humanoidRootPart then return nil, math.huge, false end

    local best, bestDist, bestDropped = nil, math.huge, false
    for _, fruit in ipairs(Workspace:GetChildren()) do
        if isFruitName(fruit.Name) and fruit:FindFirstChild("Handle") then
            local d = (humanoidRootPart.Position - fruit.Handle.Position).Magnitude
            if d < bestDist then
                bestDist = d
                best = fruit
                bestDropped = isDroppedFruit(fruit.Name)
            end
        end
    end
    return best, bestDist, bestDropped
end

local shownFor = nil

task.spawn(function()
    while not unloaded do
        pcall(function()
            local fruit, dist, isDrop = findNearest()
            if fruit and dist then
                local meters = math.floor(dist + 0.5)
                local col = getFruitColor(fruit.Name)

                if savedSettings.Nearest then
                    nearestLabel.Text = "NEAREST: " .. displayName(fruit.Name)
                    nearestLabel.TextColor3 = col
                else
                    nearestLabel.Text = ""
                end

                detectLabel.Text = isDrop
                    and string.format("DROPPED FRUIT DETECTED: %dm away.", meters)
                    or string.format("FRUIT DETECTED: %dm away.", meters)
                detectLabel.TextColor3 = col

                if shownFor ~= fruit then
                    shownFor = fruit
                    pushNotification(isDrop)
                end
            else
                nearestLabel.Text = ""
                detectLabel.Text = ""
                shownFor = nil
            end
        end)
        task.wait(0.15)
    end
end)

local function autoStore()
    if not savedSettings.AutoStore or unloaded then return end
    local bp = player:FindFirstChild("Backpack")
    if not bp then return end
    for _, tool in ipairs(bp:GetChildren()) do
        if tool:IsA("Tool") and tool.Name:find("Fruit") then
            local original = tool:GetAttribute("OriginalName") or tool.Name
            pcall(function()
                ReplicatedStorage.Remotes.CommF_:InvokeServer("StoreFruit", original, tool)
            end)
        end
    end
end

task.spawn(function()
    while not unloaded do
        autoStore()
        task.wait(0.15)
    end
end)

local function antiAFK()
    if not savedSettings.AntiAFK or unloaded then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    pcall(function()
        game:GetService("VirtualUser"):CaptureController()
        game:GetService("VirtualUser"):ClickButton1(Vector2.new(0, 0))
    end)
end

task.spawn(function()
    while not unloaded do
        task.wait(25)
        pcall(antiAFK)
    end
end)

task.spawn(function()
    while not unloaded do
        pcall(function()
            local ping = Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            pingLabel.Text = string.format("Ping: %d ms", math.floor(ping))
        end)
        task.wait(1)
    end
end)

tpBtn.MouseButton1Click:Connect(function()
    if unloaded then return end
    local fruit, dist = findNearest()
    if fruit and fruit:FindFirstChild("Handle") then
        local t = math.clamp(dist / 250, 0.05, 2)
        tpBtn.BackgroundColor3 = Color3.fromRGB(100, 255, 100)
        local tw = TweenService:Create(
            humanoidRootPart,
            TweenInfo.new(t, Enum.EasingStyle.Linear),
            {CFrame = CFrame.new(fruit.Handle.Position)}
        )
        local conn = RunService.RenderStepped:Connect(function()
            if camera and humanoidRootPart then camera.CFrame = humanoidRootPart.CFrame end
        end)
        tw.Completed:Connect(function()
            conn:Disconnect()
            tpBtn.BackgroundColor3 = Color3.fromRGB(255, 90, 90)
        end)
        tw:Play()
    end
end)

espBtn.MouseButton1Click:Connect(function() setESP(not savedSettings.ESP) end)

autoBtn.MouseButton1Click:Connect(function()
    savedSettings.AutoStore = not savedSettings.AutoStore
    autoBtn.Text = "Store: " .. (savedSettings.AutoStore and "On" or "Off")
    saveSettings()
end)

nearestBtn.MouseButton1Click:Connect(function()
    savedSettings.Nearest = not savedSettings.Nearest
    nearestBtn.Text = "Nearest: " .. (savedSettings.Nearest and "On" or "Off")
    saveSettings()
    if not savedSettings.Nearest then nearestLabel.Text = "" end
end)

rarityBtn.MouseButton1Click:Connect(function()
    savedSettings.RarityColor = not savedSettings.RarityColor
    rarityBtn.Text = "Rarity: " .. (savedSettings.RarityColor and "On" or "Off")
    saveSettings()
    updateESP()
end)

afkBtn.MouseButton1Click:Connect(function()
    savedSettings.AntiAFK = not savedSettings.AntiAFK
    afkBtn.Text = "AntiAFK: " .. (savedSettings.AntiAFK and "On" or "Off")
    saveSettings()
end)

autoRejoinBtn.MouseButton1Click:Connect(function()
    savedSettings.AutoRejoin = not savedSettings.AutoRejoin
    autoRejoinBtn.Text = "AutoRejoin: " .. (savedSettings.AutoRejoin and "On" or "Off")
    saveSettings()
end)

local function getRequest()
    return (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request) or http_request or request
end

local function serverHop()
    if unloaded or hopBtn.Text == "..." then return end
    hopBtn.Text = "..."
    hopBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 120)

    task.spawn(function()
        pcall(function()
            local req = getRequest()
            if not req then
                hopBtn.Text = "Hop"
                hopBtn.BackgroundColor3 = Color3.fromRGB(190, 110, 255)
                return
            end

            local placeId = game.PlaceId or 2753915549
            local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", placeId)
            local res = req({ Url = url, Method = "GET" })
            local body = HttpService:JSONDecode(res.Body)
            local servers = body and body.data or {}

            local currentJob = game.JobId
            local candidates = {}
            for _, s in ipairs(servers) do
                if s.id and s.id ~= currentJob and (s.playing or 0) > 0 then
                    table.insert(candidates, s)
                end
            end
            if #candidates == 0 then
                for _, s in ipairs(servers) do
                    if s.id and s.id ~= currentJob then
                        table.insert(candidates, s)
                    end
                end
            end

            if #candidates > 0 then
                local target = candidates[math.random(1, #candidates)]
                local ok = pcall(function()
                    TeleportService:TeleportToPlaceInstance(placeId, target.id, player)
                end)
                if not ok then
                    pcall(function() TeleportService:Teleport(placeId, player) end)
                end
            end
        end)

        task.wait(4)
        hopBtn.Text = "Hop"
        hopBtn.BackgroundColor3 = Color3.fromRGB(190, 110, 255)
    end)
end
hopBtn.MouseButton1Click:Connect(serverHop)

rejoinBtn.MouseButton1Click:Connect(function()
    if unloaded or rejoinBtn.Text == "..." then return end
    rejoinBtn.Text = "..."
    rejoinBtn.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
    task.spawn(function()
        pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        task.wait(4)
        rejoinBtn.Text = "Rejoin"
        rejoinBtn.BackgroundColor3 = Color3.fromRGB(255, 160, 60)
    end)
end)

task.spawn(function()
    while not unloaded do
        task.wait(2)
        if savedSettings.AutoRejoin and not player.Parent then
            task.wait(3)
            pcall(function() TeleportService:Teleport(game.PlaceId, player) end)
        end
    end
end)

task.spawn(function()
    while not unloaded do
        if savedSettings.ESP then updateESP() else clearESP() end
        task.wait(1)
    end
end)

track(player.CharacterAdded:Connect(function(char)
    character = char
    humanoidRootPart = char:WaitForChild("HumanoidRootPart")
    JoinTeam()
    updateESP()
end))

local function unloadScript()
    if unloaded then return end
    unloaded = true
    clearESP()
    for _, c in ipairs(activeConnections) do pcall(function() c:Disconnect() end) end
    table.clear(activeConnections)
    if gui then pcall(function() gui:Destroy() end) end
    print("[Fruit Notifier Full UI] Unloaded")
end

unloadBtn.MouseButton1Click:Connect(unloadScript)

updateESP()
print("[Fruit Notifier Full UI] Loaded")