-- // AENSGHOS HUB V52 - ULTIMATE EDITION (Trigger Bot Basılı Tut)
-- // Rainbow ESP, Görünür FOV, Rejoin, FPS Boost ve Trigger Bot (Basılı Tut)

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Lighting = game:GetService("Lighting")
local VirtualInput = game:GetService("VirtualInputManager")

-- // GLOBAL AYARLAR
getgenv().Config = {
    Aimbot = false,
    AimbotKey = Enum.UserInputType.MouseButton2,
    FOVSize = 150,
    ShowFOV = false,
    Smoothness = 0.5,
    TeamCheck = true,
    
    -- Trigger Bot
    TriggerBot = false,
    
    -- ESP Ayarları
    EspFill = false,
    EspBox = false,
    EspName = false,
    EspRainbow = false,
    EspColor = Color3.fromRGB(255, 0, 0),
    
    -- Oyuncu
    WalkSpeed = 16,
    JumpPower = 50
}

-- // DRAWING API (FOV ÇEMBERİ İÇİN)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 60
FOVCircle.Filled = false
FOVCircle.Transparency = 1
FOVCircle.Radius = getgenv().Config.FOVSize
FOVCircle.Color = Color3.fromRGB(255, 255, 255)

-- // TRIGGER BOT İÇİN BASILI TUTMA DURUMU
local triggerHolding = false

-- // FONKSİYONLAR

-- 1. RENK YÖNETİMİ (RAINBOW LOOP)
local function GetCurrentColor()
    if getgenv().Config.EspRainbow then
        local hue = tick() % 5 / 5
        return Color3.fromHSV(hue, 1, 1)
    else
        return getgenv().Config.EspColor
    end
end

-- 2. HEDEF BUL (AIMBOT VE TRIGGER BOT İÇİN)
local function GetTarget()
    local target = nil
    local shortestDist = getgenv().Config.FOVSize
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            if getgenv().Config.TeamCheck and v.Team == LocalPlayer.Team then continue end
            
            local pos, onScreen = Camera:WorldToScreenPoint(v.Character.Head.Position)
            if onScreen then
                local dist = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    target = v.Character.Head
                end
            end
        end
    end
    return target
end

-- 3. TRIGGER BOT (BASILI TUT)
local function CheckTrigger()
    if not getgenv().Config.TriggerBot then
        -- Trigger kapalıysa ve hâlâ basılıysa bırak
        if triggerHolding then
            VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            triggerHolding = false
        end
        return
    end
    
    local target = GetTarget()
    if target then
        -- Hedef varsa ve henüz basılı değilse bas
        if not triggerHolding then
            VirtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
            triggerHolding = true
        end
    else
        -- Hedef yoksa ve basılıysa bırak
        if triggerHolding then
            VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            triggerHolding = false
        end
    end
end

-- 4. ESP YÖNETİCİSİ
local function UpdateESP()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local root = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            
            local isTeammate = (getgenv().Config.TeamCheck and player.Team == LocalPlayer.Team)
            
            if root and head and not isTeammate then
                local currentColor = GetCurrentColor()
                
                -- A) Highlight
                local high = char:FindFirstChild("AensHighlight")
                if getgenv().Config.EspFill then
                    if not high then
                        high = Instance.new("Highlight", char)
                        high.Name = "AensHighlight"
                    end
                    high.FillColor = currentColor
                    high.OutlineColor = Color3.fromRGB(255, 255, 255)
                    high.FillTransparency = 0.5
                    high.OutlineTransparency = 0
                else
                    if high then high:Destroy() end
                end

                -- B) Box & Name
                local bg = root:FindFirstChild("AensGui")
                if getgenv().Config.EspBox or getgenv().Config.EspName then
                    if not bg then
                        bg = Instance.new("BillboardGui", root)
                        bg.Name = "AensGui"
                        bg.Size = UDim2.new(4, 0, 5.5, 0)
                        bg.StudsOffset = Vector3.new(0, 0, 0)
                        bg.AlwaysOnTop = true
                        
                        local box = Instance.new("Frame", bg)
                        box.Name = "BoxFrame"
                        box.Size = UDim2.new(1, 0, 1, 0)
                        box.BackgroundTransparency = 1
                        local stroke = Instance.new("UIStroke", box)
                        stroke.Name = "BoxStroke"
                        stroke.Thickness = 1.5
                    
                        local txt = Instance.new("TextLabel", bg)
                        txt.Name = "NameLabel"
                        txt.Size = UDim2.new(1, 0, 1, 0)
                        txt.Position = UDim2.new(0, 0, -0.5, 0)
                        txt.BackgroundTransparency = 1
                        txt.TextColor3 = Color3.new(1, 1, 1)
                        txt.TextStrokeTransparency = 0
                    end
                    
                    local boxFrame = bg:FindFirstChild("BoxFrame")
                    local nameLabel = bg:FindFirstChild("NameLabel")
                    
                    if getgenv().Config.EspBox then
                        boxFrame.Visible = true
                        boxFrame.BoxStroke.Color = currentColor
                    else
                        boxFrame.Visible = false
                    end
                    
                    if getgenv().Config.EspName then
                        nameLabel.Visible = true
                        nameLabel.Text = player.Name .. "\n[" .. math.floor((root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude) .. "m]"
                    else
                        nameLabel.Visible = false
                    end
                else
                    if bg then bg:Destroy() end
                end
            else
                if char:FindFirstChild("AensHighlight") then char.AensHighlight:Destroy() end
                if char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart:FindFirstChild("AensGui") then char.HumanoidRootPart.AensGui:Destroy() end
            end
        end
    end
end

-- // ANA DÖNGÜ
RunService.RenderStepped:Connect(function()
    -- FOV Çemberi
    FOVCircle.Position = UserInputService:GetMouseLocation()
    FOVCircle.Radius = getgenv().Config.FOVSize
    FOVCircle.Visible = getgenv().Config.ShowFOV
    if getgenv().Config.EspRainbow then
        FOVCircle.Color = GetCurrentColor()
    else
        FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    end
    
    -- Aimbot
    if getgenv().Config.Aimbot and UserInputService:IsMouseButtonPressed(getgenv().Config.AimbotKey) then
        local target = GetTarget()
        if target then
            local current = Camera.CFrame
            local goal = CFrame.new(Camera.CFrame.Position, target.Position)
            Camera.CFrame = current:Lerp(goal, getgenv().Config.Smoothness)
        end
    end
    
    -- Trigger Bot (Basılı Tut)
    CheckTrigger()
    
    -- ESP
    UpdateESP()
end)

-- // HIZ/ZIPLAMA SABİTLEME
RunService.Stepped:Connect(function()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = getgenv().Config.WalkSpeed
        LocalPlayer.Character.Humanoid.JumpPower = getgenv().Config.JumpPower
    end
end)

-- // ARAYÜZ (UI)
local Window = Rayfield:CreateWindow({
    Name = "Aensghos V52 | Ultimate",
    LoadingTitle = "Yükleniyor...",
    LoadingSubtitle = "by Aensghos",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

local TabCombat = Window:CreateTab("Savaş", 4483362458)
local TabVisual = Window:CreateTab("Görsel", 4483362458)
local TabMisc = Window:CreateTab("Diğer", 4483362458)

-- ### SAVAŞ SEKMESİ ###
TabCombat:CreateToggle({
    Name = "Aimbot (Sağ Tık)",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.Aimbot = v end,
})

TabCombat:CreateSlider({
    Name = "Aimbot Alanı (FOV)",
    Range = {50, 600},
    Increment = 10,
    CurrentValue = 150,
    Callback = function(v) getgenv().Config.FOVSize = v end,
})

TabCombat:CreateToggle({
    Name = "FOV Çemberini Göster",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.ShowFOV = v end,
})

TabCombat:CreateToggle({
    Name = "Takım Arkadaşına Sıkma (TeamCheck)",
    CurrentValue = true,
    Callback = function(v) getgenv().Config.TeamCheck = v end,
})

-- TRIGGER BOT (Basılı Tut)
TabCombat:CreateToggle({
    Name = "Trigger Bot (Basılı Tut - Hedef Ölene Kadar)",
    CurrentValue = false,
    Callback = function(v) 
        getgenv().Config.TriggerBot = v
        -- Kapatıldığında basılı tuşu bırak
        if not v and triggerHolding then
            VirtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
            triggerHolding = false
        end
    end,
})

-- ### GÖRSEL SEKMESİ ###
TabVisual:CreateSection("ESP Tipleri")

TabVisual:CreateToggle({
    Name = "Karakteri Kapla (Highlight/Fill)",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.EspFill = v end,
})

TabVisual:CreateToggle({
    Name = "Kutu (Box) ESP",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.EspBox = v end,
})

TabVisual:CreateToggle({
    Name = "İsim (Name) ESP",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.EspName = v end,
})

TabVisual:CreateSection("Renk Ayarları")

TabVisual:CreateToggle({
    Name = "Rainbow (Gökkuşağı) Modu",
    CurrentValue = false,
    Callback = function(v) getgenv().Config.EspRainbow = v end,
})

TabVisual:CreateColorPicker({
    Name = "Sabit ESP Rengi",
    Color = Color3.fromRGB(255, 0, 0),
    Callback = function(v) getgenv().Config.EspColor = v end,
})

-- ### DİĞER ###
TabMisc:CreateSection("Oyuncu")

TabMisc:CreateSlider({
    Name = "Hız (WalkSpeed)",
    Range = {16, 250},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(v) 
        getgenv().Config.WalkSpeed = v 
        if LocalPlayer.Character then LocalPlayer.Character.Humanoid.WalkSpeed = v end
    end,
})

TabMisc:CreateSlider({
    Name = "Zıplama (JumpPower)",
    Range = {50, 400},
    Increment = 1,
    CurrentValue = 50,
    Callback = function(v) 
        getgenv().Config.JumpPower = v 
        if LocalPlayer.Character then LocalPlayer.Character.Humanoid.JumpPower = v end
    end,
})

TabMisc:CreateSection("Sistem")

TabMisc:CreateButton({
    Name = "FPS Boost (Dokuları Sil)",
    Callback = function()
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not v:IsA("MeshPart") then
                v.Material = Enum.Material.SmoothPlastic
                v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then
                v:Destroy()
            end
        end
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Rayfield:Notify({Title = "Başarılı", Content = "FPS Boost Aktif!", Duration = 2})
    end,
})

TabMisc:CreateButton({
    Name = "Rejoin (Tekrar Gir)",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end,
})

TabMisc:CreateButton({
    Name = "Server Hop (Başka Sunucu)",
    Callback = function()
        local Http = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"
        local _place = game.PlaceId
        local _servers = Api.._place.."/servers/Public?sortOrder=Asc&limit=100"
        
        local function ListServers(cursor)
           local Raw = game:HttpGet(_servers .. ((cursor and "&cursor="..cursor) or ""))
           return Http:JSONDecode(Raw)
        end
        
        local Server, Next; repeat
           local Servers = ListServers(Next)
           Server = Servers.data[1]
           Next = Servers.nextPageCursor
        until Server
        
        TPS:TeleportToPlaceInstance(_place, Server.id, LocalPlayer)
    end,
})

Rayfield:Notify({Title = "V52 Aktif", Content = "Trigger Bot (Basılı Tut), Rainbow, FOV ve Yeni ESP Yüklendi!", Duration = 3})
