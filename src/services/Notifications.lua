local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Util = require(script.Parent.Parent.core.Util)

local Notifications = {}
local Active = {}

local function getHolder(parent)
    local holder = parent:FindFirstChild("NocturneUI_Notifications")
    if holder then return holder end
    holder = Util.Make("Frame", {
        Name = "NocturneUI_Notifications",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.fromOffset(310, 330),
    }, parent)
    Util.List(holder, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Right)
    return holder
end

function Notifications.Show(options, theme)
    local player = Players.LocalPlayer
    local parent = options.Parent or (player and player:WaitForChild("PlayerGui"))
    assert(parent, "Notification parent is required")
    local holder = getHolder(parent)

    local card = Util.Make("Frame", {
        BackgroundColor3 = theme.Surface,
        BackgroundTransparency = 0.02,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
    }, holder)
    Util.Corner(card, 11)
    Util.Stroke(card, theme.Stroke, 0.15, 1)

    local accent = Util.Make("Frame", {
        BackgroundColor3 = options.Color or theme.Accent,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(8, 9),
        Size = UDim2.new(0, 3, 1, -18),
    }, card)
    Util.Corner(accent, 3)

    local title = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Title or "Notification"),
        TextColor3 = theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(20, 10),
        Size = UDim2.new(1, -30, 0, 18),
    }, card)

    local body = Util.Make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(options.Content or ""),
        TextColor3 = theme.Muted,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextXAlignment = Enum.TextXAlignment.Left,
        Position = UDim2.fromOffset(20, 31),
        Size = UDim2.new(1, -30, 0, 29),
    }, card)

    table.insert(Active, card)
    TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 0, 72),
    }):Play()

    task.delay(options.Duration or 4, function()
        if card and card.Parent then
            local tween = TweenService:Create(card, TweenInfo.new(0.18), {
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
            })
            tween:Play()
            tween.Completed:Wait()
            card:Destroy()
            table.remove(Active, table.find(Active, card))
        end
    end)

    return card
end

function Notifications.Clear()
    for _, card in ipairs(Active) do
        if card and card.Parent then card:Destroy() end
    end
    table.clear(Active)
end

function Notifications.GetActive()
    return table.clone(Active)
end

return Notifications
