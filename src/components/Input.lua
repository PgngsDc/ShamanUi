local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Input = {}
Input.__index = Input
setmetatable(Input, { __index = Base })

function Input.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 48 or 38), Input)
    self.Value = tonumber(options.Default) or 0
    self.Field = Util.Make("TextBox", {
        ClearTextOnFocus = false,
        Text = tostring(self.Value),
        PlaceholderText = options.Placeholder or "0",
        TextColor3 = self.Theme.Text,
        PlaceholderColor3 = self.Theme.Muted,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(options.Width or 110, 27),
        Position = UDim2.new(1, -(options.Width or 110), 0.5, -13),
    }, self.Row)
    Util.Corner(self.Field, 7)
    Util.Padding(self.Field, 8, 8, 0, 0)
    self:Track(self.Field.FocusLost:Connect(function()
        local value = tonumber(self.Field.Text)
        if not value then
            self.Field.Text = tostring(self.Value)
            return
        end
        self:Set(value)
    end))
    return self
end

function Input:Set(value, silent)
    value = tonumber(value)
    if not value then return end
    if self.Options.Min then value = math.max(value, self.Options.Min) end
    if self.Options.Max then value = math.min(value, self.Options.Max) end
    self.Value = value
    self.Field.Text = tostring(value)
    self:Fire(value, silent)
end

function Input:Get()
    return self.Value
end

return Input
