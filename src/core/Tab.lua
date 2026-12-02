local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Util)
local Section = require(script.Parent.Section)

local Tab = {}
Tab.__index = Tab

local function makeText(parent, value, size, color, bold)
    return Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color,
        Font = bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = size or 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1),
    }, parent)
end

function Tab.new(window, name, icon)
    local self = setmetatable({}, Tab)
    self.Window = window
    self.Name = tostring(name)
    self.Icon = icon or "◈"
    self.Sections = {}
    self.Connections = {}
    self.Destroyed = false
    local theme = window.Theme

    self.Button = Util.Make("TextButton", {
        Name = "Tab_" .. self.Name,
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = theme.Sidebar,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 39),
    }, window.TabList)
    Util.Corner(self.Button, 9)

    self.IconLabel = makeText(self.Button, self.Icon, 14, theme.Muted, true)
    self.IconLabel.Position = UDim2.fromOffset(9, 0)
    self.IconLabel.Size = UDim2.fromOffset(25, 39)
    self.IconLabel.TextXAlignment = Enum.TextXAlignment.Center

    self.TitleLabel = makeText(self.Button, self.Name, 11, theme.Muted, true)
    self.TitleLabel.Position = UDim2.fromOffset(43, 0)
    self.TitleLabel.Size = UDim2.new(1, -50, 1, 0)

    self.Page = Util.Make("ScrollingFrame", {
        Name = "Page_" .. self.Name,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = theme.Accent,
        Visible = false,
    }, window.PageHost)
    self.Layout = Util.List(self.Page, Enum.FillDirection.Vertical, 12)

    table.insert(self.Connections, self.Button.Activated:Connect(function()
        window:SelectTab(self)
    end))

    self.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        self:UpdateCanvas()
    end)

    self.Button.MouseEnter:Connect(function()
        if window.ActiveTab ~= self then
            Util.Tween(TweenService, self.Button, 0.12, { BackgroundColor3 = theme.Hover })
        end
    end)

    self.Button.MouseLeave:Connect(function()
        if window.ActiveTab ~= self then
            Util.Tween(TweenService, self.Button, 0.12, { BackgroundColor3 = theme.Sidebar })
        end
    end)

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
    self.Page.Visible = active
    Util.Tween(TweenService, self.Button, 0.14, {
        BackgroundColor3 = active and theme.Hover or theme.Sidebar,
    })
    self.IconLabel.TextColor3 = active and theme.Accent or theme.Muted
    self.TitleLabel.TextColor3 = active and theme.Text or theme.Muted
end

function Tab:UpdateCanvas()
    task.defer(function()
        if self.Page and self.Page.Parent then
            self.Page.CanvasSize = UDim2.fromOffset(0, self.Layout.AbsoluteContentSize.Y + 16)
        end
    end)
end

function Tab:SetName(name)
    self.Name = tostring(name)
    self.TitleLabel.Text = self.Name
end

function Tab:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    for _, section in ipairs(self.Sections) do
        section:Destroy()
    end
    Util.DisconnectAll(self.Connections)
    if self.Button then self.Button:Destroy() end
    if self.Page then self.Page:Destroy() end
end

return Tab
