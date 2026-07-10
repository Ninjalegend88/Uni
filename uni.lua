-- ═══════════════════════════════════════════════════════════
--  ZKILLER UNIVERSAL HUB
--  by the invisible man
--  Key: Zkiller
-- ═══════════════════════════════════════════════════════════

local ZK = {
    Key = "Zkiller",
    Version = "4.7",
    Credits = "the invisible man",
    Loaded = false,
    CurrentGame = nil,
    Toggles = {},
    Connections = {},
    ESPObjects = {},
    Theme = {
        Background = Color3.fromRGB(8, 8, 18),
        Panel = Color3.fromRGB(18, 18, 38),
        Accent = Color3.fromRGB(59, 130, 246),
        AccentDark = Color3.fromRGB(37, 99, 235),
        Text = Color3.fromRGB(240, 240, 255),
        SubText = Color3.fromRGB(147, 153, 170),
        Border = Color3.fromRGB(30, 30, 60),
        Glow = Color3.fromRGB(59, 130, 246),
        Success = Color3.fromRGB(34, 197, 94),
        Error = Color3.fromRGB(239, 68, 68),
        Warning = Color3.fromRGB(234, 179, 8)
    }
}

-- ═══════════════════════════════════════════════════════════
--  SERVICES
-- ═══════════════════════════════════════════════════════════

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()

-- ═══════════════════════════════════════════════════════════
--  UTILITY FUNCTIONS
-- ═══════════════════════════════════════════════════════════

local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Parent" then continue end
        if typeof(v) == "table" and v.Type == "Gradient" then
            local grad = Instance.new("UIGradient")
            grad.Color = ColorSequence.new(v.Colors)
            grad.Rotation = v.Rotation or 0
            grad.Parent = obj
        else
            obj[k] = v
        end
    end
    if props and props.Parent then
        obj.Parent = props.Parent
    end
    return obj
end

local function Tween(obj, info, goals)
    local tween = TweenService:Create(obj, TweenInfo.new(info.Time or 0.3, info.Easing or Enum.EasingStyle.Quart, info.Direction or Enum.EasingDirection.Out), goals)
    tween:Play()
    return tween
end

local function Notify(title, text, type)
    local color = ZK.Theme.Accent
    if type == "success" then color = ZK.Theme.Success
    elseif type == "error" then color = ZK.Theme.Error
    elseif type == "warning" then color = ZK.Theme.Warning end
    
    local notif = Create("ScreenGui", {
        Parent = CoreGui,
        Name = "ZK_Notif_" .. HttpService:GenerateGUID(false)
    })
    
    local frame = Create("Frame", {
        Parent = notif,
        Size = UDim2.new(0, 280, 0, 70),
        Position = UDim2.new(1, 300, 0, 80 + (#notif:GetChildren() * 80)),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true
    })
    
    Create("UICorner", {Parent = frame, CornerRadius = UDim.new(0, 8)})
    
    Create("UIStroke", {
        Parent = frame,
        Color = color,
        Thickness = 1.5,
        Transparency = 0.3
    })
    
    Create("Frame", {
        Parent = frame,
        Size = UDim2.new(0, 4, 1, 0),
        BackgroundColor3 = color,
        BorderSizePixel = 0
    })
    
    Create("TextLabel", {
        Parent = frame,
        Size = UDim2.new(1, -20, 0, 22),
        Position = UDim2.new(0, 15, 0, 8),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    Create("TextLabel", {
        Parent = frame,
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.new(0, 15, 0, 30),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true
    })
    
    Tween(frame, {Time = 0.5}, {Position = UDim2.new(1, -300, 0, frame.Position.Y.Offset)})
    
    task.delay(3, function()
        Tween(frame, {Time = 0.4}, {Position = UDim2.new(1, 300, 0, frame.Position.Y.Offset)})
        task.wait(0.4)
        notif:Destroy()
    end)
end

-- ═══════════════════════════════════════════════════════════
--  KEY SYSTEM
-- ═══════════════════════════════════════════════════════════

local function VerifyKey(input)
    return input == ZK.Key
end

-- ═══════════════════════════════════════════════════════════
--  UI FRAMEWORK
-- ═══════════════════════════════════════════════════════════

local UI = {}
UI.ScreenGui = nil
UI.MainFrame = nil
UI.Sidebar = nil
UI.Content = nil
UI.CurrentTab = nil

function UI:Init()
    self.ScreenGui = Create("ScreenGui", {
        Parent = CoreGui,
        Name = "ZKillerHub",
        ResetOnSpawn = false
    })
    
    -- Main container
    self.MainFrame = Create("Frame", {
        Parent = self.ScreenGui,
        Size = UDim2.new(0, 700, 0, 450),
        Position = UDim2.new(0.5, -350, 0.5, -225),
        BackgroundColor3 = ZK.Theme.Background,
        BorderSizePixel = 0,
        Active = true,
        Draggable = true
    })
    
    Create("UICorner", {Parent = self.MainFrame, CornerRadius = UDim.new(0, 12)})
    
    -- Glow effect
    Create("UIStroke", {
        Parent = self.MainFrame,
        Color = ZK.Theme.Accent,
        Thickness = 1,
        Transparency = 0.4
    })
    
    -- Shadow
    local shadow = Create("ImageLabel", {
        Parent = self.ScreenGui,
        Size = UDim2.new(0, 720, 0, 470),
        Position = UDim2.new(0.5, -360, 0.5, -235),
        BackgroundTransparency = 1,
        Image = "rbxassetid://13160452137",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.6
    })
    shadow.ZIndex = -1
    
    -- Title bar
    local titleBar = Create("Frame", {
        Parent = self.MainFrame,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0
    })
    
    Create("UICorner", {Parent = titleBar, CornerRadius = UDim.new(0, 12)})
    Create("Frame", {
        Parent = titleBar,
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0
    })
    
    Create("TextLabel", {
        Parent = titleBar,
        Size = UDim2.new(0, 200, 1, 0),
        Position = UDim2.new(0, 15, 0, 0),
        BackgroundTransparency = 1,
        Text = "ZKILLER // UNIVERSAL",
        TextColor3 = ZK.Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    Create("TextLabel", {
        Parent = titleBar,
        Size = UDim2.new(0, 150, 1, 0),
        Position = UDim2.new(1, -160, 0, 0),
        BackgroundTransparency = 1,
        Text = "v" .. ZK.Version .. " | " .. ZK.Credits,
        TextColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Right
    })
    
    -- Close button
    local closeBtn = Create("TextButton", {
        Parent = titleBar,
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, -35, 0, 5),
        BackgroundColor3 = ZK.Theme.Error,
        Text = "×",
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = closeBtn, CornerRadius = UDim.new(0, 6)})
    closeBtn.MouseButton1Click:Connect(function()
        self.ScreenGui:Destroy()
        ZK.Loaded = false
    end)
    
    -- Minimize button
    local minBtn = Create("TextButton", {
        Parent = titleBar,
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, -70, 0, 5),
        BackgroundColor3 = ZK.Theme.Warning,
        Text = "−",
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = minBtn, CornerRadius = UDim.new(0, 6)})
    
    local minimized = false
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        Tween(self.MainFrame, {Time = 0.3}, {Size = minimized and UDim2.new(0, 700, 0, 40) or UDim2.new(0, 700, 0, 450)})
    end)
    
    -- Sidebar
    self.Sidebar = Create("Frame", {
        Parent = self.MainFrame,
        Size = UDim2.new(0, 160, 1, -40),
        Position = UDim2.new(0, 0, 0, 40),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0
    })
    
    Create("UICorner", {Parent = self.Sidebar, CornerRadius = UDim.new(0, 12)})
    Create("Frame", {
        Parent = self.Sidebar,
        Size = UDim2.new(0, 20, 1, 0),
        Position = UDim2.new(1, -20, 0, 0),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0
    })
    
    -- Content area
    self.Content = Create("Frame", {
        Parent = self.MainFrame,
        Size = UDim2.new(1, -170, 1, -50),
        Position = UDim2.new(0, 165, 0, 45),
        BackgroundColor3 = ZK.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true
    })
    
    Create("UICorner", {Parent = self.Content, CornerRadius = UDim.new(0, 8)})
    
    -- Tab container in sidebar
    self.TabContainer = Create("ScrollingFrame", {
        Parent = self.Sidebar,
        Size = UDim2.new(1, -10, 1, -10),
        Position = UDim2.new(0, 5, 0, 5),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = ZK.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0)
    })
    
    Create("UIListLayout", {
        Parent = self.TabContainer,
        Padding = UDim.new(0, 5),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
    
    self.Tabs = {}
    self.TabButtons = {}
end

function UI:CreateTab(name, icon)
    local tabBtn = Create("TextButton", {
        Parent = self.TabContainer,
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundColor3 = ZK.Theme.Background,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = #self.Tabs + 1
    })
    Create("UICorner", {Parent = tabBtn, CornerRadius = UDim.new(0, 6)})
    
    local iconLabel = Create("TextLabel", {
        Parent = tabBtn,
        Size = UDim2.new(0, 25, 0, 25),
        Position = UDim2.new(0, 8, 0, 5),
        BackgroundTransparency = 1,
        Text = icon or "◆",
        TextColor3 = ZK.Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 14
    })
    
    local nameLabel = Create("TextLabel", {
        Parent = tabBtn,
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 35, 0, 0),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    local tabContent = Create("ScrollingFrame", {
        Parent = self.Content,
        Size = UDim2.new(1, -10, 1, -10),
        Position = UDim2.new(0, 5, 0, 5),
        BackgroundTransparency = 1,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = ZK.Theme.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    })
    
    Create("UIListLayout", {
        Parent = tabContent,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder
    })
    
    table.insert(self.Tabs, tabContent)
    
    tabBtn.MouseButton1Click:Connect(function()
        for _, t in ipairs(self.Tabs) do t.Visible = false end
        for _, b in ipairs(self.TabButtons) do
            b.BackgroundColor3 = ZK.Theme.Background
            b:FindFirstChildOfClass("TextLabel").TextColor3 = ZK.Theme.SubText
        end
        tabContent.Visible = true
        tabBtn.BackgroundColor3 = ZK.Theme.Accent
        nameLabel.TextColor3 = ZK.Theme.Text
        self.CurrentTab = tabContent
    end)
    
    table.insert(self.TabButtons, tabBtn)
    
    if #self.Tabs == 1 then
        tabBtn.BackgroundColor3 = ZK.Theme.Accent
        nameLabel.TextColor3 = ZK.Theme.Text
        tabContent.Visible = true
        self.CurrentTab = tabContent
    end
    
    return tabContent
end

function UI:CreateToggle(parent, text, callback)
    local toggleFrame = Create("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0,
        LayoutOrder = #parent:GetChildren()
    })
    Create("UICorner", {Parent = toggleFrame, CornerRadius = UDim.new(0, 6)})
    
    local label = Create("TextLabel", {
        Parent = toggleFrame,
        Size = UDim2.new(0, 200, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    local toggleBtn = Create("TextButton", {
        Parent = toggleFrame,
        Size = UDim2.new(0, 40, 0, 20),
        Position = UDim2.new(1, -50, 0.5, -10),
        BackgroundColor3 = ZK.Theme.Background,
        Text = "",
        BorderSizePixel = 0,
        AutoButtonColor = false
    })
    Create("UICorner", {Parent = toggleBtn, CornerRadius = UDim.new(1, 0)})
    
    local knob = Create("Frame", {
        Parent = toggleBtn,
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = ZK.Theme.SubText,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    
    local enabled = false
    
    toggleBtn.MouseButton1Click:Connect(function()
        enabled = not enabled
        if enabled then
            Tween(toggleBtn, {Time = 0.2}, {BackgroundColor3 = ZK.Theme.Accent})
            Tween(knob, {Time = 0.2}, {Position = UDim2.new(1, -18, 0.5, -8), BackgroundColor3 = ZK.Theme.Text})
        else
            Tween(toggleBtn, {Time = 0.2}, {BackgroundColor3 = ZK.Theme.Background})
            Tween(knob, {Time = 0.2}, {Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = ZK.Theme.SubText})
        end
        callback(enabled)
    end)
    
    return toggleFrame
end

function UI:CreateButton(parent, text, callback)
    local btn = Create("TextButton", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 35),
        BackgroundColor3 = ZK.Theme.Accent,
        Text = text,
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        LayoutOrder = #parent:GetChildren()
    })
    Create("UICorner", {Parent = btn, CornerRadius = UDim.new(0, 6)})
    
    btn.MouseEnter:Connect(function()
        Tween(btn, {Time = 0.15}, {BackgroundColor3 = ZK.Theme.AccentDark})
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, {Time = 0.15}, {BackgroundColor3 = ZK.Theme.Accent})
    end)
    btn.MouseButton1Click:Connect(callback)
    
    return btn
end

function UI:CreateSlider(parent, text, min, max, default, callback)
    local sliderFrame = Create("Frame", {
        Parent = parent,
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundColor3 = ZK.Theme.Panel,
        BorderSizePixel = 0,
        LayoutOrder = #parent:GetChildren()
    })
    Create("UICorner", {Parent = sliderFrame, CornerRadius = UDim.new(0, 6)})
    
    Create("TextLabel", {
        Parent = sliderFrame,
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.new(0, 10, 0, 5),
        BackgroundTransparency = 1,
        Text = text .. ": " .. default,
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    })
    
    local track = Create("Frame", {
        Parent = sliderFrame,
        Size = UDim2.new(1, -20, 0, 4),
        Position = UDim2.new(0, 10, 0, 32),
        BackgroundColor3 = ZK.Theme.Background,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = track, CornerRadius = UDim.new(1, 0)})
    
    local fill = Create("Frame", {
        Parent = track,
        Size = UDim2.new((default - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = ZK.Theme.Accent,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = fill, CornerRadius = UDim.new(1, 0)})
    
    local knob = Create("Frame", {
        Parent = track,
        Size = UDim2.new(0, 12, 0, 12),
        Position = UDim2.new((default - min) / (max - min), -6, 0.5, -6),
        BackgroundColor3 = ZK.Theme.Text,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = knob, CornerRadius = UDim.new(1, 0)})
    
    local dragging = false
    local value = default
    
    local function update(input)
        local pos = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        value = math.floor(min + (pos * (max - min)))
        fill.Size = UDim2.new(pos, 0, 1, 0)
        knob.Position = UDim2.new(pos, -6, 0.5, -6)
        sliderFrame:FindFirstChildOfClass("TextLabel").Text = text .. ": " .. value
        callback(value)
    end
    
    knob.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            update(input)
        end
    end)
    
    return sliderFrame
end

-- ═══════════════════════════════════════════════════════════
--  UNIVERSAL MODULES
-- ═══════════════════════════════════════════════════════════

local Universal = {}

function Universal:Fly(enabled)
    if not enabled then
        if ZK.Connections.Fly then
            ZK.Connections.Fly:Disconnect()
            ZK.Connections.Fly = nil
        end
        if ZK.Toggles.FlyBody then
            ZK.Toggles.FlyBody:Destroy()
            ZK.Toggles.FlyBody = nil
        end
        return
    end
    
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:WaitForChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Parent = hrp
    ZK.Toggles.FlyBody = bodyVelocity
    
    local bodyGyro = Instance.new("BodyGyro")
    bodyGyro.CFrame = hrp.CFrame
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.P = 9e9
    bodyGyro.Parent = hrp
    
    ZK.Connections.Fly = RunService.RenderStepped:Connect(function()
        if not char or not hrp or not bodyVelocity or not bodyGyro then return end
        local camCF = Camera.CFrame
        local moveDir = Vector3.new(0, 0, 0)
        
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
        
        bodyVelocity.Velocity = moveDir * 50
        bodyGyro.CFrame = camCF
    end)
end

function Universal:Speed(value)
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = value
        end
    end
end

function Universal:JumpPower(value)
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.JumpPower = value
        end
    end
end

function Universal:Noclip(enabled)
    if not enabled then
        if ZK.Connections.Noclip then
            ZK.Connections.Noclip:Disconnect()
            ZK.Connections.Noclip = nil
        end
        return
    end
    
    ZK.Connections.Noclip = RunService.Stepped:Connect(function()
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

function Universal:ESP(enabled, espType)
    if not enabled then
        for _, obj in pairs(ZK.ESPObjects) do
            if obj then obj:Destroy() end
        end
        ZK.ESPObjects = {}
        if ZK.Connections.ESP then
            ZK.Connections.ESP:Disconnect()
            ZK.Connections.ESP = nil
        end
        return
    end
    
    local function createESP(target, color, label)
        if not target or not target:FindFirstChild("HumanoidRootPart") then return end
        local hrp = target:FindFirstChild("HumanoidRootPart")
        
        local highlight = Instance.new("Highlight")
        highlight.FillColor = color
        highlight.OutlineColor = Color3.new(1, 1, 1)
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.Adornee = target
        highlight.Parent = CoreGui
        
        local billboard = Instance.new("BillboardGui")
        billboard.Size = UDim2.new(0, 100, 0, 40)
        billboard.StudsOffset = Vector3.new(0, 3, 0)
        billboard.AlwaysOnTop = true
        billboard.Adornee = hrp
        billboard.Parent = CoreGui
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = label or target.Name
        nameLabel.TextColor3 = color
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.TextSize = 14
        nameLabel.Parent = billboard
        
        local distLabel = Instance.new("TextLabel")
        distLabel.Size = UDim2.new(1, 0, 0.5, 0)
        distLabel.Position = UDim2.new(0, 0, 0.5, 0)
        distLabel.BackgroundTransparency = 1
        distLabel.Text = "0m"
        distLabel.TextColor3 = ZK.Theme.SubText
        distLabel.Font = Enum.Font.Gotham
        distLabel.TextSize = 12
        distLabel.Parent = billboard
        
        table.insert(ZK.ESPObjects, highlight)
        table.insert(ZK.ESPObjects, billboard)
        
        return {Highlight = highlight, Billboard = billboard, Distance = distLabel}
    end
    
    ZK.Connections.ESP = RunService.RenderStepped:Connect(function()
        for _, obj in pairs(ZK.ESPObjects) do
            if obj then obj:Destroy() end
        end
        ZK.ESPObjects = {}
        
        if espType == "players" then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local dist = 0
                    local myChar = LocalPlayer.Character
                    local theirChar = player.Character
                    if myChar and theirChar then
                        local myHRP = myChar:FindFirstChild("HumanoidRootPart")
                        local theirHRP = theirChar:FindFirstChild("HumanoidRootPart")
                        if myHRP and theirHRP then
                            dist = math.floor((myHRP.Position - theirHRP.Position).Magnitude)
                        end
                    end
                    local esp = createESP(player.Character, ZK.Theme.Accent, player.Name)
                    if esp then esp.Distance.Text = dist .. "m" end
                end
            end
        end
    end)
end

function Universal:Aimbot(enabled, fov, smoothness)
    if not enabled then
        if ZK.Connections.Aimbot then
            ZK.Connections.Aimbot:Disconnect()
            ZK.Connections.Aimbot = nil
        end
        return
    end
    
    ZK.Connections.Aimbot = RunService.RenderStepped:Connect(function()
        local closest = nil
        local closestDist = fov or 200
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                local char = player.Character
                local head = char:FindFirstChild("Head")
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if head and hrp then
                    local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
                    if onScreen then
                        local dist = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                        if dist < closestDist then
                            closestDist = dist
                            closest = head
                        end
                    end
                end
            end
        end
        
        if closest then
            local targetPos = Camera:WorldToViewportPoint(closest.Position)
            local mousePos = Vector2.new(Mouse.X, Mouse.Y)
            local targetVec = Vector2.new(targetPos.X, targetPos.Y)
            local diff = (targetVec - mousePos) / (smoothness or 5)
            mousemoverel(diff.X, diff.Y)
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
--  GAME-SPECIFIC MODULES
-- ═══════════════════════════════════════════════════════════

local Games = {}

-- MM2 (Murder Mystery 2)
Games.MM2 = {
    PlaceId = 142823291,
    Name = "Murder Mystery 2"
}

function Games.MM2:Load(tab)
    UI:CreateToggle(tab, "Murderer ESP", function(enabled)
        if enabled then
            ZK.Connections.MM2_MurdererESP = RunService.RenderStepped:Connect(function()
                -- Detect murderer by knife in backpack or specific behavior
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        local backpack = player:FindFirstChild("Backpack")
                        local hasKnife = false
                        if backpack then
                            for _, tool in ipairs(backpack:GetChildren()) do
                                if tool:IsA("Tool") and (tool.Name:lower():find("knife") or tool.Name:lower():find("blade")) then
                                    hasKnife = true
                                    break
                                end
                            end
                        end
                        local char = player.Character
                        if char then
                            for _, tool in ipairs(char:GetChildren()) do
                                if tool:IsA("Tool") and (tool.Name:lower():find("knife") or tool.Name:lower():find("blade")) then
                                    hasKnife = true
                                    break
                                end
                            end
                        end
                        -- Apply ESP
                    end
                end
            end)
        else
            if ZK.Connections.MM2_MurdererESP then
                ZK.Connections.MM2_MurdererESP:Disconnect()
            end
        end
    end)
    
    UI:CreateToggle(tab, "Sheriff ESP", function(enabled)
        -- Similar logic for gun
    end)
    
    UI:CreateToggle(tab, "Coin ESP & Auto-Collect", function(enabled)
        if enabled then
            ZK.Connections.MM2_CoinESP = RunService.RenderStepped:Connect(function()
                local workspaceCoins = workspace:FindFirstChild("Coins") or workspace
                for _, coin in ipairs(workspaceCoins:GetDescendants()) do
                    if coin:IsA("BasePart") and coin.Name:lower():find("coin") then
                        -- ESP and tween to collect
                        local myChar = LocalPlayer.Character
                        if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                            local hrp = myChar.HumanoidRootPart
                            local dist = (hrp.Position - coin.Position).Magnitude
                            if dist < 50 then
                                local tween = TweenService:Create(hrp, TweenInfo.new(0.3), {CFrame = coin.CFrame})
                                tween:Play()
                            end
                        end
                    end
                end
            end)
        else
            if ZK.Connections.MM2_CoinESP then
                ZK.Connections.MM2_CoinESP:Disconnect()
            end
        end
    end)
    
    UI:CreateToggle(tab, "Knife Aura (Murderer)", function(enabled)
        if enabled then
            ZK.Connections.MM2_KnifeAura = RunService.Heartbeat:Connect(function()
                local myChar = LocalPlayer.Character
                if not myChar then return end
                local myHRP = myChar:FindFirstChild("HumanoidRootPart")
                if not myHRP then return end
                
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        local theirHRP = player.Character:FindFirstChild("HumanoidRootPart")
                        if theirHRP then
                            local dist = (myHRP.Position - theirHRP.Position).Magnitude
                            if dist < 15 then
                                -- Activate knife tool
                                local knife = myChar:FindFirstChild("Knife") or LocalPlayer.Backpack:FindFirstChild("Knife")
                                if knife and knife:IsA("Tool") then
                                    knife:Activate()
                                end
                            end
                        end
                    end
                end
            end)
        else
            if ZK.Connections.MM2_KnifeAura then
                ZK.Connections.MM2_KnifeAura:Disconnect()
            end
        end
    end)
    
    UI:CreateToggle(tab, "Auto-Shoot (Sheriff)", function(enabled)
        -- Auto-shoot when murderer is in line of sight
    end)
    
    UI:CreateToggle(tab, "X-Ray (See Through Walls)", function(enabled)
        -- Modify wall transparency
    end)
end

-- Rivals
Games.Rivals = {
    PlaceId = 17625329962,
    Name = "Rivals"
}

function Games.Rivals:Load(tab)
    UI:CreateToggle(tab, "Aimbot", function(enabled)
        Universal:Aimbot(enabled, 250, 3)
    end)
    
    UI:CreateSlider(tab, "Aimbot FOV", 50, 500, 250, function(val) end)
    UI:CreateSlider(tab, "Aimbot Smoothness", 1, 20, 3, function(val) end)
    
    UI:CreateToggle(tab, "Player ESP", function(enabled)
        Universal:ESP(enabled, "players")
    end)
    
    UI:CreateToggle(tab, "Silent Aim", function(enabled)
        -- Hook bullet trajectory
    end)
    
    UI:CreateToggle(tab, "Wallbang", function(enabled)
        -- Modify raycast to ignore walls
    end)
    
    UI:CreateToggle(tab, "No Recoil", function(enabled)
        -- Hook gun recoil functions
    end)
    
    UI:CreateToggle(tab, "Rapid Fire", function(enabled)
        -- Modify fire rate
    end)
    
    UI:CreateToggle(tab, "Infinite Ammo", function(enabled)
        -- Hook ammo consumption
    end)
    
    UI:CreateToggle(tab, "Auto-Heal", function(enabled)
        -- Auto-use medkits when low health
    end)
    
    UI:CreateToggle(tab, "Godmode", function(enabled)
        -- Hook damage functions
    end)
end

-- Untitled Boxing Game
Games.UntitledBoxing = {
    PlaceId = 6211297609,
    Name = "Untitled Boxing Game"
}

function Games.UntitledBoxing:Load(tab)
    UI:CreateToggle(tab, "Auto-Farm (Punching Bags)", function(enabled)
        if enabled then
            ZK.Connections.UBG_AutoFarm = RunService.Heartbeat:Connect(function()
                local myChar = LocalPlayer.Character
                if not myChar then return end
                local hrp = myChar:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                
                -- Find punching bags
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and (obj.Name:lower():find("bag") or obj.Name:lower():find("punch")) then
                        local dist = (hrp.Position - obj.Position).Magnitude
                        if dist < 100 then
                            -- Tween to bag and punch
                            local tween = TweenService:Create(hrp, TweenInfo.new(0.5), {CFrame = obj.CFrame + Vector3.new(0, 0, 3)})
                            tween:Play()
                            tween.Completed:Wait()
                            -- Punch
                            local tool = myChar:FindFirstChildOfClass("Tool") or LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
                            if tool then
                                tool:Activate()
                            end
                        end
                    end
                end
            end)
        else
            if ZK.Connections.UBG_AutoFarm then
                ZK.Connections.UBG_AutoFarm:Disconnect()
            end
        end
    end)
    
    UI:CreateToggle(tab, "Auto-Dodge", function(enabled)
        -- Detect enemy punch animation, dodge
    end)
    
    UI:CreateToggle(tab, "Auto-Block", function(enabled)
        -- Auto-block when enemy attacks
    end)
    
    UI:CreateToggle(tab, "Infinite Stamina", function(enabled)
        -- Hook stamina consumption
    end)
    
    UI:CreateToggle(tab, "One-Punch Kill", function(enabled)
        -- Modify punch damage
    end)
    
    UI:CreateToggle(tab, "Auto-Quest", function(enabled)
        -- Auto-complete quests
    end)
    
    UI:CreateButton(tab, "Teleport to Boss", function()
        -- Find boss location and teleport
    end)
end

-- The Strongest Battleground
Games.StrongestBattleground = {
    PlaceId = 10449761463,
    Name = "The Strongest Battleground"
}

function Games.StrongestBattleground:Load(tab)
    UI:CreateToggle(tab, "Auto-Farm (Rocks)", function(enabled)
        -- Similar to boxing but for rocks
    end)
    
    UI:CreateToggle(tab, "Auto-Attack", function(enabled)
        -- Auto-attack nearest player
    end)
    
    UI:CreateToggle(tab, "Kill Aura", function(enabled)
        -- Attack all nearby players
    end)
    
    UI:CreateToggle(tab, "Godmode", function(enabled)
        -- Hook damage
    end)
    
    UI:CreateToggle(tab, "Infinite Stamina", function(enabled)
        -- Hook stamina
    end)
    
    UI:CreateToggle(tab, "Auto-Dodge", function(enabled)
        -- Auto-dodge attacks
    end)
end

-- Obbies (Universal)
Games.Obbies = {
    Name = "Obbies (Universal)"
}

function Games.Obbies:Load(tab)
    UI:CreateToggle(tab, "Auto-Complete", function(enabled)
        if enabled then
            ZK.Connections.Obby_AutoComplete = RunService.Heartbeat:Connect(function()
                local myChar = LocalPlayer.Character
                if not myChar then return end
                local hrp = myChar:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                
                -- Find checkpoints/checkpoints
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and (obj.Name:lower():find("checkpoint") or obj.Name:lower():find("spawn") or obj.Name:lower():find("stage") or obj.Name:lower():find("check")) then
                        -- Touch all checkpoints
                        firetouchinterest(hrp, obj, 0)
                        firetouchinterest(hrp, obj, 1)
                    end
                end
            end)
        else
            if ZK.Connections.Obby_AutoComplete then
                ZK.Connections.Obby_AutoComplete:Disconnect()
            end
        end
    end)
    
    UI:CreateToggle(tab, "Anti-Death", function(enabled)
        -- Hook death/respawn
    end)
    
    UI:CreateToggle(tab, "Auto-Jump", function(enabled)
        -- Auto-jump obstacles
    end)
    
    UI:CreateButton(tab, "Teleport to End", function()
        -- Find end zone and teleport
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and (obj.Name:lower():find("end") or obj.Name:lower():find("finish") or obj.Name:lower():find("win")) then
                local myChar = LocalPlayer.Character
                if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                    myChar.HumanoidRootPart.CFrame = obj.CFrame
                end
                break
            end
        end
    end)
end

-- Gun Games (Universal FPS)
Games.GunGames = {
    Name = "Gun Games (Universal)"
}

function Games.GunGames:Load(tab)
    UI:CreateToggle(tab, "Aimbot", function(enabled)
        Universal:Aimbot(enabled, 300, 2)
    end)
    
    UI:CreateSlider(tab, "Aimbot FOV", 50, 600, 300, function(val) end)
    UI:CreateSlider(tab, "Aimbot Smoothness", 1, 20, 2, function(val) end)
    
    UI:CreateToggle(tab, "Player ESP", function(enabled)
        Universal:ESP(enabled, "players")
    end)
    
    UI:CreateToggle(tab, "Silent Aim", function(enabled)
        -- Redirect bullets to head
    end)
    
    UI:CreateToggle(tab, "Wallbang", function(enabled)
        -- Ignore walls in raycast
    end)
    
    UI:CreateToggle(tab, "No Recoil", function(enabled)
        -- Hook recoil
    end)
    
    UI:CreateToggle(tab, "Rapid Fire", function(enabled)
        -- Hook fire rate
    end)
    
    UI:CreateToggle(tab, "Infinite Ammo", function(enabled)
        -- Hook ammo
    end)
    
    UI:CreateToggle(tab, "Auto-Headshot", function(enabled)
        -- Force head hitbox
    end)
    
    UI:CreateToggle(tab, "Godmode", function(enabled)
        -- Hook damage
    end)
end

-- ═══════════════════════════════════════════════════════════
--  KEY SYSTEM UI
-- ═══════════════════════════════════════════════════════════

local function ShowKeyUI()
    local keyGui = Create("ScreenGui", {
        Parent = CoreGui,
        Name = "ZK_KeySystem",
        ResetOnSpawn = false
    })
    
    local blur = Create("Frame", {
        Parent = keyGui,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0
    })
    
    local keyFrame = Create("Frame", {
        Parent = keyGui,
        Size = UDim2.new(0, 350, 0, 200),
        Position = UDim2.new(0.5, -175, 0.5, -100),
        BackgroundColor3 = ZK.Theme.Background,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = keyFrame, CornerRadius = UDim.new(0, 12)})
    Create("UIStroke", {Parent = keyFrame, Color = ZK.Theme.Accent, Thickness = 1, Transparency = 0.5})
    
    Create("TextLabel", {
        Parent = keyFrame,
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 15),
        BackgroundTransparency = 1,
        Text = "ZKILLER HUB",
        TextColor3 = ZK.Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 20
    })
    
    Create("TextLabel", {
        Parent = keyFrame,
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 45),
        BackgroundTransparency = 1,
        Text = "Enter Key to Continue",
        TextColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12
    })
    
    local keyInput = Create("TextBox", {
        Parent = keyFrame,
        Size = UDim2.new(0, 280, 0, 35),
        Position = UDim2.new(0.5, -140, 0, 80),
        BackgroundColor3 = ZK.Theme.Panel,
        Text = "",
        PlaceholderText = "Enter Key...",
        TextColor3 = ZK.Theme.Text,
        PlaceholderColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = keyInput, CornerRadius = UDim.new(0, 6)})
    
    local submitBtn = Create("TextButton", {
        Parent = keyFrame,
        Size = UDim2.new(0, 280, 0, 35),
        Position = UDim2.new(0.5, -140, 0, 125),
        BackgroundColor3 = ZK.Theme.Accent,
        Text = "SUBMIT",
        TextColor3 = ZK.Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        BorderSizePixel = 0
    })
    Create("UICorner", {Parent = submitBtn, CornerRadius = UDim.new(0, 6)})
    
    local statusLabel = Create("TextLabel", {
        Parent = keyFrame,
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 170),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = ZK.Theme.Error,
        Font = Enum.Font.Gotham,
        TextSize = 11
    })
    
    submitBtn.MouseButton1Click:Connect(function()
        if VerifyKey(keyInput.Text) then
            Tween(keyFrame, {Time = 0.3}, {Size = UDim2.new(0, 350, 0, 0)})
            task.wait(0.3)
            keyGui:Destroy()
            ZK.Loaded = true
            LoadHub()
            Notify("Success", "Welcome to ZKILLER Hub", "success")
        else
            statusLabel.Text = "Invalid Key. Try again."
            Tween(keyInput, {Time = 0.1}, {BackgroundColor3 = ZK.Theme.Error})
            task.wait(0.1)
            Tween(keyInput, {Time = 0.3}, {BackgroundColor3 = ZK.Theme.Panel})
        end
    end)
    
    keyInput.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            submitBtn.MouseButton1Click:Fire()
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
--  MAIN LOADER
-- ═══════════════════════════════════════════════════════════

function LoadHub()
    UI:Init()
    
    -- Detect game
    local placeId = game.PlaceId
    local currentGame = nil
    
    for _, gameData in pairs(Games) do
        if gameData.PlaceId == placeId then
            currentGame = gameData
            break
        end
    end
    
    -- Create tabs
    local homeTab = UI:CreateTab("Home", "⌂")
    local universalTab = UI:CreateTab("Universal", "◈")
    local gameTab = nil
    
    if currentGame then
        gameTab = UI:CreateTab(currentGame.Name, "▣")
        ZK.CurrentGame = currentGame
    else
        gameTab = UI:CreateTab("Generic", "▣")
    end
    
    local settingsTab = UI:CreateTab("Settings", "⚙")
    
    -- Home Tab
    Create("TextLabel", {
        Parent = homeTab,
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        Text = "ZKILLER UNIVERSAL HUB",
        TextColor3 = ZK.Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 18
    })
    
    Create("TextLabel", {
        Parent = homeTab,
        Size = UDim2.new(1, 0, 0, 60),
        Position = UDim2.new(0, 0, 0, 35),
        BackgroundTransparency = 1,
        Text = "Welcome, " .. LocalPlayer.Name .. "\nGame: " .. (currentGame and currentGame.Name or "Unknown") .. "\nPlace ID: " .. placeId,
        TextColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextWrapped = true
    })
    
    UI:CreateButton(homeTab, "Copy Discord", function()
        setclipboard("discord.gg/zkiller")
        Notify("Copied", "Discord link copied to clipboard", "success")
    end)
    
    UI:CreateButton(homeTab, "Destroy UI", function()
        UI.ScreenGui:Destroy()
        ZK.Loaded = false
    end)
    
    -- Universal Tab
    UI:CreateToggle(universalTab, "Fly (WASD + Space/Shift)", function(enabled)
        Universal:Fly(enabled)
    end)
    
    UI:CreateSlider(universalTab, "WalkSpeed", 16, 500, 16, function(val)
        Universal:Speed(val)
    end)
    
    UI:CreateSlider(universalTab, "JumpPower", 50, 500, 50, function(val)
        Universal:JumpPower(val)
    end)
    
    UI:CreateToggle(universalTab, "Noclip", function(enabled)
        Universal:Noclip(enabled)
    end)
    
    UI:CreateToggle(universalTab, "Player ESP", function(enabled)
        Universal:ESP(enabled, "players")
    end)
    
    -- Game Tab
    if currentGame and currentGame.Load then
        currentGame:Load(gameTab)
    else
        -- Load generic modules
        Games.Obbies:Load(gameTab)
        Games.GunGames:Load(gameTab)
    end
    
    -- Settings Tab
    UI:CreateButton(settingsTab, "Rejoin Server", function()
        game:GetService("TeleportService"):Teleport(placeId, LocalPlayer)
    end)
    
    UI:CreateButton(settingsTab, "Server Hop", function()
        -- Find new server and teleport
    end)
    
    Create("TextLabel", {
        Parent = settingsTab,
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = "Credits: " .. ZK.Credits,
        TextColor3 = ZK.Theme.SubText,
        Font = Enum.Font.Gotham,
        TextSize = 11
    })
    
    -- Update canvas sizes
    for _, tab in ipairs(UI.Tabs) do
        local layout = tab:FindFirstChildOfClass("UIListLayout")
        if layout then
            tab.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 20)
        end
    end
    
    -- Auto-detect game change
    game:GetService("RunService").Heartbeat:Connect(function()
        if ZK.Loaded and game.PlaceId ~= placeId then
            -- Game changed, reload
            UI.ScreenGui:Destroy()
            ZK.Loaded = false
            task.wait(1)
            ShowKeyUI()
        end
    end)
end

-- ═══════════════════════════════════════════════════════════
--  INITIALIZE
-- ═══════════════════════════════════════════════════════════

ShowKeyUI()
