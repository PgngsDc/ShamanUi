-- Load NocturneUI from the ShamanUi GitHub repository.
local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/anthonytapioca-del/ShamanUi/main/dist/NocturneUI.lua"
))()

local Window = Library:CreateWindow({
    Title = "Example Project",
    Subtitle = "NocturneUI client interface",
    Size = UDim2.fromOffset(900, 590),
})

local Main = Window:CreateTab("Main", "⌂")
local General = Main:CreateSection("General", {
    Description = "A blank canvas for your own script features.",
})

General:CreateToggle({
    Name = "Demo toggle",
    Default = false,
    Callback = function(enabled)
        print("Demo toggle:", enabled)
    end,
})

General:CreateButton({
    Name = "Show notification",
    Callback = function()
        Library:Notify({
            Title = "NocturneUI",
            Description = "Your interface is running.",
        })
    end,
})
