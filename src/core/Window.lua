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
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color,
        Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = size or 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1),
    }, parent)
end

function Window.new(library, options)
    local self = setmetatable({}, Window)
    self.Library = library
    self.Options = options
    self.Theme = library.Theme
    self.Tabs = {}
    self.Sections = {}
    self.Connections = {}
    self.Destroyed = false
    self.Minimized = false
    self.ActiveTab = nil
    self.Changed = Signal.new()
    self.Id = HttpService:GenerateGUID(false)

    local player = Players.LocalPlayer
    assert(player, "NocturneUI windows must be created from a LocalScript")
    local parent = options.Parent
    if not parent then
        -- Prefer executor-provided hidden UI containers when available.
        -- These are optional; the library remains usable in ordinary clients.
        local gethuiFunction = gethui
        if type(gethuiFunction) == "function" then
            local ok, hiddenGui = pcall(gethuiFunction)
            if ok and hiddenGui then
                parent = hiddenGui
            end
        end
        if not parent then
            local ok, coreGui = pcall(function()
                return game:GetService("CoreGui")
            end)
            if ok and coreGui then
                parent = coreGui
            else
                parent = player:WaitForChild("PlayerGui")
            end
        end
    end

    self.Gui = Util.Make("ScreenGui", {
        Name = "NocturneUI_" .. self.Id,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false,
        DisplayOrder = options.DisplayOrder or 20,
    }, parent)

    self.Root = Util.Make("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = options.Position or UDim2.fromScale(0.5, 0.5),
        Size = options.Size or UDim2.fromOffset(900, 590),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.Gui)
    Util.Corner(self.Root, options.CornerRadius or 16)
    self.Outline = Util.Stroke(self.Root, self.Theme.Stroke, 0.1, 1)

    self.Topbar = Util.Make("Frame", {
        Name = "Topbar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 68),
    }, self.Root)
    Util.Padding(self.Topbar, 18, 18, 0, 0)

    self.Logo = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.AccentDark,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 17),
        Size = UDim2.fromOffset(34, 34),
    }, self.Topbar)
    Util.Corner(self.Logo, 10)
    local logoText = text(self.Logo, options.LogoText or "N", 16, self.Theme.Text, true)
    logoText.TextXAlignment = Enum.TextXAlignment.Center

    self.Title = text(self.Topbar, options.Title or "NocturneUI", 15, self.Theme.Text, true)
    self.Title.Position = UDim2.fromOffset(45, 11)
    self.Title.Size = UDim2.new(0.55, -45, 0, 22)

    self.Subtitle = text(self.Topbar, options.Subtitle or "Interface framework", 10, self.Theme.Muted, false)
    self.Subtitle.Position = UDim2.fromOffset(45, 34)
    self.Subtitle.Size = UDim2.new(0.55, -45, 0, 16)

    self.TopActions = Util.Make("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(112, 32),
    }, self.Topbar)
    Util.List(self.TopActions, Enum.FillDirection.Horizontal, 7)

    self.MinimizeButton = self:_Action(self.TopActions, "−", 32)
    self.MaximizeButton = self:_Action(self.TopActions, "□", 32)
    self.CloseButton = self:_Action(self.TopActions, "×", 32)

    self.Sidebar = Util.Make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 74),
        Size = UDim2.new(0, options.SidebarWidth or 190, 1, -86),
        BackgroundColor3 = self.Theme.Sidebar,
        BorderSizePixel = 0,
    }, self.Root)
    Util.Corner(self.Sidebar, 13)

    self.TabList = Util.Make("ScrollingFrame", {
        Name = "TabList",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 9),
        Size = UDim2.new(1, -16, 1, -79),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = self.Theme.Accent,
        CanvasSize = UDim2.new(),
    }, self.Sidebar)
    self.TabLayout = Util.List(self.TabList, Enum.FillDirection.Vertical, 5)

    self.Profile = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 8, 1, -8),
        Size = UDim2.new(1, -16, 0, 58),
    }, self.Sidebar)
    Util.Corner(self.Profile, 10)

    self.ProfileName = text(self.Profile, options.ProfileName or player.DisplayName, 11, self.Theme.Text, true)
    self.ProfileName.Position = UDim2.fromOffset(12, 9)
    self.ProfileName.Size = UDim2.new(1, -24, 0, 18)

    self.ProfileSubtitle = text(self.Profile, options.ProfileSubtitle or "Workspace", 9, self.Theme.Muted, false)
    self.ProfileSubtitle.Position = UDim2.fromOffset(12, 29)
    self.ProfileSubtitle.Size = UDim2.new(1, -24, 0, 15)

    self.Content = Util.Make("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset((options.SidebarWidth or 190) + 24, 74),
        Size = UDim2.new(1, -(options.SidebarWidth or 190) - 36, 1, -86),
    }, self.Root)

    self.PageHost = Util.Make("Frame", {
        Name = "PageHost",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
    }, self.Content)

    self:_BindWindowControls()
    self:_BindDragging()
    return self
end

function Window:_Action(parent, glyph, width)
    local button = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = glyph,
        TextColor3 = self.Theme.Muted,
        TextSize = 17,
        Font = Enum.Font.GothamSemibold,
        BackgroundColor3 = self.Theme.Surface,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(width or 32, 30),
    }, parent)
    Util.Corner(button, 9)
    button.MouseEnter:Connect(function()
        Util.Tween(TweenService, button, 0.12, {
            BackgroundColor3 = self.Theme.Hover,
            TextColor3 = self.Theme.Text,
        })
    end)
    button.MouseLeave:Connect(function()
        if button.Parent then
            Util.Tween(TweenService, button, 0.12, {
                BackgroundColor3 = self.Theme.Surface,
                TextColor3 = self.Theme.Muted,
            })
        end
    end)
    return button
end

function Window:_Track(connection)
    table.insert(self.Connections, connection)
    return connection
end

function Window:_BindWindowControls()
    self:_Track(self.CloseButton.Activated:Connect(function()
        self:Destroy()
    end))

    self:_Track(self.MinimizeButton.Activated:Connect(function()
        self:SetMinimized(not self.Minimized)
    end))

    self:_Track(self.MaximizeButton.Activated:Connect(function()
        self:SetMaximized(not self.Maximized)
    end))
end

function Window:_BindDragging()
    local dragging = false
    local dragStart
    local startPosition
    local activeInput

    self:_Track(self.Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = self.Root.Position
            activeInput = input
        end
    end))

    self:_Track(self.Topbar.InputEnded:Connect(function(input)
        if input == activeInput then
            dragging = false
            activeInput = nil
        end
    end))

    self:_Track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        local delta = input.Position - dragStart
        self.Root.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end))
end

function Window:CreateTab(name, icon)
    assert(not self.Destroyed, "Cannot add a tab to a destroyed window")
    local tab = Tab.new(self, name, icon)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then
        self:SelectTab(tab)
    end
    self:_UpdateTabCanvas()
    return tab
end

function Window:_UpdateTabCanvas()
    task.defer(function()
        if self.TabList and self.TabList.Parent then
            self.TabList.CanvasSize = UDim2.fromOffset(0, self.TabLayout.AbsoluteContentSize.Y + 8)
        end
    end)
end

function Window:SelectTab(target)
    for _, tab in ipairs(self.Tabs) do
        local active = tab == target
        tab:SetActive(active)
    end
    self.ActiveTab = target
    self.Changed:Fire("ActiveTab", target)
end

function Window:SetTitle(value)
    self.Title.Text = tostring(value)
end

function Window:SetSubtitle(value)
    self.Subtitle.Text = tostring(value)
end

function Window:SetProfile(name, subtitle)
    self.ProfileName.Text = tostring(name or "")
    self.ProfileSubtitle.Text = tostring(subtitle or "")
end

function Window:SetVisible(visible)
    self.Gui.Enabled = visible == true
end

function Window:Toggle()
    self:SetVisible(not self.Gui.Enabled)
end

function Window:SetMinimized(minimized)
    self.Minimized = minimized == true
    self.Sidebar.Visible = not self.Minimized
    self.Content.Visible = not self.Minimized
    local targetSize = self.Minimized
        and UDim2.new(self.Root.Size.X.Scale, self.Root.Size.X.Offset, 0, 68)
        or (self.Options.Size or UDim2.fromOffset(900, 590))
    Util.Tween(TweenService, self.Root, 0.2, { Size = targetSize })
    self.MinimizeButton.Text = self.Minimized and "+" or "−"
end

function Window:SetMaximized(maximized)
    self.Maximized = maximized == true
    if self.Maximized then
        self._restoreSize = self.Root.Size
        self._restorePosition = self.Root.Position
        self.Root.Position = UDim2.fromScale(0.5, 0.5)
        Util.Tween(TweenService, self.Root, 0.2, {
            Size = UDim2.new(1, -32, 1, -32),
        })
    else
        Util.Tween(TweenService, self.Root, 0.2, {
            Size = self._restoreSize or (self.Options.Size or UDim2.fromOffset(900, 590)),
        })
        if self._restorePosition then
            self.Root.Position = self._restorePosition
        end
    end
end

function Window:ApplyTheme(theme)
    if self.Destroyed then
        return
    end
    self.Theme = theme
    self.Root.BackgroundColor3 = theme.Background
    self.Outline.Color = theme.Stroke
    self.Sidebar.BackgroundColor3 = theme.Sidebar
    self.Profile.BackgroundColor3 = theme.Surface
    self.TabList.ScrollBarImageColor3 = theme.Accent
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    for _, tab in ipairs(self.Tabs) do
        tab:Destroy()
    end
    Util.DisconnectAll(self.Connections)
    self.Changed:Destroy()
    if self.Gui then
        self.Gui:Destroy()
    end
end

return Window
