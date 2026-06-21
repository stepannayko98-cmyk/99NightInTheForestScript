-- =============================================
-- 99 NIGHTS IN THE FOREST — DELTA EXECUTOR v3.0
-- FULLY OPTIMIZED FOR ANDROID TOUCH
-- =============================================

-- 1. SYSTEM INITIALIZATION
getgenv().CFG = getgenv().CFG or {}
local C = getgenv().CFG
C.god = C.god or false
C.fly = C.fly or false
C.noclip = C.noclip or false
C.fog = C.fog or false
C.nv = C.nv or false
C.esp = C.esp or false
C.spd = 50

-- 2. SERVICES
local P = game:GetService("Players")
local W = game:GetService("Workspace")
local L = game:GetService("Lighting")
local U = game:GetService("UserInputService")
local R = game:GetService("RunService")
local D = game:GetService("Debris")
local G = game:GetService("CoreGui")
local VU = game:GetService("VirtualUser")

local LP = P.LocalPlayer
local CH = LP.Character or LP.CharacterAdded:Wait()
local H = CH:WaitForChild("Humanoid")
local RP = CH:WaitForChild("HumanoidRootPart")

-- 3. ITEM KEYWORDS (EXTENDED LIST)
local KW = {
    "log","wood","stone","rock","ore","iron","gold","copper",
    "berry","meat","hide","leather","cloth","fiber","plant",
    "herb","mushroom","stick","branch","twig","feather","bone",
    "skull","tooth","seed","nut","acorn","apple","pear","plum",
    "cherry","fish","salmon","trout","pike","crystal","gem",
    "diamond","coal","sulfur","resin","sap","honey","wax",
    "scrap","metal","bronze","silver","platinum","ruby","sapphire"
}

local IGN = {"HumanoidRootPart","Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}

-- 4. CORE FUNCTIONS

-- Get all items on map
local function GetAllItems()
    local t = {}
    for _, o in ipairs(W:GetDescendants()) do
        if (o:IsA("BasePart") or o:IsA("Model")) and o ~= CH then
            local n = string.lower(o.Name or "")
            local pn = string.lower(o.Parent and o.Parent.Name or "")
            
            -- Skip ignored parts
            local skip = false
            for _, ig in ipairs(IGN) do
                if o.Name == ig or (o.Parent and o.Parent.Name == ig) then skip = true; break end
            end
            if skip then goto continue end
            
            -- Check keywords
            local isItem = false
            for _, kw in ipairs(KW) do
                if string.find(n, kw) or string.find(pn, kw) then isItem = true; break end
            end
            
            -- Check Tool or Folder
            if not isItem and o:IsA("Tool") then isItem = true end
            if not isItem and o:IsA("Folder") then
                for _, ch in ipairs(o:GetChildren()) do
                    local cn = string.lower(ch.Name or "")
                    for _, kw in ipairs(KW) do
                        if string.find(cn, kw) then isItem = true; break end
                    end
                    if isItem then break end
                end
            end
            
            if isItem then
                local tp = o
                if o:IsA("Model") then
                    tp = o.PrimaryPart or o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart")
                end
                if tp and tp:IsA("BasePart") then
                    t[#t+1] = {n = o.Name, p = tp}
                end
            end
            ::continue::
        end
    end
    return t
end

-- Filter items by name
local function FilterItems(name)
    local all = GetAllItems()
    local result = {}
    local lower = string.lower(name)
    for _, item in ipairs(all) do
        if string.find(string.lower(item.n), lower) then
            result[#result+1] = item
        end
    end
    return result
end

-- Bring single item
local function BringItem(item)
    if not item or not item.p or not RP then return false end
    local pos = RP.Position + Vector3.new(math.random(-3,3), 1.5, math.random(-3,3))
    local ok = pcall(function()
        item.p.CFrame = CFrame.new(pos)
        if item.p:FindFirstChild("Weld") then item.p.Weld:Destroy() end
        if item.p:FindFirstChild("Motor") then item.p.Motor:Destroy() end
    end)
    return ok
end

-- BRING ALL
local function BringAll()
    local items = GetAllItems()
    local count = 0
    for _, item in ipairs(items) do
        if BringItem(item) then count = count + 1 end
        task.wait()
    end
    return count
end

-- BRING BY NAME
local function BringByName(name)
    local items = FilterItems(name)
    local count = 0
    for _, item in ipairs(items) do
        if BringItem(item) then count = count + 1 end
        task.wait()
    end
    return count
end

-- GET BONFIRES
local function GetBonfires()
    local result = {}
    for _, o in ipairs(W:GetDescendants()) do
        if o:IsA("BasePart") or o:IsA("Model") then
            local n = string.lower(o.Name or "")
            if string.find(n, "bonfire") or string.find(n, "campfire") or 
               string.find(n, "fire") or string.find(n, "flame") or string.find(n, "hearth") then
                local target = o
                if o:IsA("Model") then
                    target = o.PrimaryPart or o:FindFirstChild("HumanoidRootPart") or o:FindFirstChildWhichIsA("BasePart")
                end
                if target and target:IsA("BasePart") then
                    result[#result+1] = target
                end
            end
        end
    end
    return result
end

-- TELEPORT TO BONFIRE
local function TpBonfire()
    local list = GetBonfires()
    if #list == 0 then
        -- Fallback: search for any "fire"
        for _, o in ipairs(W:GetDescendants()) do
            if o:IsA("BasePart") and string.find(string.lower(o.Name or ""), "fire") then
                list[#list+1] = o
            end
        end
    end
    if #list > 0 then
        local target = list[math.random(1, #list)]
        if target and target:IsA("BasePart") and RP then
            RP.CFrame = target.CFrame + Vector3.new(0, 2.5, 0)
            return true
        end
    end
    local spawn = W:FindFirstChild("SpawnLocation")
    if spawn and RP then RP.CFrame = spawn.CFrame + Vector3.new(0, 2.5, 0) end
    return false
end

-- TELEPORT TO PLAYER
local function TpPlayer(name)
    local target = P:FindFirstChild(name)
    if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = target.Character.HumanoidRootPart
        if RP then RP.CFrame = hrp.CFrame + Vector3.new(0, 2.5, 0) end
        return true
    end
    return false
end

-- VISUAL FUNCTIONS
local function RemoveFog()
    L.FogEnd = 999999
    L.FogStart = 0
    L.FogColor = Color3.fromRGB(0,0,0)
    if L:FindFirstChild("Atmosphere") then L.Atmosphere:Destroy() end
    L.BloomIntensity = 0
    if L:FindFirstChild("ColorCorrection") then L.ColorCorrection:Destroy() end
    C.fog = true
end

local function NightVision()
    L.Brightness = 10
    L.ClockTime = 12
    L.Ambient = Color3.fromRGB(255,255,255)
    L.OutdoorAmbient = Color3.fromRGB(255,255,255)
    L.GlobalShadows = false
    if W.CurrentCamera then W.CurrentCamera.FieldOfView = 120 end
    C.nv = true
end

-- ESP SYSTEM
local ESP_List = {}
local function CreateESP(part, text)
    if not part or not part:IsA("BasePart") then return end
    local bill = Instance.new("BillboardGui")
    bill.Size = UDim2.new(0, 80, 0, 30)
    bill.Adornee = part
    bill.AlwaysOnTop = true
    bill.StudsOffset = Vector3.new(0, 3, 0)
    bill.MaxDistance = 500
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1,0,1,0)
    label.BackgroundTransparency = 1
    label.Text = text or "MOB"
    label.TextColor3 = Color3.fromRGB(255, 50, 50)
    label.TextStrokeTransparency = 0.3
    label.TextScaled = true
    label.Font = Enum.Font.GothamBold
    label.Parent = bill
    bill.Parent = G
    table.insert(ESP_List, bill)
end

local function ShowNPCs()
    for _, b in ipairs(ESP_List) do if b and b.Parent then b:Destroy() end end
    ESP_List = {}
    local keywords = {"npc","mob","enemy","monster","zombie","skeleton","boss","creature","witch","wolf","bear","giant","spider","snake","rat","bat"}
    for _, o in ipairs(W:GetDescendants()) do
        if o:IsA("BasePart") and o.Parent and o.Parent:IsA("Model") then
            local name = string.lower(o.Parent.Name or "")
            local match = false
            for _, kw in ipairs(keywords) do
                if string.find(name, kw) then match = true; break end
            end
            if o.Parent:FindFirstChild("Humanoid") then match = true end
            if match and o.Parent ~= CH and o.Parent ~= LP.Character then
                CreateESP(o, string.upper(o.Parent.Name) .. " [MOB]")
            end
        end
    end
    C.esp = true
end

-- GOD MODE
local function ToggleGod()
    C.god = not C.god
    if C.god then
        H.MaxHealth = math.huge
        H.Health = math.huge
        H.BreakJointsOnDeath = false
        H:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
        local mt = getrawmetatable(H)
        if mt and mt.__index then
            local old = mt.__index
            mt.__index = function(self, key)
                if key == "Health" and C.god then return H.MaxHealth end
                return old(self, key)
            end
        end
    else
        H.MaxHealth = 100
        H.Health = 100
        H:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
    end
end

-- FLY SYSTEM
local flyConn, flyBody, flyGyro = nil, nil, nil
local function ToggleFly()
    C.fly = not C.fly
    if C.fly then
        flyBody = Instance.new("BodyVelocity")
        flyBody.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        flyBody.Parent = RP
        
        flyGyro = Instance.new("BodyGyro")
        flyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        flyGyro.CFrame = RP.CFrame
        flyGyro.Parent = RP
        
        H.PlatformStand = true
        H:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        H:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
        
        flyConn = R.RenderStepped:Connect(function()
            if not C.fly or not RP then return end
            local dir = Vector3.new(0,0,0)
            if U:IsKeyDown(Enum.KeyCode.W) then dir = dir + Vector3.new(0,0,-1) end
            if U:IsKeyDown(Enum.KeyCode.S) then dir = dir + Vector3.new(0,0,1) end
            if U:IsKeyDown(Enum.KeyCode.A) then dir = dir + Vector3.new(-1,0,0) end
            if U:IsKeyDown(Enum.KeyCode.D) then dir = dir + Vector3.new(1,0,0) end
            if U:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
            if U:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir + Vector3.new(0,-1,0) end
            
            if dir.Magnitude > 0 then dir = dir.Unit * C.spd end
            local cam = W.CurrentCamera
            if cam then
                local f = cam.CFrame.LookVector
                local r = cam.CFrame.RightVector
                local u = cam.CFrame.UpVector
                flyBody.Velocity = (f * -dir.Z) + (r * dir.X) + (u * dir.Y)
                flyGyro.CFrame = cam.CFrame
            end
        end)
    else
        if flyConn then flyConn:Disconnect() flyConn = nil end
        if flyBody then flyBody:Destroy() flyBody = nil end
        if flyGyro then flyGyro:Destroy() flyGyro = nil end
        H.PlatformStand = false
        H:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        H:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
    end
end

-- NOCLIP
local noclipConn = nil
local function ToggleNoclip()
    C.noclip = not C.noclip
    if C.noclip then
        for _, part in ipairs(CH:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
                part.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
            end
        end
        noclipConn = R.RenderStepped:Connect(function()
            if not C.noclip then return end
            local char = LP.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        for _, part in ipairs(CH:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
                part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.5, 0.5, 0.5)
            end
        end
    end
end

-- =============================================
-- GUI CREATION (TOUCH OPTIMIZED)
-- =============================================

local SG = Instance.new("ScreenGui")
SG.Name = "99NightsGUI"
SG.ResetOnSpawn = false
SG.Parent = G

local MF = Instance.new("Frame")
MF.Size = UDim2.new(0, 420, 0, 460)
MF.Position = UDim2.new(0.5, -210, 0.5, -230)
MF.BackgroundColor3 = Color3.fromRGB(12, 12, 28)
MF.BackgroundTransparency = 0.08
MF.BorderSizePixel = 0
MF.ClipsDescendants = false
MF.Parent = SG

-- Title
local TL = Instance.new("TextLabel")
TL.Size = UDim2.new(1, 0, 0, 32)
TL.Position = UDim2.new(0, 0, 0, 0)
TL.BackgroundColor3 = Color3.fromRGB(35, 30, 55)
TL.Text = "🔥 99 NIGHTS v3.0"
TL.TextColor3 = Color3.fromRGB(255, 180, 80)
TL.TextScaled = true
TL.Font = Enum.Font.GothamBold
TL.BorderSizePixel = 0
TL.Parent = MF

-- Tab Container
local TC = Instance.new("Frame")
TC.Size = UDim2.new(1, 0, 0, 36)
TC.Position = UDim2.new(0, 0, 0, 32)
TC.BackgroundTransparency = 1
TC.Parent = MF

local Tabs = {}
local CurrentTab = nil
local TabNames = {"BRING", "VISUAL", "PLAYER", "TP"}

for i, name in ipairs(TabNames) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.25, -2, 1, -4)
    btn.Position = UDim2.new((i-1)*0.25, 1, 0, 2)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(220,220,220)
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.BackgroundColor3 = Color3.fromRGB(40,40,55)
    btn.BorderSizePixel = 0
    btn.Parent = TC
    
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(1, -10, 1, -86)
    panel.Position = UDim2.new(0, 5, 0, 72)
    panel.BackgroundTransparency = 1
    panel.Visible = (i == 1)
    panel.Parent = MF
    
    Tabs[name] = {btn = btn, panel = panel}
    
    btn.MouseButton1Click:Connect(function()
        if CurrentTab then
            Tabs[CurrentTab].panel.Visible = false
            Tabs[CurrentTab].btn.BackgroundColor3 = Color3.fromRGB(40,40,55)
        end
        panel.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(80,80,120)
        CurrentTab = name
    end)
end

-- Helper: Create Button
local function CreateBtn(parent, text, y, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.92, 0, 0, 40)
    btn.Position = UDim2.new(0.04, 0, 0, y)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamMedium
    btn.BackgroundColor3 = color or Color3.fromRGB(55,55,85)
    btn.BorderSizePixel = 0
    btn.Parent = parent
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- Helper: Floating Text
local function FlashText(parent, text, color, duration)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 0, 28)
    lbl.Position = UDim2.new(0.25, 0, 0.75, 0)
    lbl.Text = text
    lbl.TextColor3 = color or Color3.fromRGB(0,255,0)
    lbl.BackgroundTransparency = 1
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = parent
    D:AddItem(lbl, duration or 2)
end

-- =============================================
-- TAB 1: BRING
-- =============================================
local PB = Tabs["BRING"].panel

CreateBtn(PB, "📦 BRING ALL", 10, Color3.fromRGB(200, 80, 80), function()
    local count = BringAll()
    FlashText(PB, "✅ " .. count .. " items brought", Color3.fromRGB(0,255,0))
end)

local InputItem = Instance.new("TextBox")
InputItem.Size = UDim2.new(0.5, 0, 0, 30)
InputItem.Position = UDim2.new(0.04, 0, 0, 60)
InputItem.PlaceholderText = "Item name (e.g., log)"
InputItem.Text = ""
InputItem.BackgroundColor3 = Color3.fromRGB(30,30,50)
InputItem.TextColor3 = Color3.fromRGB(200,200,200)
InputItem.BorderSizePixel = 0
InputItem.Parent = PB

CreateBtn(PB, "📦 BRING BY NAME", 100, Color3.fromRGB(200, 120, 80), function()
    local name = InputItem.Text
    if name ~= "" then
        local count = BringByName(name)
        if count > 0 then
            FlashText(PB, "✅ " .. count .. " '" .. name .. "' items", Color3.fromRGB(0,255,0))
        else
            FlashText(PB, "❌ No items found", Color3.fromRGB(255,0,0))
        end
        InputItem.Text = ""
    else
        FlashText(PB, "⚠️ Enter item name", Color3.fromRGB(255,200,0))
    end
end)

CreateBtn(PB, "🪵 BRING LOG (example)", 150, Color3.fromRGB(160, 120, 60), function()
    local count = BringByName("log")
    FlashText(PB, "✅ " .. count .. " logs brought", Color3.fromRGB(255, 200, 100))
end)

-- =============================================
-- TAB 2: VISUAL
-- =============================================
local VB = Tabs["VISUAL"].panel

CreateBtn(VB, "🌫️ REMOVE FOG", 10, Color3.fromRGB(80, 200, 120), function()
    RemoveFog()
    FlashText(VB, "🌫️ Fog removed", Color3.fromRGB(200,255,200))
end)

CreateBtn(VB, "🌙 NIGHT VISION", 60, Color3.fromRGB(200, 200, 80), function()
    NightVision()
    FlashText(VB, "🌙 NV ON", Color3.fromRGB(255,255,200))
end)

CreateBtn(VB, "👁️ SHOW NPC/MOB", 110, Color3.fromRGB(200, 100, 200), function()
    ShowNPCs()
    FlashText(VB, "👁️ ESP active", Color3.fromRGB(200,150,255))
end)

-- =============================================
-- TAB 3: PLAYER CONFIG
-- =============================================
local PLB = Tabs["PLAYER"].panel

CreateBtn(PLB, "🛡️ GOD MODE (TOGGLE)", 10, Color3.fromRGB(80, 120, 255), function()
    ToggleGod()
    FlashText(PLB, C.god and "🛡️ GOD ON" or "🛡️ GOD OFF", 
              C.god and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,100,100))
end)

CreateBtn(PLB, "✈️ FLY (TOGGLE)", 60, Color3.fromRGB(80, 200, 255), function()
    ToggleFly()
    FlashText(PLB, C.fly and "✈️ FLY ON" or "✈️ FLY OFF", 
              C.fly and Color3.fromRGB(0,255,255) or Color3.fromRGB(255,100,100))
end)

CreateBtn(PLB, "🌀 NOCLIP (TOGGLE)", 110, Color3.fromRGB(200, 100, 255), function()
    ToggleNoclip()
    FlashText(PLB, C.noclip and "🌀 NOCLIP ON" or "🌀 NOCLIP OFF", 
              C.noclip and Color3.fromRGB(200,0,255) or Color3.fromRGB(255,100,100))
end)

-- =============================================
-- TAB 4: TP
-- =============================================
local TPB = Tabs["TP"].panel

CreateBtn(TPB, "🔥 TP TO BONFIRE", 10, Color3.fromRGB(255, 120, 50), function()
    local ok = TpBonfire()
    FlashText(TPB, ok and "🔥 TP OK" or "⚠️ No fire found", 
              ok and Color3.fromRGB(255,150,0) or Color3.fromRGB(255,0,0))
end)

local InputPlayer = Instance.new("TextBox")
InputPlayer.Size = UDim2.new(0.5, 0, 0, 30)
InputPlayer.Position = UDim2.new(0.04, 0, 0, 60)
InputPlayer.PlaceholderText = "Player name"
InputPlayer.Text = ""
InputPlayer.BackgroundColor3 = Color3.fromRGB(30,30,50)
InputPlayer.TextColor3 = Color3.fromRGB(200,200,200)
InputPlayer.BorderSizePixel = 0
InputPlayer.Parent = TPB

CreateBtn(TPB, "📍 TP TO PLAYER", 100, Color3.fromRGB(100, 200, 255), function()
    local name = InputPlayer.Text
    if name ~= "" then
        local ok = TpPlayer(name)
        FlashText(TPB, ok and "✅ TP to " .. name or "❌ Player not found", 
                  ok and Color3.fromRGB(0,255,0) or Color3.fromRGB(255,0,0))
        InputPlayer.Text = ""
    else
        FlashText(TPB, "⚠️ Enter name", Color3.fromRGB(255,200,0))
    end
end)

-- =============================================
-- ACTIVATE FIRST TAB
-- =============================================
CurrentTab = "BRING"
Tabs["BRING"].btn.BackgroundColor3 = Color3.fromRGB(80,80,120)

-- =============================================
-- DRAG FUNCTIONALITY (TOUCH SUPPORT)
-- =============================================
local drag, dragStart, startPos = false, nil, nil
MF.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = true
        dragStart = input.Position
        startPos = MF.Position
    end
end)
MF.InputChanged:Connect(function(input)
    if drag and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        MF.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
MF.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        drag = false
    end
end)

-- =============================================
-- KEEPALIVE
-- =============================================
R.Heartbeat:Connect(function()
    if not SG.Parent then SG.Parent = G end
end)

print("[99NIGHTS] Script loaded successfully!")
print("[99NIGHTS] Drag the title bar to move the GUI.")
print("[99NIGHTS] All 9 functions ready.")
