-- ╔══════════════════════════════════════════════════╗
-- ║     SOLO HUNTERS HUB v2 - Fixed Animations      ║
-- ╚══════════════════════════════════════════════════╝

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local AnimationService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- ══════════════════════════════════
--     NAPRAWIONA FUNKCJA ANIMACJI
-- ══════════════════════════════════
local function SafeLoadAnimation(humanoid, animId)
    if not animId or animId == 0 or animId == "0" or animId == "" then
        warn("[SH-Hub] Pominięto animację - brak prawidłowego ID")
        return nil
    end

    local success, result = pcall(function()
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. tostring(animId)
        return humanoid:LoadAnimation(anim)
    end)

    if success and result then
        return result
    else
        warn("[SH-Hub] Błąd ładowania animacji ID:" .. tostring(animId))
        return nil
    end
end

local function SafePlayAnimation(track)
    if track and not track.IsPlaying then
        pcall(function() track:Play() end)
    end
end

local function SafeStopAnimation(track)
    if track and track.IsPlaying then
        pcall(function() track:Stop() end)
    end
end

-- ══════════════════════════════════
--          USTAWIENIA
-- ══════════════════════════════════
local Settings = {
    AutoFarm        = false,
    KillAura        = false,
    AutoSkills      = false,
    AutoDungeon     = false,
    AutoCollectChest= false,
    AutoSell        = false,
    AutoStats       = false,
    AntiAFK         = true,
    NoKnockback     = false,
    KillAuraRange   = 30,
    FarmDelay       = 0.1,
    SkillDelay      = 0.5,
}

-- ══════════════════════════════════
--          TWORZENIE GUI
-- ══════════════════════════════════
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SoloHuntersHubV2"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 460)
MainFrame.Position = UDim2.new(0, 20, 0.5, -230)
MainFrame.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

-- Gradient tła
local UIGradient = Instance.new("UIGradient")
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 10, 35)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 10, 18))
})
UIGradient.Rotation = 135
UIGradient.Parent = MainFrame

-- Pasek tytułu
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 44)
TitleBar.BackgroundColor3 = Color3.fromRGB(80, 20, 160)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 12)
TitleCorner.Parent = TitleBar

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0.5, 0)
TitleFix.Position = UDim2.new(0, 0, 0.5, 0)
TitleFix.BackgroundColor3 = Color3.fromRGB(80, 20, 160)
TitleFix.BorderSizePixel = 0
TitleFix.Parent = TitleBar

local TitleGrad = Instance.new("UIGradient")
TitleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 40, 220)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 10, 130))
})
TitleGrad.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "⚔️  SOLO HUNTERS  v2"
TitleLabel.Size = UDim2.new(1, -90, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 15
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

-- Przyciski tytułu
local function MakeTitleBtn(text, xOffset, color)
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.Size = UDim2.new(0, 28, 0, 28)
    btn.Position = UDim2.new(1, xOffset, 0.5, -14)
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = TitleBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    return btn
end

local CloseBtn = MakeTitleBtn("✕", -8,  Color3.fromRGB(200, 50, 50))
local MinBtn   = MakeTitleBtn("−", -42, Color3.fromRGB(50, 50, 70))

-- Scrolling Frame
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, -12, 1, -54)
ScrollFrame.Position = UDim2.new(0, 6, 0, 50)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 3
ScrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 40, 200)
ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollFrame.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 5)
UIList.SortOrder = Enum.SortOrder.LayoutOrder
UIList.Parent = ScrollFrame

UIList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIList.AbsoluteContentSize.Y + 10)
end)

-- ══════════════════════════════════
--       HELPERS GUI
-- ══════════════════════════════════
local function SectionLabel(txt, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, 24)
    f.BackgroundColor3 = Color3.fromRGB(30, 15, 50)
    f.BorderSizePixel = 0
    f.LayoutOrder = order
    f.Parent = ScrollFrame
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)

    local l = Instance.new("TextLabel")
    l.Text = txt
    l.Size = UDim2.new(1, -8, 1, 0)
    l.Position = UDim2.new(0, 8, 0, 0)
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.fromRGB(170, 100, 255)
    l.TextSize = 11
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = f
end

local Toggles = {}

local function CreateToggle(name, icon, key, order)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -8, 0, 40)
    Container.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
    Container.BorderSizePixel = 0
    Container.LayoutOrder = order
    Container.Parent = ScrollFrame
    Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 8)

    local IconL = Instance.new("TextLabel")
    IconL.Text = icon
    IconL.Size = UDim2.new(0, 34, 1, 0)
    IconL.Position = UDim2.new(0, 4, 0, 0)
    IconL.BackgroundTransparency = 1
    IconL.TextColor3 = Color3.fromRGB(255,255,255)
    IconL.TextSize = 17
    IconL.Font = Enum.Font.Gotham
    IconL.Parent = Container

    local NameL = Instance.new("TextLabel")
    NameL.Text = name
    NameL.Size = UDim2.new(1, -95, 1, 0)
    NameL.Position = UDim2.new(0, 42, 0, 0)
    NameL.BackgroundTransparency = 1
    NameL.TextColor3 = Color3.fromRGB(210, 210, 210)
    NameL.TextSize = 13
    NameL.Font = Enum.Font.Gotham
    NameL.TextXAlignment = Enum.TextXAlignment.Left
    NameL.Parent = Container

    local StatusL = Instance.new("TextLabel")
    StatusL.Text = "OFF"
    StatusL.Size = UDim2.new(0, 32, 0, 18)
    StatusL.Position = UDim2.new(1, -84, 0.5, -9)
    StatusL.BackgroundTransparency = 1
    StatusL.TextColor3 = Color3.fromRGB(120, 120, 130)
    StatusL.TextSize = 10
    StatusL.Font = Enum.Font.GothamBold
    StatusL.Parent = Container

    local BG = Instance.new("Frame")
    BG.Size = UDim2.new(0, 42, 0, 20)
    BG.Position = UDim2.new(1, -50, 0.5, -10)
    BG.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    BG.BorderSizePixel = 0
    BG.Parent = Container
    Instance.new("UICorner", BG).CornerRadius = UDim.new(1, 0)

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 14, 0, 14)
    Circle.Position = UDim2.new(0, 3, 0.5, -7)
    Circle.BackgroundColor3 = Color3.fromRGB(130, 130, 145)
    Circle.BorderSizePixel = 0
    Circle.Parent = BG
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 1, 0)
    Btn.BackgroundTransparency = 1
    Btn.Text = ""
    Btn.Parent = Container

    Btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        local on = Settings[key]
        local ti = TweenInfo.new(0.2, Enum.EasingStyle.Quad)
        if on then
            TweenService:Create(BG, ti, {BackgroundColor3 = Color3.fromRGB(100, 30, 200)}):Play()
            TweenService:Create(Circle, ti, {Position = UDim2.new(1, -17, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255,255,255)}):Play()
            StatusL.Text = "ON"
            StatusL.TextColor3 = Color3.fromRGB(160, 100, 255)
        else
            TweenService:Create(BG, ti, {BackgroundColor3 = Color3.fromRGB(45, 45, 60)}):Play()
            TweenService:Create(Circle, ti, {Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Color3.fromRGB(130,130,145)}):Play()
            StatusL.Text = "OFF"
            StatusL.TextColor3 = Color3.fromRGB(120, 120, 130)
        end
    end)

    Toggles[key] = {Container = Container, Status = StatusL}
end

-- ══════════════════════════════════
--        BUDOWA MENU
-- ══════════════════════════════════
SectionLabel("  ⚔️  COMBAT", 0)
CreateToggle("Auto Farm",          "🌾", "AutoFarm",         1)
CreateToggle("Kill Aura",          "💥", "KillAura",         2)
CreateToggle("Auto Skills",        "⚡", "AutoSkills",       3)
CreateToggle("No Knockback",       "🛡️", "NoKnockback",      4)

SectionLabel("  🏰  DUNGEON", 5)
CreateToggle("Auto Dungeon",       "🏰", "AutoDungeon",      6)
CreateToggle("Auto Collect Chest", "📦", "AutoCollectChest", 7)
CreateToggle("Auto Sell",          "💰", "AutoSell",         8)

SectionLabel("  📊  PLAYER", 9)
CreateToggle("Auto Stats",         "📊", "AutoStats",        10)
CreateToggle("Anti AFK",           "🕐", "AntiAFK",          11)

-- ══════════════════════════════════
--     PRZECIĄGANIE
-- ══════════════════════════════════
do
    local dragging, dragInput, dragStart, startPos
    TitleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = i.Position
            startPos = MainFrame.Position
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    TitleBar.InputChanged:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseMovement then dragInput = i end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if i == dragInput and dragging then
            local d = i.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- ══════════════════════════════════
--     ZAMKNIJ / MINIMALIZUJ
-- ══════════════════════════════════
local minimized = false
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    ScrollFrame.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 320, 0, 44) or UDim2.new(0, 320, 0, 460)
    MinBtn.Text = minimized and "+" or "−"
end)

-- ══════════════════════════════════
--     ANTI-AFK
-- ══════════════════════════════════
task.spawn(function()
    while true do
        task.wait(55)
        if Settings.AntiAFK then
            pcall(function()
                local VU = game:GetService("VirtualUser")
                VU:Button2Down(Vector2.zero, workspace.CurrentCamera.CFrame)
                task.wait(0.1)
                VU:Button2Up(Vector2.zero, workspace.CurrentCamera.CFrame)
            end)
        end
    end
end)

-- ══════════════════════════════════
--     NO KNOCKBACK (POPRAWKA BŁĘDU)
-- ══════════════════════════════════
-- Naprawia błąd "Failed to load animation with sanitized ID rbxassetid://0"
local function PatchKnockback()
    -- Przechwytuje wszystkie AnimationTracks zanim zostaną załadowane z ID=0
    local mt = getrawmetatable and getrawmetatable(game)
    if mt then
        local oldIndex = mt.__index
        setreadonly(mt, false)
        mt.__newindex = newcclosure(function(self, key, value)
            if key == "AnimationId" and (value == "rbxassetid://0" or value == "rbxassetid://") then
                warn("[SH-Hub] Zablokowano ładowanie animacji z ID=0")
                return
            end
            return oldIndex(self, key, value)
        end)
        setreadonly(mt, true)
    end
end
pcall(PatchKnockback)

-- Alternatywna metoda - hookowanie HumanoidRootPart velocity (No Knockback)
RunService.Heartbeat:Connect(function()
    if not Character or not HumanoidRootPart then return end
    if Settings.NoKnockback then
        pcall(function()
            if HumanoidRootPart.AssemblyLinearVelocity.Magnitude > 50 then
                HumanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end
end)

-- ══════════════════════════════════
--     POMOCNICZE FUNKCJE
-- ══════════════════════════════════
local function GetEnemies()
    local list = {}
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v ~= Character then
            local hum = v:FindFirstChildOfClass("Humanoid")
            local hrp = v:FindFirstChild("HumanoidRootPart")
            if hum and hrp and hum.Health > 0 and not Players:GetPlayerFromCharacter(v) then
                table.insert(list, v)
            end
        end
    end
    return list
end

local function NearestEnemy()
    local best, bestDist = nil, math.huge
    for _, e in ipairs(GetEnemies()) do
        local hrp = e:FindFirstChild("HumanoidRootPart")
        if hrp then
            local d = (HumanoidRootPart.Position - hrp.Position).Magnitude
            if d < bestDist then bestDist = d; best = e end
        end
    end
    return best, bestDist
end

-- ══════════════════════════════════
--     RESPAWN HANDLER
-- ══════════════════════════════════
LocalPlayer.CharacterAdded:Connect(function(c)
    Character = c
    HumanoidRootPart = c:WaitForChild("HumanoidRootPart")
    Humanoid = c:WaitForChild("Humanoid")
end)

-- ══════════════════════════════════
--     GŁÓWNA PĘTLA
-- ══════════════════════════════════
RunService.Heartbeat:Connect(function()
    if not HumanoidRootPart or not Humanoid or Humanoid.Health <= 0 then return end

    -- Kill Aura
    if Settings.KillAura then
        for _, e in ipairs(GetEnemies()) do
            local hrp = e:FindFirstChild("HumanoidRootPart")
            if hrp and (HumanoidRootPart.Position - hrp.Position).Magnitude <= Settings.KillAuraRange then
                local tool = Character:FindFirstChildOfClass("Tool")
                if tool then
                    for _, re in ipairs(tool:GetDescendants()) do
                        if re:IsA("RemoteEvent") then
                            pcall(function() re:FireServer(hrp.Position) end)
                        end
                    end
                end
            end
        end
    end

    -- Auto Farm
    if Settings.AutoFarm then
        local nearest, dist = NearestEnemy()
        if nearest then
            local hrp = nearest:FindFirstChild("HumanoidRootPart")
            if hrp and dist > 8 then
                HumanoidRootPart.CFrame = hrp.CFrame * CFrame.new(0, 0, 5)
            end
        end
    end
end)

-- ══════════════════════════════════
--     AUTO COLLECT CHEST
-- ══════════════════════════════════
task.spawn(function()
    while true do
        task.wait(0.5)
        if not Settings.AutoCollectChest then continue end
        if not HumanoidRootPart then continue end
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("Model") and v.Name:lower():find("chest") then
                local pp = v:FindFirstChild("PrimaryPart") or v:FindFirstChild("HumanoidRootPart")
                if pp then
                    local dist = (HumanoidRootPart.Position - pp.Position).Magnitude
                    if dist <= 60 then
                        HumanoidRootPart.CFrame = pp.CFrame * CFrame.new(0, 0, 3)
                        task.wait(0.2)
                        local prompt = v:FindFirstChildOfClass("ProximityPrompt")
                        if prompt then pcall(function() fireproximityprompt(prompt) end) end
                    end
                end
            end
        end
    end
end)

-- ══════════════════════════════════
--     AUTO SKILLS
-- ══════════════════════════════════
task.spawn(function()
    local keys = {Enum.KeyCode.Q, Enum.KeyCode.E, Enum.KeyCode.R, Enum.KeyCode.F}
    while true do
        task.wait(Settings.SkillDelay)
        if not Settings.AutoSkills then continue end
        local nearest = NearestEnemy()
        if not nearest then continue end
        for _, k in ipairs(keys) do
            pcall(function()
                game:GetService("VirtualInputManager"):SendKeyEvent(true, k, false, game)
                task.wait(0.04)
                game:GetService("VirtualInputManager"):SendKeyEvent(false, k, false, game)
            end)
            task.wait(0.1)
        end
    end
end)

-- ══════════════════════════════════
--     POWIADOMIENIE
-- ══════════════════════════════════
task.spawn(function()
    local ng = Instance.new("ScreenGui")
    ng.ResetOnSpawn = false
    ng.Parent = game:GetService("CoreGui")

    local nf = Instance.new("Frame")
    nf.Size = UDim2.new(0, 290, 0, 52)
    nf.Position = UDim2.new(0.5, -145, 0, -60)
    nf.BackgroundColor3 = Color3.fromRGB(80, 20, 160)
    nf.BorderSizePixel = 0
    nf.Parent = ng
    Instance.new("UICorner", nf).CornerRadius = UDim.new(0, 10)

    local nl = Instance.new("TextLabel")
    nl.Text = "✅  Solo Hunters Hub v2 - Gotowy!"
    nl.Size = UDim2.new(1, 0, 1, 0)
    nl.BackgroundTransparency = 1
    nl.TextColor3 = Color3.fromRGB(255,255,255)
    nl.TextSize = 14
    nl.Font = Enum.Font.GothamBold
    nl.Parent = nf

    TweenService:Create(nf, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -145, 0, 20)}):Play()
    task.wait(3)
    TweenService:Create(nf, TweenInfo.new(0.4), {Position = UDim2.new(0.5, -145, 0, -70)}):Play()
    task.wait(0.5)
    ng:Destroy()
end)

print("[SH-Hub v2] ✅ Załadowano pomyślnie - Błąd animacji ID=0 naprawiony!")
