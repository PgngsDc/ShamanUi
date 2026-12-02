local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Dropdown = {}
Dropdown.__index = Dropdown
setmetatable(Dropdown, { __index = Base })

function Dropdown.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 48 or 38), Dropdown)
    self.OptionsList = options.Options or {}
    self.Value = options.Default
    if self.Value == nil then self.Value = self.OptionsList[1] end
    self.Open = false

    self.Selector = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -145, 0.5, -14),
        Size = UDim2.fromOffset(145, 28),
    }, self.Row)
    Util.Corner(self.Selector, 8)

    self.SelectedLabel = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(self.Value or "Select option"),
        TextColor3 = self.Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = UDim2.fromOffset(9, 0),
        Size = UDim2.new(1, -28, 1, 0),
    }, self.Selector)

    self.Arrow = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = "⌄",
        TextColor3 = self.Theme.Muted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 14,
        Position = UDim2.new(1, -23, 0, 0),
        Size = UDim2.fromOffset(20, 28),
    }, self.Selector)

    self.Popup = Util.Make("Frame", {
        Visible = false,
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Position = UDim2.new(0, 0, 1, 5),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 30,
    }, self.Selector)
    Util.Corner(self.Popup, 8)
    Util.Stroke(self.Popup, self.Theme.Stroke, 0, 1)

    self.List = Util.Make("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        ScrollBarThickness = 2,
        ZIndex = 31,
    }, self.Popup)
    Util.Padding(self.List, 5, 5, 5, 5)
    self.ListLayout = Util.List(self.List, Enum.FillDirection.Vertical, 3)

    self:_BuildOptions()
    self:Track(self.Selector.Activated:Connect(function()
        self:SetOpen(not self.Open)
    end))
    return self
end

function Dropdown:_BuildOptions()
    Util.DestroyChildren(self.List)
    self.ListLayout = Util.List(self.List, Enum.FillDirection.Vertical, 3)
    for _, option in ipairs(self.OptionsList) do
        local item = Util.Make("TextButton", {
            AutoButtonColor = false,
            Text = tostring(option),
            TextColor3 = self.Theme.Text,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundColor3 = self.Theme.SurfaceAlt,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 27),
            ZIndex = 32,
        }, self.List)
        Util.Padding(item, 8, 6, 0, 0)
        item.MouseEnter:Connect(function()
            item.BackgroundColor3 = self.Theme.Hover
        end)
        item.MouseLeave:Connect(function()
            item.BackgroundColor3 = self.Theme.SurfaceAlt
        end)
        item.Activated:Connect(function()
            self:Set(option)
            self:SetOpen(false)
        end)
    end
    task.defer(function()
        if self.List and self.List.Parent then
            self.List.CanvasSize = UDim2.fromOffset(0, self.ListLayout.AbsoluteContentSize.Y + 10)
        end
    end)
end

function Dropdown:SetOpen(open)
    self.Open = open == true
    self.Popup.Visible = true
    local height = self.Open and math.min(#self.OptionsList * 30 + 10, self.Options.MaxHeight or 160) or 0
    Util.Tween(TweenService, self.Popup, 0.14, { Size = UDim2.new(1, 0, 0, height) })
    if not self.Open then
        task.delay(0.15, function()
            if self.Popup and self.Popup.Parent and not self.Open then
                self.Popup.Visible = false
            end
        end)
    end
end

function Dropdown:Set(value, silent)
    local found = false
    for _, option in ipairs(self.OptionsList) do
        if option == value then found = true break end
    end
    if not found and not self.Options.AllowCustom then return end
    self.Value = value
    self.SelectedLabel.Text = tostring(value)
    self:Fire(value, silent)
end

function Dropdown:GetOptions()
    return table.clone(self.OptionsList)
end

function Dropdown:SetOptions(options)
    self.OptionsList = options or {}
    if not table.find(self.OptionsList, self.Value) then
        self.Value = self.OptionsList[1]
    end
    self.SelectedLabel.Text = tostring(self.Value or "Select option")
    self:_BuildOptions()
end

return Dropdown
