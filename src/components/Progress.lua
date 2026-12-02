local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)

local Progress = {}
Progress.__index = Progress

function Progress.new(section, options)
    options = options or {}
    local self = setmetatable({}, Progress)
    self.Section = section
    self.Theme = section.Window.Theme
    self.Minimum = tonumber(options.Min) or 0
    self.Maximum = tonumber(options.Max) or 100
    self.Value = Util.Clamp(tonumber(options.Default) or 0, self.Minimum, self.Maximum)
    self.Row = Util.Make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 38),
    }, section.Body)
    self.Title = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Progress"),
        TextColor3 = self.Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -60, 0, 16),
    }, self.Row)
    self.ValueLabel = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        TextColor3 = self.Theme.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Right,
        Position = UDim2.new(1, -60, 0, 0),
        Size = UDim2.fromOffset(60, 16),
    }, self.Row)
    self.Track = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 23),
        Size = UDim2.new(1, 0, 0, 7),
    }, self.Row)
    Util.Corner(self.Track, 6)
    self.Fill = Util.Make("Frame", {
        BackgroundColor3 = options.Color or self.Theme.Accent,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 0, 1, 0),
    }, self.Track)
    Util.Corner(self.Fill, 6)
    self:Set(self.Value)
    return self
end

function Progress:Set(value)
    self.Value = Util.Clamp(tonumber(value) or self.Minimum, self.Minimum, self.Maximum)
    local alpha = (self.Value - self.Minimum) / (self.Maximum - self.Minimum)
    self.ValueLabel.Text = tostring(math.floor(alpha * 100 + 0.5)) .. "%"
    Util.Tween(TweenService, self.Fill, 0.15, { Size = UDim2.new(alpha, 0, 1, 0) })
end

function Progress:Get()
    return self.Value
end

function Progress:Destroy()
    self.Row:Destroy()
end

return Progress
