local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Util)
local Section = require(script.Parent.Section)

local Tab = {}
Tab.__index = Tab

local function makeText(parent, value, size, color, bold)
    return Util.Make("TextLabel", {
        BackgroundTransparency = 1, Text = tostring(value or ""), TextColor3 = color,
        Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = size or 11, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1),
    }, parent)
end

function Tab.new(window, name, icon)
    local self = setmetatable({}, Tab)
    self.Window, self.Name, self.Icon = window, tostring(name), icon or "◈"
    self.Sections, self.Connections, self.Destroyed = {}, {}, false
    local theme = window.Theme

    self.Button = Util.Make("TextButton", {
        Name = "Tab_" .. self.Name, AutoButtonColor = false, Text = "",
        BackgroundColor3 = theme.Sidebar, BackgroundTransparency = 0.08,
        BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 42), ClipsDescendants = true,
    }, window.TabList)
    Util.Corner(self.Button, 10)
    self.ActiveBar = Util.Make("Frame", {
        BackgroundColor3 = theme.Accent, BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 9), Size = UDim2.fromOffset(3, 24),
        BackgroundTransparency = 1,
    }, self.Button)
    Util.Corner(self.ActiveBar, 3)

    self.IconLabel = makeText(self.Button, self.Icon, 14, theme.Muted, true)
    self.IconLabel.Position = UDim2.fromOffset(9, 0)
    self.IconLabel.Size = UDim2.fromOffset(27, 42)
    self.IconLabel.TextXAlignment = Enum.TextXAlignment.Center
    self.TitleLabel = makeText(self.Button, self.Name, 11, theme.Muted, true)
    self.TitleLabel.Position = UDim2.fromOffset(45, 0)
    self.TitleLabel.Size = UDim2.new(1, -53, 1, 0)

    self.Page = Util.Make("ScrollingFrame", {
        Name = "Page_" .. self.Name, BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
        ScrollBarThickness = 3, ScrollBarImageColor3 = theme.Accent, Visible = false,
    }, window.PageHost)
    self.Layout = Util.List(self.Page, Enum.FillDirection.Vertical, 14)

    table.insert(self.Connections, self.Button.Activated:Connect(function()
        window:SelectTab(self)
    end))
    table.insert(self.Connections, self.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self:UpdateCanvas()
    end))
    table.insert(self.Connections, self.Button.MouseEnter:Connect(function()
        if window.ActiveTab ~= self then
            Util.Tween(TweenService, self.Button, 0.16, { BackgroundColor3 = theme.Hover, BackgroundTransparency = 0 })
        end
    end))
    table.insert(self.Connections, self.Button.MouseLeave:Connect(function()
        if window.ActiveTab ~= self then
            Util.Tween(TweenService, self.Button, 0.18, { BackgroundColor3 = theme.Sidebar, BackgroundTransparency = 0.08 })
        end
    end))
    return self
end

function Tab:CreateSection(name, options)
    assert(not self.Destroyed, "Cannot add a section to a destroyed tab")
    local section = Section.new(self, name, options or {})
    table.insert(self.Sections, section)
    self:UpdateCanvas()
    return section
end

function Tab:SetActive(active)
    local theme = self.Window.Theme
    if active then
        self.Page.Visible = true
        self.Page.Position = UDim2.fromOffset(10, 0)
        self.Page.ScrollBarImageTransparency = 1
        Util.Tween(TweenService, self.Page, 0.24, { Position = UDim2.fromOffset(0, 0), ScrollBarImageTransparency = 0 }, Enum.EasingStyle.Quint)
    else
        self.Page.Visible = false
    end
    Util.Tween(TweenService, self.Button, 0.2, {
        BackgroundColor3 = active and theme.Hover or theme.Sidebar,
        BackgroundTransparency = active and 0 or 0.08,
    })
    Util.Tween(TweenService, self.ActiveBar, 0.2, {
        BackgroundTransparency = active and 0 or 1,
        Size = active and UDim2.fromOffset(3, 24) or UDim2.fromOffset(3, 10),
    })
    self.IconLabel.TextColor3 = active and theme.Accent or theme.Muted
    self.TitleLabel.TextColor3 = active and theme.Text or theme.Muted
end

function Tab:ApplyTheme(theme)
    self.Button.BackgroundColor3 = self.Window.ActiveTab == self and theme.Hover or theme.Sidebar
    self.ActiveBar.BackgroundColor3 = theme.Accent
    self.Page.ScrollBarImageColor3 = theme.Accent
    self.IconLabel.TextColor3 = self.Window.ActiveTab == self and theme.Accent or theme.Muted
    self.TitleLabel.TextColor3 = self.Window.ActiveTab == self and theme.Text or theme.Muted
    for _, section in ipairs(self.Sections) do
        if section.ApplyTheme then section:ApplyTheme(theme) end
    end
end

function Tab:UpdateCanvas()
    task.defer(function()
        if self.Page and self.Page.Parent then
            self.Page.CanvasSize = UDim2.fromOffset(0, self.Layout.AbsoluteContentSize.Y + 18)
        end
    end)
end

function Tab:SetName(name)
    self.Name = tostring(name)
    self.TitleLabel.Text = self.Name
end

function Tab:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    for _, section in ipairs(self.Sections) do section:Destroy() end
    Util.DisconnectAll(self.Connections)
    if self.Button then self.Button:Destroy() end
    if self.Page then self.Page:Destroy() end
end

return Tab
