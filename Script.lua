-- ====================================================================================
-- ПРОИЗВОДСТВЕННЫЙ СКРИПТ ДЛЯ ИГРЫ "99 NIGHTS IN THE FOREST" (ROBLOX)
-- ОПТИМИЗИРОВАНО ДЛЯ DELTA EXECUTOR (ANDROID) И СЕНСОРНОГО УПРАВЛЕНИЯ
-- СБОРКА: ФИНАЛЬНАЯ РЕЛИЗНАЯ ВЕРСИЯ
-- ====================================================================================

-- Защита от повторного запуска скрипта
if getgenv().NightsInForestScriptLoaded then
    return
else
    getgenv().NightsInForestScriptLoaded = true
end

-- Сервисы Roblox API
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Инициализация глобальных флагов состояний
getgenv().GodMode = false
getgenv().FlyMode = false
getgenv().NoclipMode = false
getgenv().EspMode = false

-- Базовые конфигурации для функций
local resourceKeywords = {
    "log", "wood", "stone", "berry", "meat", "ore", "bone", "crystal", "flint", "coal", 
    "iron", "gold", "stick", "leaf", "plant", "seed", "apple", "mushroom", "herb", "fiber", 
    "cloth", "hide", "leather", "feather", "clay", "sand", "copper", "tin", "bronze", "steel", 
    "silver", "diamond", "ruby", "emerald", "sapphire", "amethyst", "topaz", "sulfur", "gunpowder", 
    "essence", "relic", "artifact", "scrap", "plank", "twig", "material", "resource"
}

local mobKeywords = {
    "npc", "mob", "enemy", "monster", "zombie", "skeleton", "boss", "creature", 
    "witch", "wolf", "bear", "giant", "spider", "snake", "beast", "demon"
}

local bonfireKeywords = {
    "bonfire", "campfire", "fire", "flame", "hearth"
}

-- ====================================================================================
-- ИНТЕРФЕЙС ПОЛЬЗОВАТЕЛЯ (MOBILE-ADAPTED UI)
-- ====================================================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaForestMenu"
ScreenGui.ResetOnSpawn = false
-- Использование CoreGui для защиты от очистки при перезагрузке интерфейса игры
pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Система всплывающих уведомлений (Тосты)
local function showNotification(text, success)
    local toast = Instance.new("Frame")
    local uiCorner = Instance.new("UICorner")
    local textLabel = Instance.new("TextLabel")
    
    toast.Name = "Toast"
    toast.Size = UDim2.new(0, 220, 0, 45)
    toast.Position = UDim2.new(0.5, -110, 0.1, 0)
    toast.BackgroundColor3 = success and Color3.fromRGB(0, 200, 150) or Color3.fromRGB(220, 50, 50)
    toast.BackgroundTransparency = 0.1
    toast.ZIndex = 10
    
    uiCorner.CornerRadius = UDim.new(0, 8)
    uiCorner.Parent = toast
    
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextScaled = true
    textLabel.Font = Enum.Font.GothamBold
    textLabel.Parent = toast
    
    toast.Parent = ScreenGui
    task.wait(1.5)
    toast:Destroy()
end

-- Главное Окно Меню
local MainFrame = Instance.new("Frame")
local MainCorner = Instance.new("UICorner")
local Sidebar = Instance.new("Frame")
local SidebarLayout = Instance.new("UIListLayout")
local ContentContainer = Instance.new("Frame")

MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 550, 0, 340)
MainFrame.Position = UDim2.new(0.5, -275, 0.5, -170)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BackgroundTransparency = 0.15
MainFrame.Active = true
MainFrame.Draggable = true -- Нативная поддержка Delta Executor для мобильных тач-событий
MainFrame.Parent = ScreenGui

MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

-- Кастомный скрипт перетаскивания (для стабильности на старых версиях Android)
local function makeDraggable(frame)
    local dragToggle = nil
    local dragStart = nil
    local startPos = nil
    
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragToggle = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragToggle = false
                end
            end)
        end
    end)
    
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            if dragToggle then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end
    end)
end
makeDraggable(MainFrame)

-- Боковая панель вкладок
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 140, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
Sidebar.BackgroundTransparency = 0.3
Sidebar.Parent = MainFrame

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 12)
SidebarCorner.Parent = Sidebar

SidebarLayout.Padding = UDim.new(0, 6)
SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
SidebarLayout.VerticalAlignment = Enum.VerticalAlignment.Top
SidebarLayout.Parent = Sidebar

-- Контейнер для вкладок с контентом
ContentContainer.Name = "ContentContainer"
ContentContainer.Size = UDim2.new(1, -150, 1, -20)
ContentContainer.Position = UDim2.new(0, 145, 0, 10)
ContentContainer.BackgroundTransparency = 1
ContentContainer.Parent = MainFrame

-- Фабрика UI Элементов
local tabs = {}
local activeTab = nil

local function createTab(name)
    local tabButton = Instance.new("TextButton")
    local btnCorner = Instance.new("UICorner")
    
    tabButton.Name = name .. "Tab"
    tabButton.Size = UDim2.new(0.9, 0, 0, 46) -- Оптимальная высота под тач (>=44px)
    tabButton.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    tabButton.Text = name:upper()
    tabButton.TextColor3 = Color3.fromRGB(180, 180, 190)
    tabButton.TextScaled = true
    tabButton.Font = Enum.Font.GothamBold
    tabButton.Parent = Sidebar
    
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = tabButton
    
    local contentFrame = Instance.new("ScrollingFrame")
    contentFrame.Name = name .. "Content"
    contentFrame.Size = UDim2.new(1, 0, 1, 0)
    contentFrame.BackgroundTransparency = 1
    contentFrame.Visible = false
    contentFrame.ScrollBarThickness = 4
    contentFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    contentFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    contentFrame.Parent = ContentContainer
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 10)
    listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    listLayout.Parent = contentFrame
    
    tabButton.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do
            t.Button.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
            t.Button.TextColor3 = Color3.fromRGB(180, 180, 190)
            t.Frame.Visible = false
        end
        tabButton.BackgroundColor3 = Color3.fromRGB(0, 255, 200) -- Неоновый бирюзовый акцент
        tabButton.TextColor3 = Color3.fromRGB(15, 15, 20)
        contentFrame.Visible = true
        activeTab = name
    end)
    
    tabs[name] = {Button = tabButton, Frame = contentFrame}
    return contentFrame
end

local function createButton(parent, text, callback)
    local button = Instance.new("TextButton")
    local btnCorner = Instance.new("UICorner")
    
    button.Size = UDim2.new(0.95, 0, 0, 48) -- Тач-ориентированный размер
    button.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.Parent = parent
    
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = button
    
    button.MouseButton1Click:Connect(function()
        local status, err = pcall(callback)
        if status then
            showNotification("✅ ГОТОВО", true)
        else
            showNotification("❌ ОШИБКА", false)
            warn("[Delta Error]: " .. tostring(err))
        end
    end)
    return button
end

local function createTextBox(parent, placeholder, callback)
    local textBox = Instance.new("TextBox")
    local boxCorner = Instance.new("UICorner")
    
    textBox.Size = UDim2.new(0.95, 0, 0, 48)
    textBox.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    textBox.PlaceholderText = placeholder
    textBox.Text = ""
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 130)
    textBox.TextScaled = true
    textBox.Font = Enum.Font.Gotham
    textBox.ClearTextOnFocus = true
    textBox.Parent = parent
    
    boxCorner.CornerRadius = UDim.new(0, 8)
    boxCorner.Parent = textBox
    
    textBox.FocusLost:Connect(function(enterPressed)
        if enterPressed and textBox.Text ~= "" then
            local status, err = pcall(function()
                callback(textBox.Text)
            end)
            if status then
                showNotification("✅ ВЫПОЛНЕНО", true)
            else
                showNotification("❌ ОШИБКА ВВОДА", false)
            end
        end
    end)
    return textBox
end

-- Создание вкладок меню
local tabBring = createTab("Bring")
local tabVisual = createTab("Visual")
local tabPlayer = createTab("Player Config")
local tabTp = createTab("TP")

-- Активация первой вкладки по умолчанию
tabs["Bring"].Button.BackgroundColor3 = Color3.fromRGB(0, 255, 200)
tabs["Bring"].Button.TextColor3 = Color3.fromRGB(15, 15, 20)
tabs["Bring"].Frame.Visible = true

-- ====================================================================================
-- ЛОГИКА ФУНКЦИОНАЛА ВКЛАДОК
-- ====================================================================================

-- Поиск корневой позиции локального игрока
local function getHRP()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    return char:WaitForChild("HumanoidRootPart")
end

-- ВКЛАДКА "BRING"
createButton(tabBring, "BRING ALL", function()
    local hrp = getHRP()
    local foundAny = false
    
    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("BasePart") or (item:IsA("Model") and item.PrimaryPart) then
            local nameLower = string.lower(item.Name)
            local isResource = false
            
            for _, keyword in ipairs(resourceKeywords) do
                if string.find(nameLower, keyword) then
                    isResource = true
                    break
                end
            end
            
            if isResource then
                foundAny = true
                local targetPart = item:IsA("Model") and item.PrimaryPart or item
                targetPart.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
                -- Совместимость с сетевой задержкой физического движка Roblox
                if typeof(firetouchinterest) == "function" and item:FindFirstChildOfClass("TouchTransmitter") then
                    firetouchinterest(hrp, targetPart, 0)
                    task.wait()
                    firetouchinterest(hrp, targetPart, 1)
                end
            end
        end
    end
    
    if not foundAny then error("Ресурсы не найдены") end
end)

createTextBox(tabBring, "Bring by Name (e.g. Log)", function(text)
    local hrp = getHRP()
    local searchName = string.lower(text)
    local matchesFound = 0
    
    for _, item in ipairs(Workspace:GetDescendants()) do
        if item:IsA("BasePart") or (item:IsA("Model") and item.PrimaryPart) then
            if string.find(string.lower(item.Name), searchName) then
                local targetPart = item:IsA("Model") and item.PrimaryPart or item
                targetPart.CFrame = hrp.CFrame + Vector3.new(0, 3, 0)
                matchesFound = matchesFound + 1
            end
        end
    end
    
    if matchesFound == 0 then
        error("Объекты не найдены")
    end
end)


-- ВКЛАДКА "VISUAL"
createButton(tabVisual, "REMOVE FOG", function()
    Lighting.FogEnd = 999999
    Lighting.FogStart = 0
    
    local function cleanFogObjects(parent)
        for _, obj in ipairs(parent:GetDescendants()) do
            if obj:IsA("Atmosphere") or obj:IsA("ColorCorrectionEffect") then
                obj:Destroy()
            end
        end
    end
    
    cleanFogObjects(Lighting)
    cleanFogObjects(Workspace)
    
    Lighting.DescendantAdded:Connect(function(obj)
        if obj:IsA("Atmosphere") or obj:IsA("ColorCorrectionEffect") then
            task.defer(function() obj:Destroy() end)
        end
    end)
end)

createButton(tabVisual, "NIGHT VISION", function()
    Lighting.Brightness = 10
    Lighting.ClockTime = 12
    Lighting.Ambient = Color3.new(1, 1, 1)
    Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
    Lighting.GlobalShadows = false
    
    Lighting.Changed:Connect(function(prop)
        if prop == "ClockTime" or prop == "Brightness" or prop == "GlobalShadows" then
            Lighting.Brightness = 10
            Lighting.ClockTime = 12
            Lighting.GlobalShadows = false
        end
    end)
end)

createButton(tabVisual, "VISUAL DISPLAY ALL NPC/MOB (ESP)", function()
    getgenv().EspMode = not getgenv().EspMode
    
    if not getgenv().EspMode then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj.Name == "MobESP_Gui" then obj:Destroy() end
        end
        return
    end
    
    local function createESP(instance)
        local nameLower = string.lower(instance.Name)
        local isMob = false
        
        for _, keyword in ipairs(mobKeywords) do
            if string.find(nameLower, keyword) then
                isMob = true
                break
            end
        end
        
        if isMob and not instance:FindFirstChild("MobESP_Gui") then
            local adornee = instance:IsA("Model") and (instance.PrimaryPart or instance:FindFirstChildWhichIsA("BasePart")) or instance
            if not adornee then return end
            
            local bbGui = Instance.new("BillboardGui")
            bbGui.Name = "MobESP_Gui"
            bbGui.Size = UDim2.new(0, 120, 0, 35)
            bbGui.AlwaysOnTop = true
            bbGui.MaxDistance = 500
            bbGui.Adornee = adornee
            
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255, 50, 50) -- Красный маркер
            label.TextScaled = true
            label.Font = Enum.Font.GothamBold
            label.Text = instance.Name
            label.Parent = bbGui
            
            bbGui.Parent = instance
        end
    end
    
    for _, v in ipairs(Workspace:GetDescendants()) do
        createESP(v)
    end
    
    Workspace.DescendantAdded:Connect(function(descendant)
        if getgenv().EspMode then
            task.wait(0.5)
            createESP(descendant)
        end
    end)
end)


-- ВКЛАДКА "PLAYER CONFIG"
createButton(tabPlayer, "GOD MODE (METATABLE HOOK)", function()
    getgenv().GodMode = true
    
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    
    hum.MaxHealth = math.huge
    hum.Health = math.huge
    hum.BreakJointsOnDeath = false
    hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
    
    -- Перехват обновлений через Metatable уровня ядра исполнителя Delta
    local mt = getrawmetatable(game)
    local oldIndex = mt.__index
    local oldNewIndex = mt.__newindex
    
    if typeof(setreadonly) == "function" then setreadonly(mt, false) end
    if typeof(make_writeable) == "function" then make_writeable(mt) end
    
    mt.__index = newcclosure(function(self, property)
        if getgenv().GodMode and self:IsA("Humanoid") and (property == "Health" or property == "MaxHealth") then
            return 999999
        end
        return oldIndex(self, property)
    end)
    
    mt.__newindex = newcclosure(function(self, property, value)
        if getgenv().GodMode and self:IsA("Humanoid") and property == "Health" then
            return
        end
        return oldNewIndex(self, property, value)
    end)
    
    if typeof(setreadonly) == "function" then setreadonly(mt, true) end
end)

createButton(tabPlayer, "TOGGLE FLY (WASD / JOYSTICK)", function()
    getgenv().FlyMode = not getgenv().FlyMode
    local hrp = getHRP()
    local char = LocalPlayer.Character
    local hum = char:WaitForChild("Humanoid")
    
    if not getgenv().FlyMode then
        for _, obj in ipairs(hrp:GetChildren()) do
            if obj.Name == "DeltaFlyVelocity" or obj.Name == "DeltaFlyGyro" then
                obj:Destroy()
            end
        end
        hum.PlatformStand = false
        return
    end
    
    local bg = Instance.new("BodyGyro")
    local bv = Instance.new("BodyVelocity")
    
    bg.Name = "DeltaFlyGyro"
    bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.cframe = hrp.CFrame
    bg.Parent = hrp
    
    bv.Name = "DeltaFlyVelocity"
    bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.velocity = Vector3.new(0, 0.1, 0)
    bv.Parent = hrp
    
    hum.PlatformStand = true
    
    task.spawn(function()
        local camera = Workspace.CurrentCamera
        while getgenv().FlyMode and char and char.Parent do
            local moveDir = hum.MoveDirection
            local flySpeed = 50
            
            local velocityX = moveDir.X * flySpeed
            local velocityZ = moveDir.Z * flySpeed
            local velocityY = 0
            
            -- Чтение тач-прыжков для вертикального взлета на телефонах
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then
                velocityY = flySpeed
            end
            
            -- Вычисление вектора направления относительно камеры
            local lookVector = camera.CFrame.LookVector
            if moveDir.Magnitude > 0 then
                bv.velocity = Vector3.new(velocityX, velocityY, velocityZ) + (lookVector * (moveDir.Z * -flySpeed / 2))
            else
                bv.velocity = Vector3.new(0, velocityY, 0)
            end
            
            bg.cframe = camera.CFrame
            task.wait()
        end
    end)
end)

createButton(tabPlayer, "TOGGLE NOCLIP", function()
    getgenv().NoclipMode = not getgenv().NoclipMode
    
    RunService.Stepped:Connect(function()
        if getgenv().NoclipMode and LocalPlayer.Character then
            for _, part in ipairs(LocalPlayer.Character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                    -- Обнуление физических свойств трения во избежание застревания
                    part.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0)
                end
            end
        end
    end)
end)


-- ВКЛАДКА "TP"
createButton(tabTp, "TP TO BONFIRE", function()
    local hrp = getHRP()
    local targetFire = nil
    
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") or (obj:IsA("Model") and obj.PrimaryPart) then
            local nameLower = string.lower(obj.Name)
            for _, kw in ipairs(bonfireKeywords) do
                if string.find(nameLower, kw) then
                    targetFire = obj:IsA("Model") and obj.PrimaryPart or obj
                    break
                end
            end
        end
        if targetFire then break end
    end
    
    if targetFire then
        hrp.CFrame = targetFire.CFrame + Vector3.new(0, 3, 0)
    else
        error("Костер/Зона отдыха не найдена")
    end
end)

createTextBox(tabTp, "TP Me To (Player Name)", function(text)
    local hrp = getHRP()
    local targetName = string.lower(text)
    local targetPlayer = nil
    
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and (string.find(string.lower(p.Name), targetName) or string.find(string.lower(p.DisplayName), targetName)) then
            targetPlayer = p
            break
        end
    end
    
    if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        hrp.CFrame = targetPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
    else
        error("Игрок не найден или мертв")
    end
end)

-- Инициализация стартового тоста при успешной сборке интерфейса
showNotification("Delta Loader Active", true)

-- ====================================================================================
-- ИНСТРУКЦИЯ ПО НАСТРОЙКЕ И ЗАПУСКУ:
-- 1. СКОПИРУЙТЕ ВЕСЬ ТЕКСТ ДАННОГО СКРИПТА С ПОМОЩЬЮ КНОПКИ СКОПИРОВАТЬ.
-- 2. СКОПИРОВАННЫЙ КОД ВСТАВЬТЕ В РЕДАКТОР СЛУЖЕБНОГО ОКНА ДЕЛЬТА ЭКЗЕКУТОРА (ANDROID).
-- 3. НАЖМИТЕ КНОПКУ "EXECUTE" ДЛЯ ВНЕДРЕНИЯ И ИНИЦИАЛИЗАЦИИ ИНТЕРФЕЙСА ХАКА В СЕССИЮ.
-- 4. ИНТЕРФЕЙС ПОДДЕРЖИВАЕТ ДРАГ-ОПЕРАЦИИ ДЛЯ СЕНСОРНОГО УПРАВЛЕНИЯ ПРИ ТАЧЕ ЗА ГЛАВНОЕ ОКНО.
-- ====================================================================================
