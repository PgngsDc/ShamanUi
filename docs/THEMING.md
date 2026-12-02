# Theme customization

Set theme values before creating windows and controls for consistent styling.

```lua
UI:SetTheme({
    Background = Color3.fromRGB(8, 9, 14),
    Sidebar = Color3.fromRGB(12, 13, 20),
    Surface = Color3.fromRGB(17, 19, 28),
    SurfaceAlt = Color3.fromRGB(23, 25, 36),
    SurfaceRaised = Color3.fromRGB(29, 31, 44),
    Hover = Color3.fromRGB(36, 38, 53),
    Stroke = Color3.fromRGB(47, 49, 66),
    Text = Color3.fromRGB(240, 240, 248),
    Muted = Color3.fromRGB(143, 146, 164),
    Faint = Color3.fromRGB(95, 99, 119),
    Accent = Color3.fromRGB(151, 123, 255),
    AccentDark = Color3.fromRGB(83, 66, 143),
    AccentSoft = Color3.fromRGB(44, 37, 69),
    Success = Color3.fromRGB(119, 211, 165),
    Warning = Color3.fromRGB(242, 190, 108),
    Danger = Color3.fromRGB(237, 111, 129),
    Info = Color3.fromRGB(112, 176, 238),
})
```

Supported keys are listed in `src/core/Theme.lua`. Invalid keys and mismatched value types are ignored with a warning.

Current theme changes are applied to the window shell. Controls already created may retain their creation-time colors. Set your theme before building the interface for best results.
