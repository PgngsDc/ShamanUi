local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Keybind = {}
Keybind.__index = Keybind
setmetatable(Keybind, { __index = Base })

function Keybind.new(section, options)
    options = options or {}
    local self = setmetatable(Base.new(section, options, options.Description and 47 or 37), Keybind)
    self.Value = options.Default or Enum.KeyCode.RightShift
    self.Listening = false

    self.Button = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = self.Value.Name,
        TextColor3 = self.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.GothamSemibold,
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(105, 27),
        Position = UDim2.new(1, -105, 0.5, -13),
    }, self.Row)
    Util.Corner(self.Button, 8)

    self:Track(self.Button.Activated:Connect(function()
        self.Listening = true
        self.Button.Text = "Press a key..."
        self.Button.BackgroundColor3 = self.Theme.AccentDark
    end))

    self:Track(UserInputService.InputBegan:Connect(function(input, processed)
        if self.Listening and input.UserInputType == Enum.UserInputType.Keyboard then
            self:Set(input.KeyCode)
            self.Listening = false
            return
        end
        if not processed and input.UserInputType == Enum.UserInputType.Keyboard
            and input.KeyCode == self.Value then
            self:Fire(self.Value)
        end
    end))
    return self
end

function Keybind:Set(keyCode, silent)
    if typeof(keyCode) ~= "EnumItem" or keyCode.EnumType ~= Enum.KeyCode then
        return
    end
    self.Value = keyCode
    self.Button.Text = keyCode.Name
    self.Button.BackgroundColor3 = self.Theme.SurfaceAlt
    self.Listening = false
    self:Fire(keyCode, silent)
end

function Keybind:Get()
    return self.Value
end

return Keybind
