local UserInputService = game:GetService("UserInputService")
local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local Hotkey = {}
Hotkey.__index = Hotkey

function Hotkey.new(section, options)
    options = options or {}
    local self = setmetatable({}, Hotkey)
    self.Section = section
    self.Options = options
    self.Theme = section.Window.Theme
    self.Value = options.Default or Enum.KeyCode.Unknown
    self.Enabled = options.Enabled ~= false
    self.Changed = require(script.Parent.Parent.core.Signal).new()
    self.Row = Util.Make("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 36),
    }, section.Body)
    self.Label = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Name or "Hotkey"),
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size = UDim2.new(1, -125, 1, 0),
    }, self.Row)
    self.Button = Util.Make("TextButton", {
        AutoButtonColor = false,
        Text = self.Value.Name,
        TextColor3 = self.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        BackgroundColor3 = self.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -115, 0.5, -13),
        Size = UDim2.fromOffset(115, 26),
    }, self.Row)
    Util.Corner(self.Button, 7)
    self.Listening = false
    self.Button.Activated:Connect(function()
        self.Listening = true
        self.Button.Text = "Press key..."
    end)
    self.Connection = UserInputService.InputBegan:Connect(function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if self.Listening then
            self:Set(input.KeyCode)
            self.Listening = false
        elseif self.Enabled and not processed and input.KeyCode == self.Value then
            if self.Options.Callback then task.spawn(self.Options.Callback, input.KeyCode) end
            self.Changed:Fire(input.KeyCode)
        end
    end)
    return self
end

function Hotkey:Set(key, silent)
    if typeof(key) ~= "EnumItem" or key.EnumType ~= Enum.KeyCode then return end
    self.Value = key
    self.Button.Text = key.Name
    if not silent and self.Options.Callback then task.spawn(self.Options.Callback, key) end
    self.Changed:Fire(key)
end

function Hotkey:SetEnabled(enabled)
    self.Enabled = enabled == true
end

function Hotkey:Get()
    return self.Value
end

function Hotkey:Destroy()
    if self.Connection then self.Connection:Disconnect() end
    self.Changed:Destroy()
    self.Row:Destroy()
end

return Hotkey
