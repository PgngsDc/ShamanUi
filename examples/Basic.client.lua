local UI = require(game.ReplicatedStorage.NocturneUI)

local Window = UI:CreateWindow({
    Title = "Example Project",
    Subtitle = "NocturneUI component demo",
    LogoText = "EX",
    ProfileName = "Developer",
    ProfileSubtitle = "Example workspace",
})

local Main = Window:CreateTab("Main", "⌂")
local Settings = Main:CreateSection("Quick settings", {
    Description = "A small example built from library components.",
})

Settings:CreateToggle({
    Name = "Example enabled",
    Default = false,
    Callback = function(value)
        print("Enabled:", value)
    end,
})

Settings:CreateButton({
    Name = "Show notification",
    ButtonText = "Notify",
    Callback = function()
        UI:Notify({
            Title = "NocturneUI",
            Content = "Your callback ran successfully.",
            Duration = 3,
        })
    end,
})
