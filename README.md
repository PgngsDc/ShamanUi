# ShamanUi

A modular, dark-themed Roblox Luau **UI library designed primarily for client-side script environments**, including executor-based Lua environments. It provides interface components only: developers build their own tabs, sections, controls, and callbacks.

> No premade gameplay menu, automation, targeting, remote-event abuse, or game-manipulation features are included.

## Highlights

- Single-file distribution at `dist/ShamanUi.lua` for raw GitHub hosting
- Executor-oriented loading with `loadstring(game:HttpGet(...))()` where supported
- Optional `gethui()` GUI parenting with CoreGui and PlayerGui fallbacks
- No dependency on a Roblox Studio ModuleScript hierarchy in the bundled build
- Refined dark interface with gradient surfaces, layered borders, and soft depth\n- Animated window entrance, minimize/restore, maximize, close, and visibility transitions\n- Animated sidebar active indicator, tab hover states, and page transitions\n- Draggable, minimizable, maximizable, closable windows
- Sidebar tabs, independently scrolling pages, and section cards
- Toggles, checkboxes, buttons, sliders, dropdowns, searchable and multi-select dropdowns
- Textboxes, numeric inputs, keybinds, hotkeys, color pickers, radio groups
- Labels, paragraphs, images, dividers, spacers, and progress indicators
- Notifications, themes, signals, cleanup, and config serialization
- Examples, API reference, theming guide, and manual test plan

## Executor-style installation

This repository is already hosted at `PgngsDc/ShamanUi`. The raw loader URL is ready to use.

```lua
local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/PgngsDc/ShamanUi/main/dist/ShamanUi.lua"
))()

local Window = Library:CreateWindow({
    Title = "My Script",
    Subtitle = "Powered by ShamanUi",
    Size = UDim2.fromOffset(940, 620),
})

local Main = Window:CreateTab("Main", "⌂")
local Settings = Main:CreateSection("Settings", {
    Description = "Your own controls go here.",
})

Settings:CreateToggle({
    Name = "Example toggle",
    Default = false,
    Callback = function(value)
        print("Toggle:", value)
    end,
})

Settings:CreateButton({
    Name = "Example button",
    Callback = function()
        Library:Notify({ Title = "ShamanUi", Description = "Button pressed." })
    end,
})
```

`loadstring`, HTTP requests, and `gethui` availability vary by environment. The bundled UI library does not attempt to enable these capabilities or bypass platform restrictions. If `gethui()` is unavailable, the library falls back to CoreGui and then PlayerGui. You can always provide `Parent` in `CreateWindow` options.

## Roblox Studio installation

The source modules are also kept under `src/` for Studio developers. Copy the folder structure into a ModuleScript package and require its `init` module from a LocalScript.

```lua
local Library = require(game.ReplicatedStorage.ShamanUi)
```

## Repository layout

```text
ShamanUi/
├── dist/ShamanUi.lua     # Single-file bundled distribution
├── src/                    # Readable modular source
├── examples/               # Usage examples
├── docs/                   # API and component documentation
├── scripts/build.py        # Rebuilds the single-file distribution
├── tests/                  # Manual compatibility test plan
└── README.md
```

## Config persistence

The config service serializes and deserializes JSON and accepts a storage adapter. Persistence APIs differ between environments, so supply your own adapter if you want to save configs. Do not put private credentials or privileged server secrets in client scripts.

## Compatibility notes

- Built for Roblox Luau APIs and client-side GUI creation.
- Executor-specific functions are optional and feature-detected.
- Some executors may have different GUI parenting, input, HTTP, or `loadstring` behavior.
- Test the UI in each target environment; no universal executor compatibility is promised.

## License

MIT.
