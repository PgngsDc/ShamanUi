local Util = require(script.Parent.Parent.core.Util)

local Image = {}
Image.__index = Image

function Image.new(section, options)
    options = options or {}
    local self = setmetatable({}, Image)
    self.Section = section
    self.Row = Util.Make("Frame", {
        BackgroundColor3 = section.Window.Theme.SurfaceAlt,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, options.Height or 110),
    }, section.Body)
    Util.Corner(self.Row, 9)
    self.Image = Util.Make("ImageLabel", {
        BackgroundTransparency = 1,
        Image = options.Image or "",
        ScaleType = options.ScaleType or Enum.ScaleType.Crop,
        Size = UDim2.fromScale(1, 1),
    }, self.Row)
    Util.Corner(self.Image, 9)
    if options.Caption then
        self.Caption = Util.Make("TextLabel", {
            BackgroundColor3 = section.Window.Theme.Background,
            BackgroundTransparency = 0.2,
            Text = tostring(options.Caption),
            TextColor3 = section.Window.Theme.Text,
            TextSize = 10,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            Position = UDim2.new(0, 8, 1, -28),
            Size = UDim2.new(1, -16, 0, 20),
        }, self.Row)
        Util.Corner(self.Caption, 6)
        Util.Padding(self.Caption, 7, 5, 0, 0)
    end
    return self
end

function Image:SetImage(image)
    self.Image.Image = tostring(image)
end

function Image:Destroy()
    self.Row:Destroy()
end

return Image
