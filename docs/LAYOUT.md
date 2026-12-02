# Layout and design guide

NocturneUI uses a dashboard-style shell with a left navigation rail and a scrolling content page.

## Window sizing

```lua
local Window = UI:CreateWindow({
    Size = UDim2.fromOffset(920, 620),
    SidebarWidth = 205,
    Position = UDim2.fromScale(0.5, 0.5),
})
```

## Multiple tabs

```lua
local General = Window:CreateTab("General", "⌂")
local Appearance = Window:CreateTab("Appearance", "◉")
local Advanced = Window:CreateTab("Advanced", "⚙")
```

## Multiple sections

```lua
local Basics = General:CreateSection("Basics", {
    Description = "Frequently used options.",
})
local Diagnostics = General:CreateSection("Diagnostics", {
    Description = "Status and debug information.",
})
```

## Suggested organization

- Put common controls in the first tab.
- Use a separate appearance tab for colors and layout preferences.
- Use an advanced tab for less frequently changed options.
- Keep each section focused on one purpose.
- Use paragraph controls for help rather than long control names.
- Use labels and progress bars for status feedback.
