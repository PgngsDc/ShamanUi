local Util = require(script.Parent.Util)
local TweenService = game:GetService("TweenService")
local Section = {}
Section.__index = Section

local ComponentNames = {
    Button = "Button",
    Toggle = "Toggle",
    Slider = "Slider",
    Dropdown = "Dropdown",
    MultiDropdown = "MultiDropdown",
    SearchDropdown = "SearchDropdown",
    Textbox = "Textbox",
    Keybind = "Keybind",
    Label = "Label",
    Paragraph = "Paragraph",
    Divider = "Divider",
    ColorPicker = "ColorPicker",
    Input = "Input",
    Progress = "Progress",
    Image = "Image",
    Checkbox = "Checkbox",
    RadioGroup = "RadioGroup",
    Spacer = "Spacer",
    Hotkey = "Hotkey",
}

function Section.new(tab, name, options)
    local self = setmetatable({}, Section)
    self.Tab = tab
    self.Window = tab.Window
    self.Name = tostring(name or "Section")
    self.Options = options
    self.Controls = {}
    self.Connections = {}
    self.Destroyed = false
    local theme = self.Window.Theme

    self.Frame = Util.Make("Frame", {
        Name = "Section_" .. self.Name,
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Size = UDim2.new(options.Width or 1, options.WidthOffset or 0, 0, 50),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, tab.Page)
    Util.Corner(self.Frame, options.CornerRadius or 12)
    self.Stroke = Util.Stroke(self.Frame, theme.Stroke, 0.48, 1)
    self.Gradient = Util.Make("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(theme.SurfaceAlt, theme.Surface),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12),
            NumberSequenceKeypoint.new(1, 0.48),
        }),
    }, self.Frame)
    self.Frame.BackgroundTransparency = 0.3
    Util.Tween(TweenService, self.Frame, 0.28, { BackgroundTransparency = 0.04 }, Enum.EasingStyle.Quint)
    table.insert(self.Connections, self.Frame.MouseEnter:Connect(function()
        Util.Tween(TweenService, self.Stroke, 0.16, { Transparency = 0.2 })
        Util.Tween(TweenService, self.Frame, 0.16, { BackgroundTransparency = 0 })
    end))
    table.insert(self.Connections, self.Frame.MouseLeave:Connect(function()
        Util.Tween(TweenService, self.Stroke, 0.2, { Transparency = 0.48 })
        Util.Tween(TweenService, self.Frame, 0.2, { BackgroundTransparency = 0.04 })
    end))
    Util.Padding(self.Frame, 15, 15, 12, 13)

    self.Header = Util.Make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, options.Description and 42 or 25),
    }, self.Frame)

    self.Title = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = self.Name,
        TextColor3 = theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 22),
    }, self.Header)

    if options.Description then
        self.Description = Util.Make("TextLabel", {
            BackgroundTransparency = 1,
            Text = tostring(options.Description),
            TextColor3 = theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(0, 22),
            Size = UDim2.new(1, 0, 0, 17),
        }, self.Header)
    end

    self.Body = Util.Make("Frame", {
        Name = "Controls",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, options.Description and 47 or 30),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
    }, self.Frame)
    self.Layout = Util.List(self.Body, Enum.FillDirection.Vertical, options.ControlGap or 7)

    self.Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        tab:UpdateCanvas()
    end)

    return self
end

function Section:_Create(name, options)
    assert(not self.Destroyed, "Cannot add controls to a destroyed section")
    local moduleName = ComponentNames[name]
    assert(moduleName, "Unknown component: " .. tostring(name))
    local module = self.Window.Library.Components[moduleName]
    local control = module.new(self, options or {})
    table.insert(self.Controls, control)
    self.Tab:UpdateCanvas()
    return control
end

for methodName in pairs(ComponentNames) do
    Section["Create" .. methodName] = function(self, options)
        return self:_Create(methodName, options)
    end
end

function Section:SetTitle(value)
    self.Name = tostring(value)
    self.Title.Text = self.Name
end

function Section:SetDescription(value)
    if not self.Description then
        self.Description = Util.Make("TextLabel", {
            BackgroundTransparency = 1,
            TextColor3 = self.Window.Theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(0, 22),
            Size = UDim2.new(1, 0, 0, 17),
        }, self.Header)
        self.Header.Size = UDim2.new(1, 0, 0, 42)
        self.Body.Position = UDim2.fromOffset(0, 47)
    end
    self.Description.Text = tostring(value or "")
end

function Section:ApplyTheme(theme)
    if self.Destroyed then return end
    self.Frame.BackgroundColor3 = theme.Surface
    self.Stroke.Color = theme.Stroke
    self.Gradient.Color = ColorSequence.new(theme.SurfaceAlt, theme.Surface)
    self.Title.TextColor3 = theme.Text
    if self.Description then self.Description.TextColor3 = theme.Muted end
end

function Section:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    for _, control in ipairs(self.Controls) do
        if control.Destroy then
            pcall(function() control:Destroy() end)
        end
    end
    Util.DisconnectAll(self.Connections)
    if self.Frame then self.Frame:Destroy() end
end

return Section
