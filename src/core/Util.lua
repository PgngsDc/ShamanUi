local Util = {}

function Util.DeepCopy(value, seen)
    if type(value) ~= "table" then
        return value
    end

    seen = seen or {}
    if seen[value] then
        return seen[value]
    end

    local copy = {}
    seen[value] = copy

    for key, item in pairs(value) do
        copy[Util.DeepCopy(key, seen)] = Util.DeepCopy(item, seen)
    end

    return setmetatable(copy, getmetatable(value))
end

function Util.Merge(target, source)
    for key, value in pairs(source) do
        if type(value) == "table" and type(target[key]) == "table" then
            Util.Merge(target[key], value)
        else
            target[key] = Util.DeepCopy(value)
        end
    end
    return target
end

function Util.Clamp(value, minimum, maximum)
    return math.max(minimum, math.min(maximum, value))
end

function Util.RoundToStep(value, step)
    step = step or 1
    if step <= 0 then
        return value
    end
    return math.floor((value / step) + 0.5) * step
end

function Util.Trim(value)
    return tostring(value):match("^%s*(.-)%s*$")
end

function Util.StartsWith(value, prefix)
    return string.sub(value, 1, #prefix) == prefix
end

function Util.Contains(value, query)
    return string.find(string.lower(tostring(value)), string.lower(tostring(query)), 1, true) ~= nil
end

function Util.ShallowEqual(a, b)
    if a == b then
        return true
    end
    if type(a) ~= "table" or type(b) ~= "table" then
        return false
    end
    for key, value in pairs(a) do
        if b[key] ~= value then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

function Util.ArrayContains(array, value)
    for _, item in ipairs(array) do
        if item == value then
            return true
        end
    end
    return false
end

function Util.RemoveValue(array, value)
    for index, item in ipairs(array) do
        if item == value then
            table.remove(array, index)
            return true
        end
    end
    return false
end

function Util.SafeCall(callback, ...)
    if type(callback) ~= "function" then
        return true
    end
    local arguments = table.pack(...)
    local ok, result = pcall(function()
        return callback(table.unpack(arguments, 1, arguments.n))
    end)
    if not ok then
        warn("[NocturneUI] Callback error:", result)
    end
    return ok, result
end

function Util.Make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

function Util.Corner(parent, radius)
    return Util.Make("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
    }, parent)
end

function Util.Stroke(parent, color, transparency, thickness)
    return Util.Make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
    }, parent)
end

function Util.Padding(parent, left, right, top, bottom)
    return Util.Make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

function Util.List(parent, direction, gap, horizontalAlignment)
    return Util.Make("UIListLayout", {
        FillDirection = direction or Enum.FillDirection.Vertical,
        Padding = UDim.new(0, gap or 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = horizontalAlignment or Enum.HorizontalAlignment.Left,
    }, parent)
end

function Util.Tween(service, object, duration, properties, style, direction)
    local info = TweenInfo.new(
        duration or 0.16,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    )
    local tween = service:Create(object, info, properties)
    tween:Play()
    return tween
end

function Util.ColorLerp(a, b, alpha)
    return a:Lerp(b, Util.Clamp(alpha, 0, 1))
end

function Util.FormatNumber(value, decimals)
    decimals = decimals or 0
    return string.format("%." .. tostring(decimals) .. "f", value)
end

function Util.MakeId(prefix)
    return (prefix or "item") .. "_" .. tostring(math.floor(os.clock() * 1000000))
end

function Util.GetPath(root, path)
    local current = root
    for segment in string.gmatch(path, "[^%.]+") do
        if type(current) ~= "table" then
            return nil
        end
        current = current[segment]
    end
    return current
end

function Util.SetPath(root, path, value)
    local parts = {}
    for segment in string.gmatch(path, "[^%.]+") do
        table.insert(parts, segment)
    end
    local current = root
    for index = 1, #parts - 1 do
        current[parts[index]] = current[parts[index]] or {}
        current = current[parts[index]]
    end
    current[parts[#parts]] = value
end

function Util.DisconnectAll(connections)
    for _, connection in ipairs(connections) do
        pcall(function()
            connection:Disconnect()
        end)
    end
    table.clear(connections)
end

function Util.DestroyChildren(parent)
    for _, child in ipairs(parent:GetChildren()) do
        child:Destroy()
    end
end

function Util.IsFiniteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

return Util
