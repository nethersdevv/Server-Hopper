local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

-- Configuration et Sauvegarde
local filename = "MoonLoader_Config.json"
local config = { bind = "V" }

local function saveConfig()
    local success, content = pcall(function() return HttpService:JSONEncode(config) end)
    if success then writefile(filename, content) end
end

local function loadConfig()
    if isfile(filename) then
        local success, data = pcall(function() return HttpService:JSONDecode(readfile(filename)) end)
        if success and data and data.bind then config.bind = data.bind end
    end
end
loadConfig()

-- Fonction Server Hop (Recherche un nouveau serveur)
local function doServerHop()
    local servers = {}
    local success, result = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    
    if success and result and result.data then
        for _, v in pairs(result.data) do
            if v.playing < v.maxPlayers and v.id ~= game.JobId then
                table.insert(servers, v.id)
            end
        end
    end

    if #servers > 0 then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], Players.LocalPlayer)
    else
        -- Si aucun serveur trouvé, on tente un teleport classique
        TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
    end
end

-- Interface
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MoonLoader_V10"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.Enabled = false 

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 180)
Main.Position = UDim2.new(0.5, -130, 0.5, -90)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 15)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Thickness = 2
Stroke.Color = Color3.fromRGB(0, 120, 255)
Stroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = "MOON LOADER"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = Main

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, 0, 0, 20)
InfoLabel.Position = UDim2.new(0, 0, 0.85, 0)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "Appuie sur [K] pour masquer"
InfoLabel.TextColor3 = Color3.fromRGB(100, 100, 100)
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextSize = 10
InfoLabel.Parent = Main

local Container = Instance.new("Frame")
Container.Size = UDim2.new(0.9, 0, 0.5, 0)
Container.Position = UDim2.new(0.05, 0, 0.3, 0)
Container.BackgroundTransparency = 1
Container.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Parent = Container
UIList.Padding = UDim.new(0, 8)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center

local function createStyledButton(text, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 38)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 13
    Instance.new("UICorner").Parent = btn
    btn.Parent = Container
    return btn
end

local HopBtn = createStyledButton("CHANGE SERVER", Color3.fromRGB(20, 20, 30))
local BindBtn = createStyledButton("KEYBIND : " .. config.bind, Color3.fromRGB(0, 100, 200))

-- Logique Keybind et Toggle
local listening = false

HopBtn.MouseButton1Click:Connect(doServerHop)

BindBtn.MouseButton1Click:Connect(function()
    listening = true
    BindBtn.Text = "PRESS ANY KEY..."
    BindBtn.BackgroundColor3 = Color3.fromRGB(200, 100, 0)
end)

UserInputService.InputBegan:Connect(function(input, gpe)
    if input.KeyCode == Enum.KeyCode.K and not gpe then
        ScreenGui.Enabled = not ScreenGui.Enabled
    end

    if listening then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            config.bind = input.KeyCode.Name
            saveConfig()
            BindBtn.Text = "KEYBIND : " .. config.bind
            BindBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            listening = false
        end
    elseif not gpe then
        if input.KeyCode == Enum.KeyCode[config.bind] then
            doServerHop()
        end
    end
end)

-- Drag System
local dragging, dragStart, startPos
Main.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true dragStart = i.Position startPos = Main.Position end end)
UserInputService.InputChanged:Connect(function(i) if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then local delta = i.Position - dragStart Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end end)
