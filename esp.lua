-- Tenmaski ESP v1.0
-- GitHub: https://github.com/ТВОЙ_ЛОГИН/Tenmaski-ESP

local players = game:GetService("Players")
local camera = workspace.CurrentCamera
local localPlayer = players.LocalPlayer
local runService = game:GetService("RunService")

-- Настройки
local settings = {
    enabled = true,
    maxDistance = 1000,
    showBox = true,
    showName = true,
    showHealth = true,
    showDistance = true,
}

-- Хранилище
local espObjects = {}

-- Создание ESP
local function createESP(player)
    if player == localPlayer then return end
    
    local esp = {}
    esp.player = player
    
    -- Box
    local box = Drawing.new("Square")
    box.Visible = false
    box.Color = Color3.new(1, 0, 0)
    box.Thickness = 2
    box.Filled = false
    esp.box = box
    
    -- Name
    local nameText = Drawing.new("Text")
    nameText.Visible = false
    nameText.Color = Color3.new(1, 1, 1)
    nameText.Size = 16
    nameText.Center = true
    nameText.Outline = true
    nameText.OutlineColor = Color3.new(0, 0, 0)
    esp.name = nameText
    
    -- Health
    local healthText = Drawing.new("Text")
    healthText.Visible = false
    healthText.Color = Color3.new(0, 1, 0)
    healthText.Size = 14
    healthText.Center = true
    healthText.Outline = true
    healthText.OutlineColor = Color3.new(0, 0, 0)
    esp.health = healthText
    
    -- Distance
    local distanceText = Drawing.new("Text")
    distanceText.Visible = false
    distanceText.Color = Color3.new(1, 1, 0)
    distanceText.Size = 14
    distanceText.Center = true
    distanceText.Outline = true
    distanceText.OutlineColor = Color3.new(0, 0, 0)
    esp.distance = distanceText
    
    espObjects[player] = esp
end

-- Удаление ESP
local function removeESP(player)
    if espObjects[player] then
        espObjects[player].box:Remove()
        espObjects[player].name:Remove()
        espObjects[player].health:Remove()
        espObjects[player].distance:Remove()
        espObjects[player] = nil
    end
end

-- Создаем для всех
for _, player in ipairs(players:GetPlayers()) do
    createESP(player)
end

players.PlayerAdded:Connect(createESP)
players.PlayerRemoving:Connect(removeESP)

-- Обновление
runService.RenderStepped:Connect(function()
    if not settings.enabled then
        for _, esp in pairs(espObjects) do
            esp.box.Visible = false
            esp.name.Visible = false
            esp.health.Visible = false
            esp.distance.Visible = false
        end
        return
    end
    
    for player, esp in pairs(espObjects) do
        local character = player.Character
        if not character then
            esp.box.Visible = false
            esp.name.Visible = false
            esp.health.Visible = false
            esp.distance.Visible = false
            continue
        end
        
        local head = character:FindFirstChild("Head")
        local torso = character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local rootPart = character:FindFirstChild("HumanoidRootPart") or torso
        
        if not head or not torso or not humanoid or humanoid.Health <= 0 or not rootPart then
            esp.box.Visible = false
            esp.name.Visible = false
            esp.health.Visible = false
            esp.distance.Visible = false
            continue
        end
        
        local headPos, headOnScreen = camera:WorldToViewportPoint(head.Position)
        local torsoPos, torsoOnScreen = camera:WorldToViewportPoint(torso.Position)
        
        local distance = (camera.CFrame.Position - rootPart.Position).Magnitude
        if distance > settings.maxDistance then
            esp.box.Visible = false
            esp.name.Visible = false
            esp.health.Visible = false
            esp.distance.Visible = false
            continue
        end
        
        if not headOnScreen and not torsoOnScreen then
            esp.box.Visible = false
            esp.name.Visible = false
            esp.health.Visible = false
            esp.distance.Visible = false
            continue
        end
        
        if not torsoOnScreen and headOnScreen then
            torsoPos = headPos
            torsoPos = Vector3.new(torsoPos.X, torsoPos.Y + 50, torsoPos.Z)
            torsoOnScreen = true
        end
        
        if not headOnScreen and torsoOnScreen then
            headPos = torsoPos
            headPos = Vector3.new(headPos.X, headPos.Y - 50, headPos.Z)
            headOnScreen = true
        end
        
        local headX, headY = headPos.X, headPos.Y
        local torsoX, torsoY = torsoPos.X, torsoPos.Y
        
        local boxWidth = 2500 / distance
        local boxHeight = 3500 / distance
        boxWidth = math.clamp(boxWidth, 40, 100)
        boxHeight = math.clamp(boxHeight, 60, 150)
        
        if settings.showBox then
            esp.box.Visible = true
            esp.box.Position = Vector2.new(torsoX - boxWidth/2, torsoY - boxHeight/2)
            esp.box.Size = Vector2.new(boxWidth, boxHeight)
        else
            esp.box.Visible = false
        end
        
        if settings.showName then
            esp.name.Visible = true
            esp.name.Position = Vector2.new(headX, headY - 40)
            esp.name.Text = player.Name
        else
            esp.name.Visible = false
        end
        
        if settings.showHealth then
            esp.health.Visible = true
            esp.health.Position = Vector2.new(headX, headY - 60)
            
            local healthPercent = humanoid.Health / humanoid.MaxHealth
            esp.health.Text = string.format("[%d/%d]", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))
            esp.health.Color = Color3.new(1 - healthPercent, healthPercent, 0)
        else
            esp.health.Visible = false
        end
        
        if settings.showDistance then
            esp.distance.Visible = true
            esp.distance.Position = Vector2.new(torsoX, torsoY + boxHeight/2 + 15)
            esp.distance.Text = math.floor(distance) .. "m"
        else
            esp.distance.Visible = false
        end
    end
end)

-- API
local ESP = {}

function ESP:Toggle()
    settings.enabled = not settings.enabled
    return settings.enabled
end

function ESP:ToggleBox()
    settings.showBox = not settings.showBox
    return settings.showBox
end

function ESP:ToggleName()
    settings.showName = not settings.showName
    return settings.showName
end

function ESP:ToggleHealth()
    settings.showHealth = not settings.showHealth
    return settings.showHealth
end

function ESP:ToggleDistance()
    settings.showDistance = not settings.showDistance
    return settings.showDistance
end

function ESP:SetMaxDistance(dist)
    settings.maxDistance = dist
end

function ESP:GetBoxState()
    return settings.showBox
end

function ESP:GetNameState()
    return settings.showName
end

function ESP:GetHealthState()
    return settings.showHealth
end

function ESP:GetDistanceState()
    return settings.showDistance
end

return ESP
