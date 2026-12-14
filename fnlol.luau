if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local Workspace = workspace
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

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

local function isFruitName(name)
    return table.find(fruitsList, name) or name == "Fruit " or name:find("Fruit") ~= nil
end

local function isSpawnFruit(name)
    return name == "Fruit " or name == "Fruit"
end

local function isDroppedFruit(name)
    return isFruitName(name) and not isSpawnFruit(name)
end

local old = player:WaitForChild("PlayerGui"):FindFirstChild("FruitDetectedOnly")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "FruitDetectedOnly"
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
    while true do
        pcall(function()
            local fruit, dist, isDrop = findNearest()
            if fruit and dist then
                local meters = math.floor(dist + 0.5)
                detectLabel.Text = isDrop
                    and string.format("DROPPED FRUIT DETECTED: %dm away.", meters)
                    or string.format("FRUIT DETECTED: %dm away.", meters)

                if shownFor ~= fruit then
                    shownFor = fruit
                    pushNotification(isDrop)
                end
            else
                detectLabel.Text = ""
                shownFor = nil
            end
        end)
        task.wait(0.15)
    end
end)

player.CharacterAdded:Connect(function(char)
    character = char
    humanoidRootPart = char:WaitForChild("HumanoidRootPart")
end)

print("[Fruit Detected Only] Loaded")