local Util = require(script.Parent.Parent.core.Util)

local Paragraph = {}
Paragraph.__index = Paragraph

function Paragraph.new(section, options)
    options = options or {}
    local self = setmetatable({}, Paragraph)
    self.Section = section
    self.Options = options
    self.Theme = section.Window.Theme
    self.Row = Util.Make("Frame", {
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, options.Height or 70),
    }, section.Body)
    Util.Corner(self.Row, 9)
    Util.Padding(self.Row, 10, 10, 8, 8)
    self.Heading = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Title or "Information"),
        TextColor3 = self.Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 17),
    }, self.Row)
    self.Body = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Content or ""),
        TextColor3 = self.Theme.Muted,
        Font = Enum.Font.Gotham,
        TextSize = options.TextSize or 10,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(0, 21),
        Size = UDim2.new(1, 0, 1, -21),
    }, self.Row)
    return self
end

function Paragraph:SetTitle(value)
    self.Heading.Text = tostring(value)
end

function Paragraph:SetContent(value)
    self.Body.Text = tostring(value)
end

function Paragraph:Destroy()
    if self.Row then self.Row:Destroy() end
end

return Paragraph
