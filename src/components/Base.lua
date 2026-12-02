local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)
local Signal = require(script.Parent.Parent.core.Signal)

local Base = {}
Base.__index = Base

function Base.new(section, options, height)
    local self = setmetatable({}, Base)
    self.Section = section
    self.Window = section.Window
    self.Theme = section.Window.Theme
    self.Options = options or {}
    self.Connections = {}
    self.Destroyed = false
    self.Changed = Signal.new()
    self.Value = options and options.Default
    self.Row = Util.Make("Frame", {
        Name = options and options.Name or "Control",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, height or 40),
    }, section.Body)

    self.Title = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options and options.Name or "Control"),
        TextColor3 = self.Theme.Text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(0, 1),
        Size = UDim2.new(1, -155, 0, 18),
    }, self.Row)

    if options and options.Description then
        self.Description = Util.Make("TextLabel", {
            BackgroundTransparency = 1,
            Text = tostring(options.Description),
            TextColor3 = self.Theme.Muted,
            Font = Enum.Font.Gotham,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.fromOffset(0, 19),
            Size = UDim2.new(1, -155, 0, 15),
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, self.Row)
    end
    return self
end

function Base:Track(connection)
    table.insert(self.Connections, connection)
    return connection
end

function Base:Fire(value, silent)
    self.Changed:Fire(value)
    if not silent and self.Options.Callback then
        Util.SafeCall(self.Options.Callback, value)
    end
end

function Base:Get()
    return self.Value
end

function Base:SetName(value)
    self.Options.Name = tostring(value)
    self.Title.Text = self.Options.Name
end

function Base:SetDescription(value)
    self.Options.Description = tostring(value)
    if self.Description then
        self.Description.Text = self.Options.Description
    end
end

function Base:OnChanged(callback)
    return self.Changed:Connect(callback)
end

function Base:Destroy()
    if self.Destroyed then return end
    self.Destroyed = true
    Util.DisconnectAll(self.Connections)
    self.Changed:Destroy()
    if self.Row then self.Row:Destroy() end
end

return Base
