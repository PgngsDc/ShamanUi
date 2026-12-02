local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Button = {}
Button.__index = Button
setmetatable(Button, { __index = Base })

function Button.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 45 or 36), Button)
    self.Button = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = tostring(options.ButtonText or "Run"),
        TextColor3 = self.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        BackgroundColor3 = options.Color or self.Theme.AccentDark,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(options.Width or 100, 28),
        Position = UDim2.new(1, -(options.Width or 100), 0.5, -14),
    }, self.Row)
    Util.Corner(self.Button, 8)
    self:Track(self.Button.MouseEnter:Connect(function()
        Util.Tween(TweenService, self.Button, 0.12, { BackgroundColor3 = self.Theme.Accent })
    end))
    self:Track(self.Button.MouseLeave:Connect(function()
        Util.Tween(TweenService, self.Button, 0.12, {
            BackgroundColor3 = options.Color or self.Theme.AccentDark,
        })
    end))
    self:Track(self.Button.Activated:Connect(function()
        if options.Callback then
            task.spawn(function()
                Util.SafeCall(options.Callback)
            end)
        end
        self.Changed:Fire()
    end))
    return self
end

function Button:SetText(value)
    self.Button.Text = tostring(value)
end

function Button:SetEnabled(enabled)
    self.Button.Active = enabled == true
    self.Button.AutoButtonColor = enabled == true
    self.Button.TextTransparency = enabled and 0 or 0.45
end

return Button
