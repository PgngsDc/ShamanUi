local Util = require(script.Parent.Parent.core.Util)
local Base = require(script.Parent.Base)
local Dropdown = require(script.Parent.Dropdown)

local SearchDropdown = {}
SearchDropdown.__index = SearchDropdown

function SearchDropdown.new(section, options)
    options = options or {}
    local self = setmetatable({}, SearchDropdown)
    self.Section = section
    self.Options = options
    self.AllOptions = table.clone(options.Options or {})
    self.FilteredOptions = table.clone(self.AllOptions)
    self.Inner = Dropdown.new(section, {
        Name = options.Name,
        Description = options.Description,
        Options = self.FilteredOptions,
        Default = options.Default,
        MaxHeight = options.MaxHeight,
        Callback = options.Callback,
        AllowCustom = options.AllowCustom,
    })
    self.Row = self.Inner.Row

    self.SearchBox = Util.Make("TextBox", {
        ClearTextOnFocus = false,
        Text = "",
        PlaceholderText = options.SearchPlaceholder or "Search options...",
        PlaceholderColor3 = self.Inner.Theme.Muted,
        TextColor3 = self.Inner.Theme.Text,
        TextSize = 10,
        Font = Enum.Font.Gotham,
        BackgroundColor3 = self.Inner.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Position = UDim2.new(1, -145, 1, 4),
        Size = UDim2.fromOffset(145, 24),
        Visible = false,
        ZIndex = 33,
    }, self.Row)
    Util.Corner(self.SearchBox, 7)

    self.Inner.Selector.Activated:Connect(function()
        self.SearchBox.Visible = self.Inner.Open
    end)
    self.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        self:Filter(self.SearchBox.Text)
    end)
    return self
end

function SearchDropdown:Filter(query)
    self.FilteredOptions = {}
    for _, option in ipairs(self.AllOptions) do
        if Util.Contains(option, query) then
            table.insert(self.FilteredOptions, option)
        end
    end
    self.Inner:SetOptions(self.FilteredOptions)
    self.Inner:SetOpen(true)
end

function SearchDropdown:Set(value, silent)
    self.Inner:Set(value, silent)
end

function SearchDropdown:Get()
    return self.Inner:Get()
end

function SearchDropdown:SetOptions(options)
    self.AllOptions = table.clone(options or {})
    self:Filter(self.SearchBox.Text)
end

function SearchDropdown:Destroy()
    self.Inner:Destroy()
end

return SearchDropdown
