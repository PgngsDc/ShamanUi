local Util = require(script.Parent.Util)

local Theme = {}
Theme.Default = {
    Background = Color3.fromRGB(9, 10, 16),
    Sidebar = Color3.fromRGB(13, 14, 22),
    Surface = Color3.fromRGB(19, 21, 31),
    SurfaceAlt = Color3.fromRGB(27, 28, 43),
    SurfaceRaised = Color3.fromRGB(35, 36, 53),
    Hover = Color3.fromRGB(43, 42, 64),
    Stroke = Color3.fromRGB(65, 61, 91),
    Text = Color3.fromRGB(245, 244, 252),
    Muted = Color3.fromRGB(157, 158, 180),
    Faint = Color3.fromRGB(103, 105, 130),
    Accent = Color3.fromRGB(169, 133, 255),
    AccentDark = Color3.fromRGB(103, 76, 180),
    AccentSoft = Color3.fromRGB(53, 43, 83),
    Success = Color3.fromRGB(119, 211, 165),
    Warning = Color3.fromRGB(242, 190, 108),
    Danger = Color3.fromRGB(237, 111, 129),
    Info = Color3.fromRGB(112, 176, 238),
    White = Color3.fromRGB(255, 255, 255),
    Black = Color3.fromRGB(0, 0, 0),
}

function Theme.Merge(target, overrides)
    for key, value in pairs(overrides) do
        if target[key] ~= nil and typeof(value) == typeof(target[key]) then
            target[key] = value
        else
            warn("[ShamanUi] Ignoring invalid theme value:", key)
        end
    end
    return target
end

function Theme.Clone()
    return Util.DeepCopy(Theme.Default)
end

return Theme
