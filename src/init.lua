--[[
    NocturneUI Ultimate
    Modular Roblox Luau interface library.
    Client-side UI toolkit for Roblox Studio experiences.

    This package intentionally provides interface primitives only.
    Developers create their own tabs, sections, controls, and callbacks.
    It does not contain game automation, exploit functionality, or a premade menu.
]]

local Library = {}
Library.__index = Library

local Theme = require(script:WaitForChild("core"):WaitForChild("Theme"))
local Util = require(script:WaitForChild("core"):WaitForChild("Util"))
local Signal = require(script:WaitForChild("core"):WaitForChild("Signal"))
local Window = require(script:WaitForChild("core"):WaitForChild("Window"))
local Config = require(script:WaitForChild("services"):WaitForChild("Config"))
local Notifications = require(script:WaitForChild("services"):WaitForChild("Notifications"))

Library.Version = "2.0.0"
Library.Theme = Theme.Default
Library.Windows = {}
Library.Components = {}
Library.Config = Config
Library.Signal = Signal

local componentModules = {
    "Button", "Toggle", "Slider", "Dropdown", "MultiDropdown",
    "SearchDropdown", "Textbox", "Keybind", "Label", "Paragraph",
    "Divider", "ColorPicker", "Input", "Progress", "Image",
    "Checkbox", "RadioGroup", "Spacer", "Hotkey",
}

for _, moduleName in ipairs(componentModules) do
    Library.Components[moduleName] = require(script:WaitForChild("components"):WaitForChild(moduleName))
end

function Library:CreateWindow(options)
    options = options or {}
    local window = Window.new(self, options)
    table.insert(self.Windows, window)
    return window
end

function Library:SetTheme(overrides)
    Theme.Merge(self.Theme, overrides or {})
    for _, window in ipairs(self.Windows) do
        if window and not window.Destroyed then
            window:ApplyTheme(self.Theme)
        end
    end
end

function Library:GetTheme()
    return Util.DeepCopy(self.Theme)
end

function Library:ResetTheme()
    self.Theme = Util.DeepCopy(Theme.Default)
    for _, window in ipairs(self.Windows) do
        if window and not window.Destroyed then
            window:ApplyTheme(self.Theme)
        end
    end
end

function Library:Notify(options)
    return Notifications.Show(options or {}, self.Theme)
end

function Library:CreateConfigStore(options)
    return Config.new(options or {})
end

function Library:DestroyAll()
    for _, window in ipairs(self.Windows) do
        if window and not window.Destroyed then
            window:Destroy()
        end
    end
    table.clear(self.Windows)
end

function Library:GetVersion()
    return self.Version
end

return Library
