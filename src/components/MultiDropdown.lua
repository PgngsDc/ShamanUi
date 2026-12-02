local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)

local MultiDropdown = {}
MultiDropdown.__index = MultiDropdown

function MultiDropdown.new(section, options)
    options = options or {}
    local self = setmetatable({}, MultiDropdown)
    self.Section = section
    self.Options = options
    self.Selected = {}
    self.Changed = require(script.Parent.Parent.core.Signal).new()
    self.Inner = require(script.Parent.Dropdown).new(section, {
        Name = options.Name,
        Description = options.Description,
        Options = options.Options or {},
        Default = options.Options and options.Options[1],
        MaxHeight = options.MaxHeight,
    })
    self.Row = self.Inner.Row
    self.Inner.SelectedLabel.Text = "Select multiple"
    self.Inner.Selector.Activated:Connect(function()
        self:_RefreshItems()
    end)
    return self
end

function MultiDropdown:_RefreshItems()
    for _, child in ipairs(self.Inner.List:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
    self.Inner.ListLayout = Util.List(self.Inner.List, Enum.FillDirection.Vertical, 3)
    for _, option in ipairs(self.Options.Options or {}) do
        local selected = table.find(self.Selected, option) ~= nil
        local item = Util.Make("TextButton", {
            AutoButtonColor = false,
            Text = (selected and "✓  " or "   ") .. tostring(option),
            TextColor3 = self.Inner.Theme.Text,
            TextSize = 10,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            BackgroundColor3 = selected and self.Inner.Theme.AccentSoft or self.Inner.Theme.SurfaceAlt,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 27),
            ZIndex = 32,
        }, self.Inner.List)
        Util.Padding(item, 8, 6, 0, 0)
        item.Activated:Connect(function()
            self:ToggleOption(option)
            self:_RefreshItems()
        end)
    end
    task.defer(function()
        if self.Inner.List and self.Inner.List.Parent then
            self.Inner.List.CanvasSize = UDim2.fromOffset(0, self.Inner.ListLayout.AbsoluteContentSize.Y + 10)
        end
    end)
end

function MultiDropdown:ToggleOption(option)
    local index = table.find(self.Selected, option)
    if index then
        table.remove(self.Selected, index)
    else
        table.insert(self.Selected, option)
    end
    self.Inner.SelectedLabel.Text = #self.Selected > 0 and table.concat(self.Selected, ", ") or "Select multiple"
    self.Changed:Fire(table.clone(self.Selected))
    if self.Options.Callback then
        task.spawn(self.Options.Callback, table.clone(self.Selected))
    end
end

function MultiDropdown:Set(values, silent)
    self.Selected = {}
    for _, value in ipairs(values or {}) do
        if table.find(self.Options.Options or {}, value) then
            table.insert(self.Selected, value)
        end
    end
    self.Inner.SelectedLabel.Text = #self.Selected > 0 and table.concat(self.Selected, ", ") or "Select multiple"
    self:_RefreshItems()
    if not silent and self.Options.Callback then
        task.spawn(self.Options.Callback, table.clone(self.Selected))
    end
end

function MultiDropdown:Get()
    return table.clone(self.Selected)
end

function MultiDropdown:OnChanged(callback)
    return self.Changed:Connect(callback)
end

function MultiDropdown:Destroy()
    self.Changed:Destroy()
    self.Inner:Destroy()
end

return MultiDropdown
