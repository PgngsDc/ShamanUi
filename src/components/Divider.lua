local Util = require(script.Parent.Parent.core.Util)

local Divider = {}
Divider.__index = Divider

function Divider.new(section, options)
    options = options or {}
    local self = setmetatable({}, Divider)
    self.Row = Util.Make("Frame", {
        BackgroundColor3 = options.Color or section.Window.Theme.Stroke,
        BackgroundTransparency = options.Transparency or 0,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, options.Height or 1),
    }, section.Body)
    return self
end

function Divider:Destroy()
    if self.Row then self.Row:Destroy() end
end

return Divider
