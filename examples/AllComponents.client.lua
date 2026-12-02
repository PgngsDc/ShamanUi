local UI = require(game.ReplicatedStorage.NocturneUI)

UI:SetTheme({
    Accent = Color3.fromRGB(142, 120, 255),
    AccentDark = Color3.fromRGB(76, 60, 135),
})

local Window = UI:CreateWindow({
    Title = "Component Gallery",
    Subtitle = "Everyday UI building blocks",
})

local Tab = Window:CreateTab("Components", "◈")
local Section = Tab:CreateSection("Controls", {
    Description = "A sample of the available component types.",
})

Section:CreateToggle({
    Name = "Toggle",
    Default = true,
    Callback = function(value) print("Toggle", value) end,
})

Section:CreateCheckbox({
    Name = "Checkbox",
    Default = false,
    Callback = function(value) print("Checkbox", value) end,
})

Section:CreateSlider({
    Name = "Slider",
    Min = 0,
    Max = 100,
    Step = 5,
    Default = 35,
    Callback = function(value) print("Slider", value) end,
})

Section:CreateDropdown({
    Name = "Dropdown",
    Options = {"Low", "Medium", "High"},
    Default = "Medium",
    Callback = function(value) print("Dropdown", value) end,
})

Section:CreateMultiDropdown({
    Name = "Multi-select",
    Options = {"One", "Two", "Three", "Four"},
    Callback = function(values) print("Multi", table.concat(values, ",")) end,
})

Section:CreateSearchDropdown({
    Name = "Searchable",
    Options = {"Apple", "Banana", "Cherry", "Dragonfruit"},
    Callback = function(value) print("Search", value) end,
})

Section:CreateTextbox({
    Name = "Textbox",
    Placeholder = "Enter a value",
    Callback = function(value) print("Text", value) end,
})

Section:CreateInput({
    Name = "Numeric input",
    Min = 0,
    Max = 500,
    Default = 100,
    Callback = function(value) print("Number", value) end,
})

Section:CreateKeybind({
    Name = "Keybind",
    Default = Enum.KeyCode.G,
    Callback = function(key) print("Key", key.Name) end,
})

Section:CreateColorPicker({
    Name = "Color",
    Default = UI.Theme.Accent,
    Callback = function(color) print("Color", color) end,
})

Section:CreateRadioGroup({
    Name = "Radio group",
    Options = {"Compact", "Comfortable", "Wide"},
    Default = "Comfortable",
    Callback = function(value) print("Radio", value) end,
})

Section:CreateProgress({
    Name = "Progress",
    Min = 0,
    Max = 100,
    Default = 62,
})

Section:CreateParagraph({
    Title = "Paragraph",
    Content = "Use this component to explain a group of settings or display useful information.",
    Height = 70,
})

Section:CreateLabel({
    Text = "Status: all systems ready",
    Color = UI.Theme.Success,
    Bold = true,
})

Section:CreateDivider()
Section:CreateSpacer({Height = 8})
