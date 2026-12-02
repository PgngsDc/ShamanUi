# Config saving and loading

NocturneUI includes JSON encoding and an adapter-based persistence layer.

```lua
local Store = UI:CreateConfigStore({
    Prefix = "MyExperience",
    Adapter = {
        Save = function(key, json)
            -- Send the JSON to your own trusted server persistence endpoint.
            -- Keep credentials and DataStore access on the server.
        end,
        Load = function(key)
            -- Return the JSON string for this key.
        end,
        Delete = function(key)
            -- Delete this key on your server.
        end,
    },
})

local state = {
    Enabled = true,
    Volume = 75,
    Mode = "Balanced",
}

local saved, saveError = Store:Save("default", state)
local loaded, result = Store:Load("default")
local names = Store:List()
Store:Delete("default")
```

## Security notes

- A LocalScript cannot securely hold server credentials.
- Do not expose DataStore keys or private API tokens to clients.
- Validate data on the server before saving it.
- Treat loaded config data as untrusted input.
- The in-memory cache is temporary and is not durable across sessions.
- An adapter is required for persistent storage.
