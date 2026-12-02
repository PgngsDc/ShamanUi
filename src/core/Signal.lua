-- Lightweight signal implementation.
local Signal = {}
Signal.__index = Signal

local Connection = {}
Connection.__index = Connection

function Connection:Disconnect()
    if not self.Connected then
        return
    end
    self.Connected = false
    local signal = self.Signal
    if signal then
        signal._connections[self] = nil
    end
    self.Signal = nil
end

function Signal.new()
    return setmetatable({
        _connections = {},
        _destroyed = false,
    }, Signal)
end

function Signal:Connect(callback)
    assert(type(callback) == "function", "Signal:Connect expects a function")
    assert(not self._destroyed, "Cannot connect to a destroyed signal")

    local connection = setmetatable({
        Connected = true,
        Signal = self,
        Callback = callback,
    }, Connection)

    self._connections[connection] = true
    return connection
end

function Signal:Once(callback)
    local connection
    connection = self:Connect(function(...)
        connection:Disconnect()
        callback(...)
    end)
    return connection
end

function Signal:Fire(...)
    if self._destroyed then
        return
    end

    local arguments = table.pack(...)
    for connection in pairs(self._connections) do
        if connection.Connected then
            task.spawn(function()
                if connection.Connected then
                    local ok, err = pcall(connection.Callback, table.unpack(arguments, 1, arguments.n))
                    if not ok then
                        warn("[NocturneUI] Signal callback failed:", err)
                    end
                end
            end)
        end
    end
end

function Signal:Wait()
    local thread = coroutine.running()
    local connection
    connection = self:Connect(function(...)
        connection:Disconnect()
        task.spawn(thread, ...)
    end)
    return coroutine.yield()
end

function Signal:DisconnectAll()
    for connection in pairs(self._connections) do
        connection:Disconnect()
    end
end

function Signal:Destroy()
    self:DisconnectAll()
    self._destroyed = true
end

return Signal
