# Components guide

## Toggle

```lua
local toggle = section:CreateToggle({
    Name = "Enabled",
    Description = "Optional detail",
    Default = false,
    Callback = function(value) print(value) end,
})
toggle:Set(true)
print(toggle:Get())
```

## Checkbox

Boolean checkbox with `Set`, `Get`, and callback support.

## Button

```lua
section:CreateButton({
    Name = "Refresh",
    ButtonText = "Refresh",
    Width = 105,
    Callback = function() print("Clicked") end,
})
```

## Slider

```lua
local slider = section:CreateSlider({
    Name = "Scale",
    Min = 0,
    Max = 200,
    Step = 5,
    Default = 50,
    Callback = function(value) end,
})
slider:Set(75)
slider:SetRange(0, 300)
```

## Dropdown

```lua
local dropdown = section:CreateDropdown({
    Name = "Mode",
    Options = {"Quiet", "Balanced", "Fast"},
    Default = "Balanced",
    Callback = function(value) end,
})
dropdown:Set("Fast")
dropdown:SetOptions({"A", "B", "C"})
```

## MultiDropdown

```lua
local multi = section:CreateMultiDropdown({
    Name = "Categories",
    Options = {"One", "Two", "Three"},
    Callback = function(values) end,
})
multi:Set({"One", "Three"})
print(table.concat(multi:Get(), ", "))
```

## SearchDropdown

```lua
local search = section:CreateSearchDropdown({
    Name = "Find item",
    Options = {"Alpha", "Beta", "Gamma"},
    SearchPlaceholder = "Type to filter...",
    Callback = function(value) end,
})
search:SetOptions({"Delta", "Epsilon"})
```

## Textbox

```lua
local box = section:CreateTextbox({
    Name = "Nickname",
    Placeholder = "Enter text",
    Default = "",
    Callback = function(text) end,
})
box:Focus()
box:Set("Sample")
```

## Input

Numeric input with optional `Min`, `Max`, and `Width`.

## Keybind and Hotkey

```lua
section:CreateKeybind({
    Name = "Shortcut",
    Default = Enum.KeyCode.G,
    Callback = function(keyCode) end,
})
```

The control lets the user click its key display and press a new key.

## ColorPicker

```lua
local color = section:CreateColorPicker({
    Name = "Accent color",
    Default = Color3.fromRGB(151, 123, 255),
    Callback = function(value) end,
})
color:Set(Color3.fromRGB(255, 120, 150))
```

The picker uses HSV values internally and exposes a Color3.

## RadioGroup

```lua
local radio = section:CreateRadioGroup({
    Name = "Display mode",
    Options = {"Compact", "Comfortable", "Wide"},
    Default = "Comfortable",
    Callback = function(value) end,
})
```

## Label and Paragraph

Labels are single-line status text. Paragraphs have a title and wrapped content.

```lua
local label = section:CreateLabel({
    Text = "Status: ready",
    Color = UI.Theme.Success,
    Bold = true,
})
label:Set("Status: updated")

local paragraph = section:CreateParagraph({
    Title = "Information",
    Content = "Description text goes here.",
    Height = 75,
})
paragraph:SetContent("New content")
```

## Progress

```lua
local progress = section:CreateProgress({
    Name = "Download",
    Min = 0,
    Max = 100,
    Default = 25,
})
progress:Set(70)
```

## Image, Divider, Spacer

- `CreateImage({Image = "rbxassetid://...", Height = 120, Caption = "..."})`
- `CreateDivider({Color = UI.Theme.Stroke})`
- `CreateSpacer({Height = 10})`

## Notifications

```lua
UI:Notify({
    Title = "Saved",
    Content = "Your preferences were saved.",
    Duration = 3,
    Color = UI.Theme.Success,
})
```
