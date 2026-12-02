local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Toggle = {}
Toggle.__index = Toggle
setmetatable(Toggle, { __index = Base })

function Toggle.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 45 or 34), Toggle)
    self.Value = options.Default == true
    self.Switch = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = self.Value and self.Theme.Accent or self.Theme.SurfaceRaised,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -43, 0.5, -11),
        Size = UDim2.fromOffset(43, 22),
    }, self.Row)
    Util.Corner(self.Switch, 20)
    self.Knob = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.White,
        BorderSizePixel = 0,
        Position = self.Value and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3),
        Size = UDim2.fromOffset(16, 16),
    }, self.Switch)
    Util.Corner(self.Knob, 20)
    self:Track(self.Switch.Activated:Connect(function()
        self:Set(not self.Value)
    end))
    return self
end

function Toggle:Set(value, silent)
    self.Value = value == true
    Util.Tween(TweenService, self.Switch, 0.14, {
        BackgroundColor3 = self.Value and self.Theme.Accent or self.Theme.SurfaceRaised,
    })
    Util.Tween(TweenService, self.Knob, 0.14, {
        Position = self.Value and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3),
    })
    self:Fire(self.Value, silent)
end

function Toggle:Toggle()
    self:Set(not self.Value)
end

return Toggle
