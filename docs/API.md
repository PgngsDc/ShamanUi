# API reference

## Library

| Method | Description |
|---|---|
| `UI:CreateWindow(options)` | Creates a window |
| `UI:SetTheme(overrides)` | Merges supported theme colors |
| `UI:GetTheme()` | Returns a copy of the current theme |
| `UI:ResetTheme()` | Restores default theme |
| `UI:Notify(options)` | Creates a toast notification |
| `UI:CreateConfigStore(options)` | Creates a JSON config manager |
| `UI:DestroyAll()` | Destroys every library window |
| `UI:GetVersion()` | Returns library version |

## Window

`CreateWindow` options:

| Property | Type | Default |
|---|---|---|
| `Title` | string | NocturneUI |
| `Subtitle` | string | Interface framework |
| `LogoText` | string | N |
| `ProfileName` | string | LocalPlayer.DisplayName |
| `ProfileSubtitle` | string | Workspace |
| `Size` | UDim2 | 900x590 |
| `Position` | UDim2 | center |
| `SidebarWidth` | number | 190 |
| `CornerRadius` | number | 16 |
| `DisplayOrder` | number | 20 |
| `Parent` | Instance | PlayerGui |

Window methods:

- `CreateTab(name, icon?)`
- `SelectTab(tab)`
- `SetTitle(text)`
- `SetSubtitle(text)`
- `SetProfile(name, subtitle)`
- `SetVisible(boolean)`
- `Toggle()`
- `SetMinimized(boolean)`
- `SetMaximized(boolean)`
- `ApplyTheme(theme)`
- `Destroy()`

## Tab

- `tab:CreateSection(name, options?)`
- `tab:SetActive(boolean)`
- `tab:SetName(name)`
- `tab:UpdateCanvas()`
- `tab:Destroy()`

Section options include `Description`, `Width`, `WidthOffset`, `CornerRadius`, and `ControlGap`.

## Control conventions

Most controls accept:
- `Name`
- `Description`
- `Default`
- `Callback`

Most stateful controls expose:
- `Get()`
- `Set(value, silent?)`
- `OnChanged(callback)`

The `silent` argument suppresses the configured callback while still updating the visual state. Some specialized controls have their own methods documented in the components guide.
