local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Label = {}
Label.__index = Label
setmetatable(Label, { __index = Base })

function Label.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Height or 25), Label)
    self.Title:Destroy()
    self.TextLabel = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Text or options.Name or "Label"),
        TextColor3 = options.Color or self.Theme.Muted,
        Font = options.Bold and Enum.Font.GothamSemibold or Enum.Font.Gotham,
        TextSize = options.TextSize or 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.fromScale(1, 1),
    }, self.Row)
    return self
end

function Label:Set(value)
    self.TextLabel.Text = tostring(value)
end

function Label:SetColor(color)
    self.TextLabel.TextColor3 = color
end

return Label
