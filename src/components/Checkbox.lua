local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Checkbox = {}
Checkbox.__index = Checkbox
setmetatable(Checkbox, { __index = Base })

function Checkbox.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 45 or 34), Checkbox)
    self.Value = options.Default == true
    self.Box = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = self.Value and "✓" or "",
        TextColor3 = self.Theme.White,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        BackgroundColor3 = self.Value and self.Theme.Accent or self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -23, 0.5, -11),
        Size = UDim2.fromOffset(22, 22),
    }, self.Row)
    Util.Corner(self.Box, 6)
    self:Track(self.Box.Activated:Connect(function()
        self:Set(not self.Value)
    end))
    return self
end

function Checkbox:Set(value, silent)
    self.Value = value == true
    self.Box.Text = self.Value and "✓" or ""
    Util.Tween(TweenService, self.Box, 0.12, {
        BackgroundColor3 = self.Value and self.Theme.Accent or self.Theme.SurfaceAlt,
    })
    self:Fire(self.Value, silent)
end

return Checkbox
