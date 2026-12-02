local HttpService = game:GetService("HttpService")
local Util = require(script.Parent.Parent.core.Util)

-- Config persistence is adapter-based.
-- Roblox clients should not write arbitrary local files. In Studio experiences,
-- provide your own trusted save/load adapter (for example, a server DataStore
-- endpoint) rather than assuming client filesystem access exists.

local Config = {}
Config.__index = Config

function Config.new(options)
    local self = setmetatable({}, Config)
    self.Options = options
    self.Adapter = options.Adapter
    self.Prefix = options.Prefix or "NocturneUI"
    self.Changed = require(script.Parent.Parent.core.Signal).new()
    self.Cache = {}
    return self
end

function Config:_Key(name)
    return self.Prefix .. "_" .. tostring(name)
end

function Config:Serialize(data)
    local ok, result = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if not ok then
        return false, result
    end
    return true, result
end

function Config:Deserialize(raw)
    local ok, result = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not ok then
        return false, result
    end
    return true, result
end

function Config:Save(name, data)
    assert(type(name) == "string" and name ~= "", "Config name is required")
    local ok, encoded = self:Serialize(data)
    if not ok then
        return false, encoded
    end

    self.Cache[self:_Key(name)] = encoded
    if self.Adapter and type(self.Adapter.Save) == "function" then
        local success, err = pcall(self.Adapter.Save, self:_Key(name), encoded)
        if not success then
            return false, err
        end
    end
    self.Changed:Fire("Saved", name)
    return true
end

function Config:Load(name)
    assert(type(name) == "string" and name ~= "", "Config name is required")
    local key = self:_Key(name)
    local encoded = self.Cache[key]

    if self.Adapter and type(self.Adapter.Load) == "function" then
        local ok, result = pcall(self.Adapter.Load, key)
        if not ok then
            return false, result
        end
        if result ~= nil then encoded = result end
    end

    if not encoded then
        return false, "Config does not exist"
    end
    local ok, decoded = self:Deserialize(encoded)
    if not ok then
        return false, decoded
    end
    self.Changed:Fire("Loaded", name, decoded)
    return true, decoded
end

function Config:Delete(name)
    local key = self:_Key(name)
    self.Cache[key] = nil
    if self.Adapter and type(self.Adapter.Delete) == "function" then
        local ok, err = pcall(self.Adapter.Delete, key)
        if not ok then return false, err end
    end
    self.Changed:Fire("Deleted", name)
    return true
end

function Config:List()
    local names = {}
    for key in pairs(self.Cache) do
        if string.sub(key, 1, #self.Prefix + 1) == self.Prefix .. "_" then
            table.insert(names, string.sub(key, #self.Prefix + 2))
        end
    end
    table.sort(names)
    return names
end

function Config:OnChanged(callback)
    return self.Changed:Connect(callback)
end

function Config:Destroy()
    self.Changed:Destroy()
end

return Config
