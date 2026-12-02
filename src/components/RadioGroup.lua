local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local RadioGroup = {}
RadioGroup.__index = RadioGroup

function RadioGroup.new(section, options)
    options = options or {}
    local self = setmetatable({}, RadioGroup)
    self.Section = section
    self.Options = options
    self.Theme = section.Window.Theme
    self.Value = options.Default or (options.Options and options.Options[1])
    self.Changed = require(script.Parent.Parent.core.Signal).new()
    self.Row = Util.Make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, options.Height or 48),
    }, section.Body)
    self.Title = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Choose one"),
        TextColor3 = self.Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, 0, 0, 17),
    }, self.Row)
    self.OptionsFrame = Util.Make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 20),
        Size = UDim2.new(1, 0, 0, 25),
    }, self.Row)
    Util.List(self.OptionsFrame, Enum.FillDirection.Horizontal, 8)
    self.Buttons = {}
    for _, option in ipairs(options.Options or {}) do
        local button = Util.Make("TextButton", {
            AutoButtonColor = false,
            Text = (option == self.Value and "● " or "○ ") .. tostring(option),
            TextColor3 = option == self.Value and self.Theme.Accent or self.Theme.Muted,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(95, 24),
        }, self.OptionsFrame)
        button.Activated:Connect(function()
            self:Set(option)
        end)
        self.Buttons[option] = button
    end
    return self
end

function RadioGroup:Set(value, silent)
    if not table.find(self.Options.Options or {}, value) then return end
    self.Value = value
    for option, button in pairs(self.Buttons) do
        local selected = option == value
        button.Text = (selected and "● " or "○ ") .. tostring(option)
        button.TextColor3 = selected and self.Theme.Accent or self.Theme.Muted
    end
    self.Changed:Fire(value)
    if not silent and self.Options.Callback then
        task.spawn(self.Options.Callback, value)
    end
end

function RadioGroup:Get()
    return self.Value
end

function RadioGroup:OnChanged(callback)
    return self.Changed:Connect(callback)
end

function RadioGroup:Destroy()
    self.Changed:Destroy()
    self.Row:Destroy()
end

return RadioGroup
