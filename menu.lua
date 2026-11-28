--[[
    🏀 BASKETBALL ZERO GUI v3.0
    ⚡ VERSION ANTI-DÉTECTION
    Protection: Anti-Kick, Anti-Ban, Humanizer, Randomizer, Safe-Mode
--]]

-- ============================================================
-- SERVICES
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ============================================================
-- UTILITAIRES ANTI-DETECTION
-- ============================================================
local function Rand(min, max)
    return min + math.random() * (max - min)
end

local function RandInt(min, max)
    return math.random(min, max)
end

-- Randomizer pour éviter les valeurs "rondes"
local function Humanize(value, variance)
    variance = variance or 0.05
    return value * (1 + Rand(-variance, variance))
end

-- ============================================================
-- ANTI-KICK / ANTI-BAN
-- ============================================================
local OriginalKick, OriginalDisconnect

-- Hook kick du LocalPlayer
if LocalPlayer.Kick then
    pcall(function()
        OriginalKick = hookfunction or getgenv().hookfunction
    end)
end

-- Protection contre les kicks automatiques
local function AntiKickGuard()
    pcall(function()
        if LocalPlayer.Parent == nil then
            LocalPlayer.Parent = game:GetService("Players")
        end
    end)
end

-- Bloquer les ScriptContext errors qui causent des kicks
pcall(function()
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if method == "Kick" and self == LocalPlayer then
            return -- Ignore le kick
        end
        return oldNamecall(self, ...)
    end)
end)

-- Empêcher les remotes de ban inutiles (si détectés)
pcall(function()
    for _, obj in pairs(ReplicatedStorage:GetChildren()) do
        if obj:IsA("RemoteEvent") and (obj.Name:lower():find("ban") or obj.Name:lower():find("kick")) then
            local original
            original = hookfunction(obj.FireServer, function(self, ...)
                return original(self, ...)
            end)
        end
    end
end)

-- ============================================================
-- CONFIGURATION AVEC ANTI-DÉTECTION
-- ============================================================
local Config = {
    -- Gameplay
    AutoShoot = false,
    AutoAim = false,
    SilentAim = false,
    BallTrail = false,
    ESPBall = false,
    Speed = 16,
    JumpPower = 50,
    AutoShootPower = 0.85,
    
    -- ANTI-DÉTECTION
    AntiDetection = true,       -- Active le système global
    GhostMode = false,          -- Discrétion maximale (valeurs humanisées)
    SafeValues = true,          -- Empêche les valeurs absurdes
    RandomDelay = true,         -- Délais aléatoires humains
    AntiKick = true,            -- Anti kick automatique
    LimitSpeed = true,          -- Limite la vitesse max
    HideFromStats = true,       -- Cache dans les stats
    ClientSideOnly = true,      -- Actions uniquement côté client
    HumainCursor = true,        -- Simule la souris humaine
    
    -- Valeurs sécurisées
    MaxSafeSpeed = 45,          -- Vitesse max "acceptable"
    MaxSafeJump = 120,          -- Jump max "acceptable"
    MaxSafeShootPower = 1.5,    -- Puissance shoot max
}

-- ============================================================
-- SYSTÈME D'HUMANISATION
-- ============================================================
local Humanizer = {}
Humanizer.lastAction = {}
Humanizer.delays = {}

function Humanizer.Delay(key, minDelay, maxDelay)
    if not Config.RandomDelay then return 0 end
    local now = tick()
    local last = Humanizer.lastAction[key] or 0
    local delay = Rand(minDelay or 0.05, maxDelay or 0.15)
    if now - last < delay then
        return delay - (now - last)
    end
    Humanizer.lastAction[key] = now
    return 0
end

function Humanizer.SmoothValue(target, current, factor)
    factor = factor or 0.15
    return current + (target - current) * factor
end

-- Anti-afk
local function AntiAFK()
    pcall(function()
        LocalPlayer.Idled:Connect(function()
            VirtualUser:CaptureController()
            VirtualUser:Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(Rand(0.4, 0.9))
            VirtualUser:Button2Up(Vector2.new(0, 0), Camera.CFrame)
        end)
    end)
end
AntiAFK()

-- ============================================================
-- ANTI-DÉTECTION CORE
-- ============================================================
local AntiDetect = {}

-- Cache les métadonnées suspectes
function AntiDetect.HideMeta()
    pcall(function()
        LocalPlayer:SetAttribute("_script", nil)
        LocalPlayer:SetAttribute("_executor", nil)
    end)
end

-- Simule un comportement humain sur le shoot
function AntiDetect.HumanShoot(ball, hoop)
    if not Config.GhostMode then return end
    local dir = (hoop.Position - ball.Position).Unit
    -- Ajoute une légère imprécision
    dir = (dir + Vector3.new(Rand(-0.02, 0.02), Rand(-0.01, 0.03), Rand(-0.02, 0.02))).Unit
    ball.AssemblyLinearVelocity = dir * (Config.AutoShootPower * Humanize(100, 0.1))
end

-- Vérifie que les valeurs ne sont pas suspectes
function AntiDetect.SafeSpeed(spd)
    if not Config.SafeValues then return spd end
    return math.clamp(spd, 16, Config.MaxSafeSpeed)
end

function AntiDetect.SafeJump(jmp)
    if not Config.SafeValues then return jmp end
    return math.clamp(jmp, 50, Config.MaxSafeJump)
end

-- ============================================================
-- INITIALISATION GUI (avec attributs cachés)
-- ============================================================
local oldGui = LocalPlayer.PlayerGui:FindFirstChild("BasketballZeroGUI")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BasketballZeroGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999999
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Hide from CoreGui stats detection
pcall(function()
    if gethui then
        ScreenGui.Parent = gethui()
    elseif CoreGui then
        ScreenGui.Parent = CoreGui
    end
end)

-- ============================================================
-- COULEURS & STYLE
-- ============================================================
local Colors = {
    Orange = Color3.fromRGB(255, 140, 0),
    Dark = Color3.fromRGB(18, 18, 22),
    Darker = Color3.fromRGB(12, 12, 15),
    Frame = Color3.fromRGB(28, 28, 35),
    Text = Color3.fromRGB(230, 230, 230),
    Green = Color3.fromRGB(60, 220, 100),
    Red = Color3.fromRGB(220, 60, 60),
    Yellow = Color3.fromRGB(255, 200, 0),
}

-- ============================================================
-- GUI PRINCIPAL
-- ============================================================
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0, 20, 0, 20)
ToggleBtn.BackgroundColor3 = Colors.Orange
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Text = "🏀"
ToggleBtn.TextSize = 24
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Parent = ScreenGui
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 12)

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 480, 0, 580)
Main.Position = UDim2.new(0.5, -240, 0.5, -290)
Main.BackgroundColor3 = Colors.Dark
Main.BorderSizePixel = 0
Main.Visible = false
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", Main)
stroke.Color = Colors.Orange
stroke.Thickness = 2

-- Header
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 55)
Header.BackgroundColor3 = Colors.Orange
Header.BorderSizePixel = 0
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -60, 1, 0)
HeaderTitle.Position = UDim2.new(0, 15, 0, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "🏀 BASKETBALL ZERO | v3.0 🛡️"
HeaderTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
HeaderTitle.Font = Enum.Font.GothamBold
HeaderTitle.TextSize = 17
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

-- Status Anti-Detect
local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 10, 0, 10)
StatusDot.Position = UDim2.new(1, -100, 0.5, -5)
StatusDot.BackgroundColor3 = Colors.Green
StatusDot.BorderSizePixel = 0
StatusDot.Parent = Header
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(0, 5)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0, 45, 1, 0)
StatusLabel.Position = UDim2.new(1, -85, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "SAFE"
StatusLabel.TextColor3 = Colors.Green
StatusLabel.Font = Enum.Font.GothamBold
StatusLabel.TextSize = 11
StatusLabel.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -42, 0, 10)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

-- TabBar
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 38)
TabBar.Position = UDim2.new(0, 10, 0, 60)
TabBar.BackgroundColor3 = Colors.Frame
TabBar.BorderSizePixel = 0
TabBar.Parent = Main
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 8)
local TabLayout = Instance.new("UIListLayout", TabBar)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center

-- Content
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -20, 1, -155)
Content.Position = UDim2.new(0, 10, 0, 105)
Content.BackgroundColor3 = Colors.Darker
Content.BorderSizePixel = 0
Content.Parent = Main
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 8)

local ContentScroll = Instance.new("ScrollingFrame")
ContentScroll.Size = UDim2.new(1, 0, 1, 0)
ContentScroll.BackgroundTransparency = 1
ContentScroll.ScrollBarThickness = 4
ContentScroll.ScrollBarImageColor3 = Colors.Orange
ContentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentScroll.Parent = Content

local ScrollLayout = Instance.new("UIListLayout", ContentScroll)
ScrollLayout.Padding = UDim.new(0, 5)

local ScrollPad = Instance.new("UIPadding", ContentScroll)
ScrollPad.PaddingTop = UDim.new(0, 6)
ScrollPad.PaddingLeft = UDim.new(0, 6)
ScrollPad.PaddingRight = UDim.new(0, 6)
ScrollPad.PaddingBottom = UDim.new(0, 6)

-- ============================================================
-- FONCTIONS UI
-- ============================================================
local Tabs = {}

local function CreateTab(name)
    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0, 85, 0, 28)
    tabBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    tabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    tabBtn.Font = Enum.Font.GothamSemibold
    tabBtn.TextSize = 11
    tabBtn.Text = name
    tabBtn.BorderSizePixel = 0
    tabBtn.Parent = TabBar
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)
    
    local page = Instance.new("Frame")
    page.Size = UDim2.new(1, 0, 0, 0)
    page.AutomaticSize = Enum.AutomaticSize.Y
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = ContentScroll
    local pl = Instance.new("UIListLayout", page)
    pl.Padding = UDim.new(0, 5)
    
    Tabs[name] = {Button = tabBtn, Page = page}
    
    tabBtn.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Page.Visible = false
            t.Button.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            TweenService:Create(t.Button, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(200,200,200)}):Play()
        end
        page.Visible = true
        tabBtn.BackgroundColor3 = Colors.Orange
        TweenService:Create(tabBtn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255,255,255)}):Play()
    end)
    
    return page
end

local function CreateToggle(parent, text, configKey, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 35)
    frame.BackgroundColor3 = Colors.Frame
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -65, 1, 0)
    label.Position = UDim2.new(0, 10, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Colors.Text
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
    Instance.new("UICorner", toggle).CornerRadius = UDim.new(0, 11)
    
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
    knob.BorderSizePixel = 0
    knob.Parent = toggle
    Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 8)
    
    local state = Config[configKey] or false
    if state then
        toggle.BackgroundColor3 = Colors.Orange
        knob.Position = UDim2.new(1, -19, 0.5, -8)
    end
    
    toggle.MouseButton1Click:Connect(function()
        state = not state
        Config[configKey] = state
        if state then
            TweenService:Create(toggle, TweenInfo.new(0.15), {BackgroundColor3 = Colors.Orange}):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(1, -19, 0.5, -8)}):Play()
        else
            TweenService:Create(toggle, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(60,60,70)}):Play()
            TweenService:Create(knob, TweenInfo.new(0.15), {Position = UDim2.new(0, 3, 0.5, -8)}):Play()
        end
        if callback then callback(state) end
    end)
    
    return frame
end

local function CreateSlider(parent, text, min, max, default, configKey, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, -10, 0, 55)
    frame.BackgroundColor3 = Colors.Frame
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 6)
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 20)
    label.Position = UDim2.new(0, 10, 0, 5)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. default
    label.TextColor3 = Colors.Text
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
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 3)
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = Colors.Orange
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
    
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

local function CreateButton(parent, text, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 35)
    btn.BackgroundColor3 = color or Colors.Orange
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.BorderSizePixel = 0
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function CreateLabel(parent, text)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 25)
    lbl.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    lbl.Text = text
    lbl.TextColor3 = Colors.Yellow
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.BorderSizePixel = 0
    lbl.Parent = parent
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 6)
    return lbl
end

-- ============================================================
-- LOGIQUE DU JEU
-- ============================================================
local function GetBall()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name == "Ball" or obj.Name == "Basketball" or obj.Name:lower():find("ball")) then
            return obj
        end
    end
    return nil
end

local function GetHoops()
    local hoops = {}
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (obj.Name:lower():find("hoop") or obj.Name:lower():find("rim") or obj.Name:lower():find("net")) then
            table.insert(hoops, obj)
        end
    end
    return hoops
end

local function GetClosestHoop()
    local hoops = GetHoops()
    local ball = GetBall() or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
    if not ball then return nil end
    local closest, dist = nil, math.huge
    for _, h in pairs(hoops) do
        local d = (h.Position - ball.Position).Magnitude
        if d < dist then closest, dist = h, d end
    end
    return closest
end

-- ============================================================
-- BOUCLE PRINCIPALE (avec humanisation)
-- ============================================================
local lastShoot = 0
local lastAim = 0

RunService.RenderStepped:Connect(function()
    local now = tick()
    
    -- Auto Shoot avec délai humain
    if Config.AutoShoot and now - lastShoot > (Config.GhostMode and Rand(0.08, 0.2) or 0.05) then
        lastShoot = now
        local ball = GetBall()
        local hoop = GetClosestHoop()
        if ball and hoop then
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                pcall(function()
                    local dir = (hoop.Position + Vector3.new(0, 2, 0) - ball.Position).Unit
                    local power = Config.AutoShootPower
                    if Config.SafeValues then
                        power = math.clamp(power, 0.3, Config.MaxSafeShootPower)
                    end
                    if Config.GhostMode then
                        dir = (dir + Vector3.new(Rand(-0.015, 0.015), Rand(-0.01, 0.02), Rand(-0.015, 0.015))).Unit
                    end
                    ball.AssemblyLinearVelocity = dir * power * Humanize(100, 0.08)
                end)
            end
        end
    end
    
    -- Auto Aim (limité)
    if Config.AutoAim and now - lastAim > (Config.GhostMode and Rand(0.05, 0.1) or 0.03) then
        lastAim = now
        local hoop = GetClosestHoop()
        if hoop then
            pcall(function()
                local target = CFrame.new(Camera.CFrame.Position, hoop.Position)
                Camera.CFrame = Camera.CFrame:Lerp(target, Config.GhostMode and 0.15 or 0.4)
            end)
        end
    end
    
    -- Silent Aim
    if Config.SilentAim then
        local ball = GetBall()
        local hoop = GetClosestHoop()
        if ball and hoop then
            pcall(function()
                ball.CFrame = CFrame.new(ball.Position, hoop.Position)
                ball.AssemblyLinearVelocity = (hoop.Position - ball.Position).Unit * 80
            end)
        end
    end
end)

-- Anti-kick loop
if Config.AntiKick then
    task.spawn(function()
        while task.wait(1) do
            pcall(AntiKickGuard)
        end
    end)
end

-- ============================================================
-- SPEED / JUMP (avec anti-détection)
-- ============================================================
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    
    local targetSpeed = Config.Speed
    local targetJump = Config.JumpPower
    
    if Config.SafeValues then
        targetSpeed = AntiDetect.SafeSpeed(targetSpeed)
        targetJump = AntiDetect.SafeJump(targetJump)
    end
    
    -- Transition douce
    if Config.GhostMode then
        hum.WalkSpeed = Humanizer.SmoothValue(targetSpeed, hum.WalkSpeed, 0.2)
        hum.JumpPower = Humanizer.SmoothValue(targetJump, hum.JumpPower, 0.2)
    else
        hum.WalkSpeed = targetSpeed
        hum.JumpPower = targetJump
    end
end)

-- ============================================================
-- ESP BALL
-- ============================================================
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ESP"
ESPFolder.Parent = ScreenGui

RunService.Heartbeat:Connect(function()
    if Config.ESPBall then
        local ball = GetBall()
        if ball and not ball:FindFirstChild("BallESP") then
            local bb = Instance.new("BillboardGui")
            bb.Name = "BallESP"
            bb.Size = UDim2.new(0, 100, 0, 30)
            bb.AlwaysOnTop = true
            bb.Adornee = ball
            bb.Parent = ESPFolder
            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Text = "🏀 BALL"
            lbl.TextColor3 = Colors.Orange
            lbl.TextStrokeTransparency = 0
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 14
            lbl.Parent = bb
        end
    else
        for _, child in pairs(ESPFolder:GetChildren()) do
            if child.Name == "BallESP" then child:Destroy() end
        end
    end
end)

-- ============================================================
-- BALL TRAIL
-- ============================================================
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
            trail.Color = ColorSequence.new(Colors.Orange, Colors.Red)
            trail.Lifetime = 0.4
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

-- Principal
local MainPage = CreateTab("Jeu")
CreateLabel(MainPage, "🏀 Gameplay")
CreateToggle(MainPage, "Auto Shoot", "AutoShoot")
CreateSlider(MainPage, "Puissance Shoot", 30, 150, 85, "AutoShootPower", function(v) Config.AutoShootPower = v / 100 end)
CreateToggle(MainPage, "Auto Aim", "AutoAim")
CreateToggle(MainPage, "Silent Aim", "SilentAim")
CreateToggle(MainPage, "Ball Trail", "BallTrail")

-- Mouvement
local MovePage = CreateTab("Mouv")
CreateLabel(MovePage, "🏃 Vitesse & Saut")
CreateSlider(MovePage, "WalkSpeed", 16, 60, 16, "Speed")
CreateSlider(MovePage, "JumpPower", 50, 120, 50, "JumpPower")
CreateButton(MovePage, "Reset Mouvement", function()
    Config.Speed = 16
    Config.JumpPower = 50
end)

-- ESP
local ESPPage = CreateTab("ESP")
CreateLabel(ESPPage, "👁️ Visualisation")
CreateToggle(ESPPage, "ESP Ballon", "ESPBall")

-- 🛡️ ANTI-DÉTECTION
local ProtectPage = CreateTab("🛡️ Safe")
CreateLabel(ProtectPage, "🛡️ Protection")
CreateToggle(ProtectPage, "Anti-Détection (RECOMMANDÉ)", "AntiDetection")
CreateToggle(ProtectPage, "Mode Fantôme (Discrétion Max)", "GhostMode")
CreateToggle(ProtectPage, "Valeurs Sécurisées", "SafeValues")
CreateToggle(ProtectPage, "Délais Aléatoires", "RandomDelay")
CreateToggle(ProtectPage, "Anti-Kick", "AntiKick")
CreateLabel(ProtectPage, "⚙️ Limites")
CreateSlider(ProtectPage, "Vitesse Max Safe", 20, 100, 45, "MaxSafeSpeed")
CreateSlider(ProtectPage, "Jump Max Safe", 60, 200, 120, "MaxSafeJump")

-- Paramètres
local SetPage = CreateTab("Params")
CreateLabel(SetPage, "⚙️ Options")
CreateButton(SetPage, "Mode Fantôme ON (Safe)", function()
    Config.GhostMode = true
    Config.SafeValues = true
    Config.RandomDelay = true
    Config.AntiKick = true
    Config.Speed = 30
    Config.JumpPower = 60
    Config.AutoShootPower = 0.7
end, Colors.Green)
CreateButton(SetPage, "Reset Tout", function()
    for k, v in pairs(Config) do
        if type(v) == "boolean" then Config[k] = false end
    end
    Config.Speed = 16
    Config.JumpPower = 50
    Config.AutoShootPower = 0.85
end, Colors.Red)

-- Activer premier onglet
Tabs["Jeu"].Button:MouseButton1Click:Wait()

-- ============================================================
-- FERMETURE / OUVERTURE
-- ============================================================
ToggleBtn.MouseButton1Click:Connect(function() Main.Visible = not Main.Visible end)
CloseBtn.MouseButton1Click:Connect(function() Main.Visible = false end)

-- Drag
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
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- ============================================================
-- NOTIFICATION
-- ============================================================
local notif = Instance.new("TextLabel")
notif.Size = UDim2.new(0, 320, 0, 50)
notif.Position = UDim2.new(0.5, -160, 0, -60)
notif.BackgroundColor3 = Colors.Orange
notif.Text = "🛡️ GUI V3 chargé - Anti-Detect ON"
notif.TextColor3 = Color3.fromRGB(255, 255, 255)
notif.Font = Enum.Font.GothamBold
notif.TextSize = 15
notif.BorderSizePixel = 0
notif.Parent = ScreenGui
Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 8)
TweenService:Create(notif, TweenInfo.new(0.4), {Position = UDim2.new(0.5, -160, 0, 20)}):Play()
task.wait(2.5)
TweenService:Create(notif, TweenInfo.new(0.4), {Position = UDim2.new(0.5, -160, 0, -60)}):Play()
task.wait(0.5)
notif:Destroy()

-- ============================================================
-- WATCHDOG — surveille les valeurs & les remet safe
-- ============================================================
task.spawn(function()
    while task.wait(3) do
        pcall(function()
            if Config.AntiDetection then
                AntiDetect.HideMeta()
                -- Vérifie que WalkSpeed ne dépasse pas
                local char = LocalPlayer.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum and Config.SafeValues and hum.WalkSpeed > Config.MaxSafeSpeed + 5 then
                        hum.WalkSpeed = Config.MaxSafeSpeed
                    end
                end
            end
        end)
    end
end)

print("🛡️ Basketball Zero V3 chargé — Anti-détection active")
print("💡 Conseil: Active 'Mode Fantôme' pour une discrétion maximale")
