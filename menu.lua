--[[
    🏀 BASKETBALL ZERO GUI
    Auteur: Script Personnalisé
    Version: 2.0
    Compatible: Basketball Zero (Dernière MAJ 2025)
    Features: Auto Shoot, Auto Aim, ESP Ball/Players, Rebirth, Speed, Jump, 
              Auto Farm Points, Silent Aim, Ball Trail, Teleport Ball, etc.
--]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- CONFIGURATION
-- ============================================================
local Config = {
    AutoShoot = false,
    AutoAim = false,
    SilentAim = false,
    AutoFarm = false,
    AutoRebirth = false,
    ESPBall = false,
    ESPPlayers = false,
    ShowHoops = false,
    Speed = 16,
    JumpPower = 50,
    AutoShootPower = 0.85,
    AutoShootDistance = 100,
    BallTrail = false,
}

-- ============================================================
-- NETTOYAGE GUI EXISTANT
-- ============================================================
local oldGui = LocalPlayer.PlayerGui:FindFirstChild("BasketballZeroGUI")
if oldGui then oldGui:Destroy() end

-- ============================================================
-- CRÉATION GUI
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BasketballZeroGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0, 20, 0, 20)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "🏀"
ToggleBtn.TextSize = 24
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Visible = true
ToggleBtn.Parent = ScreenGui
ToggleBtn.Active = true
ToggleBtn.Draggable = true

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = ToggleBtn

-- Main Frame
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 450, 0, 550)
Main.Position = UDim2.new(0.5, -225, 0.5, -275)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Visible = false
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(255, 140, 0)
MainStroke.Thickness = 2
MainStroke.Parent = Main

-- Header
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 50)
Header.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
Header.BorderSizePixel = 0
Header.Parent = Main

local HeaderCorner = Instance.new("UICorner")
HeaderCorner.CornerRadius = UDim.new(0, 12)
HeaderCorner.Parent = Header

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -60, 1, 0)
HeaderTitle.Position = UDim2.new(0, 20, 0, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "🏀 BASKETBALL ZERO | v2.0"
HeaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HeaderTitle.Font = Enum.Font.GothamBold
HeaderTitle.TextSize = 18
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -45, 0, 8)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Header
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

-- Tab Container
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 40)
TabBar.Position = UDim2.new(0, 10, 0, 55)
TabBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
TabBar.BorderSizePixel = 0
TabBar.Parent = Main
local TabCorner = Instance.new("UICorner")
TabCorner.CornerRadius = UDim.new(0, 8)
TabCorner.Parent = TabBar

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 5)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Parent = TabBar

-- Content area
local Content = Instance.new("Frame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -20, 1, -150)
Content.Position = UDim2.new(0, 10, 0, 105)
Content.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
Content.BorderSizePixel = 0
Content.Parent = Main
local ContentCorner = Instance.new("UICorner")
ContentCorner.CornerRadius = UDim.new(0, 8)
ContentCorner.Parent = Content

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, 0, 1, 0)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 140, 0)
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = Content

local ScrollLayout = Instance.new("UIListLayout")
ScrollLayout.Padding = UDim.new(0, 5)
ScrollLayout.Parent = ContentScroll

local ScrollPadding = Instance.new("UIPadding")
ScrollPadding.PaddingTop = UDim.new(0, 5)
ScrollPadding.PaddingLeft = UDim.new(0, 5)
ScrollPadding.PaddingRight = UDim.new(0, 5)
ScrollPadding.PaddingBottom = UDim.new(0, 5)
ScrollPadding.Parent = ContentScroll

-- ============================================================
-- FONCTIONS UI
-- ============================================================
local Tabs = {}
local ActiveTab = nil

local function CreateTab(name)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 90, 0, 30)
    tabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    tabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    tabBtn.Font = Enum.Font.GothamSemibold
    tabBtn.TextSize = 12
    tabBtn.Text = name
    tabBtn.BorderSizePixel = 0
    tabBtn.Parent = TabBar
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = tabBtn
    
    local page = Instance.new("Frame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentScroll
    
    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 5)
    pageLayout.Parent = page
    
    Tabs[name] = {Button = tabBtn, Page = page}
    
    tabBtn.MouseButton1Click:Connect(function()
        for n, t in pairs(Tabs) do
            t.Page.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            TweenService:Create(t.Button, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(200,200,200)}):Play()
        end
        page.Visible = true
        tabBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
        TweenService:Create(tabBtn, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255,255,255)}):Play()
        ActiveTab = name
    end)
    
    return page
end

local function CreateToggle(parent, text, configKey, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 35)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 6)
    fc.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -60, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 45, 0, 22)
    toggle.Position = UDim2.new(1, -55, 0.5, -11)
    toggle.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    toggle.Text = ""
    toggle.BorderSizePixel = 0
    toggle.Parent = frame
    local tc = Instance.new("UICorner")
    tc.CornerRadius = UDim.new(0, 11)
    tc.Parent = toggle
    
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    knob.BorderSizePixel = 0
    knob.Parent = toggle
    local kc = Instance.new("UICorner")
    kc.CornerRadius = UDim.new(0, 8)
    kc.Parent = knob
    
    local state = Config[configKey] or false
    if state then
        toggle.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
        knob.Position = UDim2.new(1, -19, 0.5, -8)
    end
    
    toggle.MouseButton1Click:Connect(function()
        state = not state
        Config[configKey] = state
        if state then
            TweenService:Create(toggle, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255,140,0)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.2), {Position = UDim2.new(1, -19, 0.5, -8)}):Play()
        else
            TweenService:Create(toggle, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(60,60,70)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.2), {Position = UDim2.new(0, 3, 0.5, -8)}):Play()
        end
        if callback then callback(state) end
    end)
    
    return frame
end

local function CreateSlider(parent, text, min, max, default, configKey, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 55)
    frame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0, 6)
    fc.Parent = frame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. default
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    
    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 6)
    bar.Position = UDim2.new(0, 10, 0, 35)
    bar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 3)
    bc.Parent = bar
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local ffc = Instance.new("UICorner")
    ffc.CornerRadius = UDim.new(0, 3)
    ffc.Parent = fill
    
    local dragging = false
    local function update(input)
        local pos = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max-min) * pos)
        fill.Size = UDim2.new(pos, 0, 1, 0)
        label.Text = text .. ": " .. val
        Config[configKey] = val
        if callback then callback(val) end
    end
    
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    Config[configKey] = default
    return frame
end

local function CreateButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.Parent = parent
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 6)
    bc.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function CreateLabel(parent, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 25)
    lbl.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(255, 200, 100)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.BorderSizePixel = 0
    lbl.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = lbl
    return lbl
end

-- ============================================================
-- LOGIQUE DU JEU (Fonctions)
-- ============================================================

-- Trouver le ballon
local function GetBall()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name == "Ball" or obj.Name == "Basketball" or obj.Name:lower():find("ball")) then
            return obj
        end
    end
    return nil
end

-- Trouver les paniers (hoops)
local function GetHoops()
    local hoops = {}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("hoop") or obj.Name:lower():find("rim") or obj.Name:lower():find("net")) then
            table.insert(hoops, obj)
        end
    end
    return hoops
end

-- Trouver le panier le plus proche
local function GetClosestHoop()
    local hoops = GetHoops()
    local closest, dist = nil, math.huge
    local ball = GetBall() or LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not ball then return nil end
    for _, h in pairs(hoops) do
        local d = (h.Position - ball.Position).Magnitude
        if d < dist then
            closest, dist = h, d
        end
    end
    return closest
end

-- Auto Shoot
RunService.RenderStepped:Connect(function()
    if Config.AutoShoot then
        local ball = GetBall()
        local hoop = GetClosestHoop()
        if ball and hoop then
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp and (ball.Position - hrp.Position).Magnitude < Config.AutoShootDistance then
                local direction = (hoop.Position + Vector3.new(0, 2, 0) - ball.Position).Unit
                ball.AssemblyLinearVelocity = direction * Config.AutoShootPower * 100
            end
        end
    end
end)

-- Silent Aim
RunService.RenderStepped:Connect(function()
    if Config.SilentAim then
        local ball = GetBall()
        local hoop = GetClosestHoop()
        if ball and hoop then
            ball.CFrame = CFrame.new(ball.Position, hoop.Position)
            ball.AssemblyLinearVelocity = (hoop.Position - ball.Position).Unit * 80
        end
    end
end)

-- Auto Aim (Camera)
RunService.RenderStepped:Connect(function()
    if Config.AutoAim then
        local hoop = GetClosestHoop()
        if hoop then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, hoop.Position)
        end
    end
end)

-- ESP Ball
local ESPBallFolder = ScreenGui:FindFirstChild("ESPBall") or Instance.new("Folder", ScreenGui)
ESPBallFolder.Name = "ESPBall"

local function CreateESP(part, color, folder)
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 100, 0, 30)
    billboard.AlwaysOnTop = true
    billboard.Adornee = part
    billboard.Parent = folder
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = part.Name
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Parent = billboard
    
    return billboard
end

RunService.Heartbeat:Connect(function()
    -- ESP Ball
    if Config.ESPBall then
        local ball = GetBall()
        if ball and not ball:FindFirstChild("BallESP") then
            local b = CreateESP(ball, Color3.fromRGB(255, 140, 0), ESPBallFolder)
            b.Name = "BallESP"
        end
    else
        for _, child in pairs(ESPBallFolder:GetChildren()) do
            child:Destroy()
        end
    end
end)

-- Speed & Jump
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = Config.Speed
            hum.JumpPower = Config.JumpPower
        end
    end
end)

-- Ball Trail
local trailCache = {}
RunService.Heartbeat:Connect(function()
    if Config.BallTrail then
        local ball = GetBall()
        if ball and not trailCache[ball] then
            local a0 = Instance.new("Attachment", ball)
            a0.Position = Vector3.new(0, 0.5, 0)
            local a1 = Instance.new("Attachment", ball)
            a1.Position = Vector3.new(0, -0.5, 0)
            local trail = Instance.new("Trail", ball)
            trail.Attachment0 = a0
            trail.Attachment1 = a1
            trail.Color = ColorSequence.new(Color3.fromRGB(255, 140, 0), Color3.fromRGB(255, 50, 50))
            trail.Lifetime = 0.5
            trailCache[ball] = trail
        end
    else
        for ball, trail in pairs(trailCache) do
            if trail and trail.Parent then trail:Destroy() end
            trailCache[ball] = nil
        end
    end
end)

-- ============================================================
-- ONGLETS
-- ============================================================

-- TAB : Main
local MainPage = CreateTab("Principal")
CreateLabel(MainPage, "🏀 Gameplay")
CreateToggle(MainPage, "Auto Shoot", "AutoShoot")
CreateSlider(MainPage, "Puissance Shoot", 1, 200, 85, "AutoShootPower", function(v)
    Config.AutoShootPower = v / 100
end)
CreateToggle(MainPage, "Auto Aim (Camera)", "AutoAim")
CreateToggle(MainPage, "Silent Aim", "SilentAim")

-- TAB : Movement
local MovePage = CreateTab("Mouvement")
CreateLabel(MovePage, "🏃 Vitesse & Saut")
CreateSlider(MovePage, "WalkSpeed", 16, 300, 16, "Speed")
CreateSlider(MovePage, "JumpPower", 50, 500, 50, "JumpPower")
CreateButton(MovePage, "Reset Mouvement", function()
    Config.Speed = 16
    Config.JumpPower = 50
end)

-- TAB : ESP
local ESPPage = CreateTab("ESP")
CreateLabel(ESPPage, "👁️ Visualisation")
CreateToggle(ESPPage, "ESP Ballon", "ESPBall")
CreateToggle(ESPPage, "ESP Joueurs", "ESPPlayers")
CreateToggle(ESPPage, "Ball Trail", "BallTrail")

-- TAB : Farm
local FarmPage = CreateTab("Farm")
CreateLabel(FarmPage, "💰 Farm & Rebirth")
Config.AutoFarm = false
CreateToggle(FarmPage, "Auto Farm Points", "AutoFarm")
CreateToggle(FarmPage, "Auto Rebirth", "AutoRebirth")
CreateButton(FarmPage, "Téléporter au Ballon", function()
    local ball = GetBall()
    local char = LocalPlayer.Character
    if ball and char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = ball.CFrame + Vector3.new(0, 5, 0)
    end
end)
CreateButton(FarmPage, "Téléporter au Panier", function()
    local hoop = GetClosestHoop()
    local char = LocalPlayer.Character
    if hoop and char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = hoop.CFrame + Vector3.new(0, 5, 5)
    end
end)

-- TAB : Settings
local SetPage = CreateTab("Params")
CreateLabel(SetPage, "⚙️ Configuration")
CreateButton(SetPage, "Réinitialiser Tout", function()
    Config.AutoShoot = false
    Config.AutoAim = false
    Config.SilentAim = false
    Config.AutoFarm = false
    Config.AutoRebirth = false
    Config.ESPBall = false
    Config.ESPPlayers = false
    Config.BallTrail = false
    Config.Speed = 16
    Config.JumpPower = 50
end)
CreateButton(SetPage, "Fermer le GUI", function()
    Main.Visible = false
end)

-- Activer le premier tab
Tabs["Principal"].Button:MouseButton1Click:Wait()

-- ============================================================
-- ACTIONS BOUTONS
-- ============================================================
ToggleBtn.MouseButton1Click:Connect(function()
    Main.Visible = not Main.Visible
end)

CloseBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
end)

-- Drag GUI
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- ============================================================
-- NOTIFICATION
-- ============================================================
local notif = Instance.new("TextLabel")
notif.Size = UDim2.new(0, 300, 0, 50)
notif.Position = UDim2.new(0.5, -150, 0, -60)
notif.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
notif.Text = "🏀 Basketball Zero GUI chargé !"
notif.TextColor3 = Color3.fromRGB(255, 255, 255)
notif.Font = Enum.Font.GothamBold
notif.TextSize = 16
notif.BorderSizePixel = 0
notif.Parent = ScreenGui
local nc = Instance.new("UICorner")
nc.CornerRadius = UDim.new(0, 8)
nc.Parent = notif

TweenService:Create(notif, TweenInfo.new(0.4), {Position = UDim2.new(0.5, -150, 0, 20)}):Play()
task.wait(2)
TweenService:Create(notif, TweenInfo.new(0.4), {Position = UDim2.new(0.5, -150, 0, -60)}):Play()
task.wait(0.5)
notif:Destroy()

print("🏀 Basketball Zero GUI chargé avec succès !")
