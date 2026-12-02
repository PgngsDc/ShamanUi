local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Textbox = {}
Textbox.__index = Textbox
setmetatable(Textbox, { __index = Base })

function Textbox.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 48 or 38), Textbox)
    self.Value = tostring(options.Default or "")
    self.Field = Util.Make("TextBox", {
        ClearTextOnFocus = false,
        Text = self.Value,
        PlaceholderText = options.Placeholder or "Enter text...",
        PlaceholderColor3 = self.Theme.Muted,
        TextColor3 = self.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(options.Width or 145, 28),
        Position = UDim2.new(1, -(options.Width or 145), 0.5, -14),
    }, self.Row)
    Util.Corner(self.Field, 8)
    Util.Padding(self.Field, 9, 8, 0, 0)

    self:Track(self.Field.FocusLost:Connect(function(enterPressed)
        self.Value = self.Field.Text
        self:Fire(self.Value)
        if options.SubmitCallback then
            task.spawn(options.SubmitCallback, self.Value, enterPressed)
        end
    end))
    return self
end

function Textbox:Set(value, silent)
    self.Value = tostring(value or "")
    self.Field.Text = self.Value
    self:Fire(self.Value, silent)
end

function Textbox:Get()
    return self.Field.Text
end

function Textbox:Focus()
    self.Field:CaptureFocus()
end

function Textbox:ReleaseFocus()
    self.Field:ReleaseFocus()
end

return Textbox
