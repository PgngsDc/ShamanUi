local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local Util = require(script.Parent.Util)
local Signal = require(script.Parent.Signal)
local Tab = require(script.Parent.Tab)

local Window = {}
Window.__index = Window

local function text(parent, value, size, color, bold)
    return Util.Make("TextLabel", {
        BackgroundTransparency = 1, Text = tostring(value or ""), TextColor3 = color,
        Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = size or 12, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1),
    }, parent)
end

local function tween(service, object, duration, properties, style, direction)
    return Util.Tween(service, object, duration, properties, style or Enum.EasingStyle.Quint, direction)
end

function Window.new(library, options)
    local self = setmetatable({}, Window)
    self.Library, self.Options, self.Theme = library, options, library.Theme
    self.Tabs, self.Sections, self.Connections = {}, {}, {}
    self.Destroyed, self.Minimized, self.Maximized = false, false, false
    self.ActiveTab = nil
    self.Changed = Signal.new()
    self.Id = HttpService:GenerateGUID(false)

    local player = Players.LocalPlayer
    assert(player, "ShamanUi windows must be created from a LocalScript")
    local parent = options.Parent
    if not parent then
        local gethuiFunction = gethui
        if type(gethuiFunction) == "function" then
            local ok, hiddenGui = pcall(gethuiFunction)
            if ok and hiddenGui then parent = hiddenGui end
        end
        if not parent then
            local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
            parent = ok and coreGui or player:WaitForChild("PlayerGui")
        end
    end

    self.Gui = Util.Make("ScreenGui", {
        Name = "ShamanUi_" .. self.Id, ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = false,
        DisplayOrder = options.DisplayOrder or 20,
    }, parent)

    self.Shadow = Util.Make("Frame", {
        Name = "WindowShadow", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = options.Position or UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(940, 620),
        BackgroundColor3 = self.Theme.Accent, BackgroundTransparency = 0.88,
        BorderSizePixel = 0, ZIndex = 0,
    }, self.Gui)
    Util.Corner(self.Shadow, 22)

    self.Root = Util.Make("Frame", {
        Name = "Root", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = options.Position or UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(900, 590),
        BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 1,
    }, self.Gui)
    Util.Corner(self.Root, options.CornerRadius or 18)
    self.Outline = Util.Stroke(self.Root, self.Theme.Stroke, 0.12, 1)
    self.RootGradient = Util.Make("UIGradient", {
        Rotation = 115,
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, self.Theme.SurfaceAlt),
            ColorSequenceKeypoint.new(0.42, self.Theme.Background),
            ColorSequenceKeypoint.new(1, self.Theme.Background),
        }),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 0),
        }),
    }, self.Root)

    self.Topbar = Util.Make("Frame", {
        Name = "Topbar", BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 76), ZIndex = 3,
    }, self.Root)
    Util.Padding(self.Topbar, 22, 20, 0, 0)

    self.Logo = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.AccentDark, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 18), Size = UDim2.fromOffset(40, 40),
        ZIndex = 4,
    }, self.Topbar)
    Util.Corner(self.Logo, 12)
    Util.Make("UIGradient", {
        Rotation = 35,
        Color = ColorSequence.new(self.Theme.Accent, self.Theme.AccentDark),
    }, self.Logo)
    local logoText = text(self.Logo, options.LogoText or "S", 17, self.Theme.White, true)
    logoText.TextXAlignment = Enum.TextXAlignment.Center
    logoText.ZIndex = 5

    self.Title = text(self.Topbar, options.Title or "ShamanUi", 15, self.Theme.Text, true)
    self.Title.Position = UDim2.fromOffset(52, 13)
    self.Title.Size = UDim2.new(0.55, -52, 0, 22)
    self.Title.ZIndex = 4

    self.Subtitle = text(self.Topbar, options.Subtitle or "A cleaner way to build", 10, self.Theme.Muted, false)
    self.Subtitle.Position = UDim2.fromOffset(52, 36)
    self.Subtitle.Size = UDim2.new(0.55, -52, 0, 16)
    self.Subtitle.ZIndex = 4

    self.TopActions = Util.Make("Frame", {
        BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(116, 34), ZIndex = 4,
    }, self.Topbar)
    Util.List(self.TopActions, Enum.FillDirection.Horizontal, 7)
    self.MinimizeButton = self:_Action(self.TopActions, "−", 34)
    self.MaximizeButton = self:_Action(self.TopActions, "□", 34)
    self.CloseButton = self:_Action(self.TopActions, "×", 34)

    self.Sidebar = Util.Make("Frame", {
        Name = "Sidebar", Position = UDim2.fromOffset(14, 84),
        Size = UDim2.new(0, options.SidebarWidth or 202, 1, -100),
        BackgroundColor3 = self.Theme.Sidebar, BorderSizePixel = 0, ZIndex = 2,
    }, self.Root)
    Util.Corner(self.Sidebar, 15)
    self.SidebarStroke = Util.Stroke(self.Sidebar, self.Theme.Stroke, 0.62, 1)

    self.TabList = Util.Make("ScrollingFrame", {
        Name = "TabList", BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(9, 12), Size = UDim2.new(1, -18, 1, -94),
        ScrollBarThickness = 2, ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(), ZIndex = 3,
    }, self.Sidebar)
    self.TabLayout = Util.List(self.TabList, Enum.FillDirection.Vertical, 7)

    self.Profile = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.Surface, BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 9, 1, -9),
        Size = UDim2.new(1, -18, 0, 62), ZIndex = 3,
    }, self.Sidebar)
    Util.Corner(self.Profile, 11)
    self.ProfileStroke = Util.Stroke(self.Profile, self.Theme.Stroke, 0.72, 1)
    self.ProfileName = text(self.Profile, options.ProfileName or player.DisplayName, 11, self.Theme.Text, true)
    self.ProfileName.Position = UDim2.fromOffset(12, 10)
    self.ProfileName.Size = UDim2.new(1, -24, 0, 18)
    self.ProfileSubtitle = text(self.Profile, options.ProfileSubtitle or "Workspace", 9, self.Theme.Muted, false)
    self.ProfileSubtitle.Position = UDim2.fromOffset(12, 32)
    self.ProfileSubtitle.Size = UDim2.new(1, -24, 0, 15)

    self.Content = Util.Make("Frame", {
        Name = "Content", BackgroundTransparency = 1,
        Position = UDim2.fromOffset((options.SidebarWidth or 202) + 28, 84),
        Size = UDim2.new(1, -(options.SidebarWidth or 202) - 42, 1, -100), ZIndex = 2,
    }, self.Root)
    self.PageHost = Util.Make("Frame", {
        Name = "PageHost", BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 2,
    }, self.Content)

    self:_BindWindowControls()
    self:_BindDragging()
    self:_AnimateIn()
    return self
end

function Window:_AnimateIn()
    self.Root.Size = UDim2.fromOffset(850, 550)
    self.Root.BackgroundTransparency = 1
    self.Shadow.BackgroundTransparency = 1
    self.Outline.Transparency = 1
    tween(TweenService, self.Root, 0.42, {
        Size = self.Options.Size or UDim2.fromOffset(940, 620),
        BackgroundTransparency = 0,
    }, Enum.EasingStyle.Back)
    tween(TweenService, self.Shadow, 0.38, { BackgroundTransparency = 0.88 })
    tween(TweenService, self.Outline, 0.38, { Transparency = 0.12 })
end

function Window:_Action(parent, glyph, width)
    local button = Util.Make("TextButton", {
        AutoButtonColor = false, Text = glyph, TextColor3 = self.Theme.Muted,
        TextSize = 16, Font = Enum.Font.GothamMedium,
        BackgroundColor3 = self.Theme.Surface, BackgroundTransparency = 0.12,
        BorderSizePixel = 0, Size = UDim2.fromOffset(width or 34, 32), ZIndex = 5,
    }, parent)
    Util.Corner(button, 10)
    local stroke = Util.Stroke(button, self.Theme.Stroke, 0.72, 1)
    self:_Track(button.MouseEnter:Connect(function()
        tween(TweenService, button, 0.16, {
            BackgroundColor3 = self.Theme.Hover, TextColor3 = self.Theme.Text,
        })
        tween(TweenService, stroke, 0.16, { Transparency = 0.35 })
    end))
    self:_Track(button.MouseLeave:Connect(function()
        if button.Parent then
            tween(TweenService, button, 0.18, {
                BackgroundColor3 = self.Theme.Surface, TextColor3 = self.Theme.Muted,
            })
            tween(TweenService, stroke, 0.18, { Transparency = 0.72 })
        end
    end))
    return button
end

function Window:_Track(connection)
    table.insert(self.Connections, connection)
    return connection
end

function Window:_BindWindowControls()
    self:_Track(self.CloseButton.Activated:Connect(function() self:Destroy() end))
    self:_Track(self.MinimizeButton.Activated:Connect(function() self:SetMinimized(not self.Minimized) end))
    self:_Track(self.MaximizeButton.Activated:Connect(function() self:SetMaximized(not self.Maximized) end))
end

function Window:_BindDragging()
    local dragging, dragStart, startPosition, activeInput = false, nil, nil, nil
    self:_Track(self.Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPosition, activeInput = true, input.Position, self.Root.Position, input
        end
    end))
    self:_Track(self.Topbar.InputEnded:Connect(function(input)
        if input == activeInput then dragging, activeInput = false, nil end
    end))
    self:_Track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = input.Position - dragStart
        self.Root.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
        self.Shadow.Position = self.Root.Position
    end))
end

function Window:CreateTab(name, icon)
    assert(not self.Destroyed, "Cannot add a tab to a destroyed window")
    local tab = Tab.new(self, name, icon)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then self:SelectTab(tab) end
    self:_UpdateTabCanvas()
    return tab
end

function Window:_UpdateTabCanvas()
    task.defer(function()
        if self.TabList and self.TabList.Parent then
            self.TabList.CanvasSize = UDim2.fromOffset(0, self.TabLayout.AbsoluteContentSize.Y + 12)
        end
    end)
end

function Window:SelectTab(target)
    for _, tab in ipairs(self.Tabs) do tab:SetActive(tab == target) end
    self.ActiveTab = target
    self.Changed:Fire("ActiveTab", target)
end

function Window:SetTitle(value) self.Title.Text = tostring(value) end
function Window:SetSubtitle(value) self.Subtitle.Text = tostring(value) end
function Window:SetProfile(name, subtitle)
    self.ProfileName.Text = tostring(name or "")
    self.ProfileSubtitle.Text = tostring(subtitle or "")
end

function Window:SetVisible(visible)
    visible = visible == true
    if visible == self.Gui.Enabled then return end
    if visible then
        self.Gui.Enabled = true
        self.Root.Size = UDim2.fromOffset(850, 550)
        tween(TweenService, self.Root, 0.28, { Size = self.Maximized and UDim2.new(1, -32, 1, -32) or (self.Options.Size or UDim2.fromOffset(940, 620)) }, Enum.EasingStyle.Back)
    else
        local closeTween = tween(TweenService, self.Root, 0.18, { Size = UDim2.fromOffset(850, 550), BackgroundTransparency = 1 })
        closeTween.Completed:Once(function()
            if self.Gui and self.Gui.Parent then self.Gui.Enabled = false end
            if self.Root and self.Root.Parent then self.Root.BackgroundTransparency = 0 end
        end)
    end
end

function Window:Toggle() self:SetVisible(not self.Gui.Enabled) end

function Window:SetMinimized(minimized)
    self.Minimized = minimized == true
    self.Sidebar.Visible = not self.Minimized
    self.Content.Visible = not self.Minimized
    local target = self.Minimized and UDim2.new(self.Root.Size.X.Scale, self.Root.Size.X.Offset, 0, 76)
        or (self.Maximized and UDim2.new(1, -32, 1, -32) or (self.Options.Size or UDim2.fromOffset(940, 620)))
    tween(TweenService, self.Root, 0.28, { Size = target }, Enum.EasingStyle.Quint)
    self.Shadow.Size = target
    self.MinimizeButton.Text = self.Minimized and "+" or "−"
end

function Window:SetMaximized(maximized)
    self.Maximized = maximized == true
    if self.Maximized then
        self._restoreSize, self._restorePosition = self.Root.Size, self.Root.Position
        self.Root.Position = UDim2.fromScale(0.5, 0.5)
        self.Shadow.Position = self.Root.Position
        local target = UDim2.new(1, -32, 1, -32)
        tween(TweenService, self.Root, 0.3, { Size = target })
        tween(TweenService, self.Shadow, 0.3, { Size = target })
    else
        local size = self._restoreSize or (self.Options.Size or UDim2.fromOffset(940, 620))
        local position = self._restorePosition or UDim2.fromScale(0.5, 0.5)
        tween(TweenService, self.Root, 0.3, { Size = size, Position = position })
        tween(TweenService, self.Shadow, 0.3, { Size = size, Position = position })
    end
end

function Window:ApplyTheme(theme)
    if self.Destroyed then return end
    self.Theme = theme
    self.Root.BackgroundColor3 = theme.Background
    self.Outline.Color = theme.Stroke
    self.Sidebar.BackgroundColor3 = theme.Sidebar
    self.Profile.BackgroundColor3 = theme.Surface
    self.TabList.ScrollBarImageColor3 = theme.Accent
    self.RootGradient.Color = ColorSequence.new(theme.SurfaceAlt, theme.Background)
    self.Logo.BackgroundColor3 = theme.AccentDark
    for _, tab in ipairs(self.Tabs) do tab:ApplyTheme(theme) end
end

function Window:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    for _, tab in ipairs(self.Tabs) do tab:Destroy() end
    Util.DisconnectAll(self.Connections)
    self.Changed:Destroy()
    local gui = self.Gui
    if gui then
        tween(TweenService, self.Root, 0.2, {
            Size = UDim2.fromOffset(820, 530), BackgroundTransparency = 1,
        }).Completed:Once(function()
            if gui and gui.Parent then gui:Destroy() end
        end)
    end
end

return Window
