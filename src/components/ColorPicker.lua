local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local ColorPicker = {}
ColorPicker.__index = ColorPicker
setmetatable(ColorPicker, { __index = Base })

function ColorPicker.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 48 or 38), ColorPicker)
    self.Value = typeof(options.Default) == "Color3" and options.Default or Color3.fromRGB(151, 123, 255)
    self.Open = false

    self.Swatch = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = self.Value,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -48, 0.5, -13),
        Size = UDim2.fromOffset(48, 26),
    }, self.Row)
    Util.Corner(self.Swatch, 7)
    Util.Stroke(self.Swatch, self.Theme.Stroke, 0, 1)

    self.Panel = Util.Make("Frame", {
        Visible = false,
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -205, 1, 4),
        Size = UDim2.fromOffset(205, 0),
        ClipsDescendants = true,
        ZIndex = 50,
    }, self.Row)
    Util.Corner(self.Panel, 9)
    Util.Stroke(self.Panel, self.Theme.Stroke, 0, 1)
    Util.Padding(self.Panel, 9, 9, 9, 9)

    self.Preview = Util.Make("Frame", {
        BackgroundColor3 = self.Value,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 23),
        ZIndex = 51,
    }, self.Panel)
    Util.Corner(self.Preview, 6)

    local function makeSlider(y, title, default, callback)
        local titleLabel = Util.Make("TextLabel", {
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = self.Theme.Muted,
            TextSize = 9,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(0, y),
            Size = UDim2.new(1, 0, 0, 13),
            ZIndex = 51,
        }, self.Panel)
        local track = Util.Make("TextButton", {
            AutoButtonColor = false,
            Text = "",
            BackgroundColor3 = self.Theme.Hover,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, y + 17),
            Size = UDim2.new(1, 0, 0, 6),
            ZIndex = 51,
        }, self.Panel)
        Util.Corner(track, 5)
        local fill = Util.Make("Frame", {
            BackgroundColor3 = self.Theme.Accent,
            BorderSizePixel = 0,
            Size = UDim2.new(default, 0, 1, 0),
            ZIndex = 52,
        }, track)
        Util.Corner(fill, 5)
        local value = default
        local dragging = false
        local function setValue(nextValue)
            value = Util.Clamp(nextValue, 0, 1)
            fill.Size = UDim2.new(value, 0, 1, 0)
            callback(value)
        end
        track.Activated:Connect(function() end)
        track.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                setValue((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                setValue((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
        return titleLabel
    end

    local hue, saturation, brightness = self.Value:ToHSV()
    makeSlider(32, "Hue", hue, function(v)
        hue = v
        self:Set(Color3.fromHSV(hue, saturation, brightness))
    end)
    makeSlider(69, "Saturation", saturation, function(v)
        saturation = v
        self:Set(Color3.fromHSV(hue, saturation, brightness))
    end)
    makeSlider(106, "Brightness", brightness, function(v)
        brightness = v
        self:Set(Color3.fromHSV(hue, saturation, brightness))
    end)

    self:Track(self.Swatch.Activated:Connect(function()
        self:SetOpen(not self.Open)
    end))
    return self
end

function ColorPicker:SetOpen(open)
    self.Open = open == true
    self.Panel.Visible = true
    Util.Tween(TweenService, self.Panel, 0.16, {
        Size = UDim2.fromOffset(205, self.Open and 150 or 0),
    })
    if not self.Open then
        task.delay(0.17, function()
            if self.Panel and self.Panel.Parent and not self.Open then
                self.Panel.Visible = false
            end
        end)
    end
end

function ColorPicker:Set(color, silent)
    if typeof(color) ~= "Color3" then return end
    self.Value = color
    self.Swatch.BackgroundColor3 = color
    self.Preview.BackgroundColor3 = color
    self:Fire(color, silent)
end

return ColorPicker
