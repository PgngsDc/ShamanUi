local Util = require(script.Parent.Parent.core.Util)

local Spacer = {}
Spacer.__index = Spacer

function Spacer.new(section, options)
    options = options or {}
    local self = setmetatable({}, Spacer)
    self.Row = Util.Make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, options.Height or 8),
    }, section.Body)
    return self
end

function Spacer:Destroy()
    self.Row:Destroy()
end

return Spacer
