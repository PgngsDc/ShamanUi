local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Slider = {}
Slider.__index = Slider
setmetatable(Slider, { __index = Base })

function Slider.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 61 or 50), Slider)
    self.Minimum = tonumber(options.Min) or 0
    self.Maximum = tonumber(options.Max) or 100
    self.Step = tonumber(options.Step) or 1
    assert(self.Maximum > self.Minimum, "Slider Max must be greater than Min")
    assert(self.Step > 0, "Slider Step must be positive")
    self.Value = Util.Clamp(tonumber(options.Default) or self.Minimum, self.Minimum, self.Maximum)

    self.ValueLabel = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(self.Value),
        TextColor3 = self.Theme.Muted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.new(1, -65, 0, 0),
        Size = UDim2.fromOffset(65, 18),
    }, self.Row)

    self.Track = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, -13),
        Size = UDim2.new(1, 0, 0, 5),
    }, self.Row)
    Util.Corner(self.Track, 10)

    self.Fill = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
    }, self.Track)
    Util.Corner(self.Fill, 10)

    self.Knob = Util.Make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = self.Theme.White,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 0.5, 0),
        Size = UDim2.fromOffset(13, 13),
    }, self.Track)
    Util.Corner(self.Knob, 20)

    self:_Render()
    local dragging = false

    local function update(input)
        if self.Track.AbsoluteSize.X <= 0 then return end
        local alpha = Util.Clamp(
            (input.Position.X - self.Track.AbsolutePosition.X) / self.Track.AbsoluteSize.X,
            0,
            1
        )
        self:Set(self.Minimum + (self.Maximum - self.Minimum) * alpha)
    end

    self:Track(self.Track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input)
        end
    end))

    self:Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end))

    self:Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    return self
end

function Slider:_Render()
    local alpha = (self.Value - self.Minimum) / (self.Maximum - self.Minimum)
    self.ValueLabel.Text = Util.FormatNumber(self.Value, self.Options.Decimals or 0)
    Util.Tween(TweenService, self.Fill, 0.08, { Size = UDim2.new(alpha, 0, 1, 0) })
    Util.Tween(TweenService, self.Knob, 0.08, { Position = UDim2.new(alpha, 0, 0.5, 0) })
end

function Slider:Set(value, silent)
    local number = tonumber(value)
    if not number then return end
    number = Util.Clamp(number, self.Minimum, self.Maximum)
    number = Util.RoundToStep(number, self.Step)
    self.Value = Util.Clamp(number, self.Minimum, self.Maximum)
    self:_Render()
    self:Fire(self.Value, silent)
end

function Slider:SetRange(minimum, maximum)
    assert(maximum > minimum, "Maximum must be greater than minimum")
    self.Minimum = minimum
    self.Maximum = maximum
    self:Set(self.Value, true)
end

return Slider
