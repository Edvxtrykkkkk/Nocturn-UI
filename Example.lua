local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn Example"
})

local MainTab = Window:CreateTab("Main", "component")
local SettingsTab = Window:CreateTab("Settings", "power")

local MainSection = MainTab:CreateSection("General")

MainSection:CreateHeader({
	Name = "General Header",
	Text = "Interactive Controls",
	Visible = true
})

MainSection:CreateParagraph({
	Name = "General Info",
	Title = "About Nocturn UI",
	Text = "Modular Roblox UI library featuring smooth navigation, search filtering, and custom components.",
	TextWrapped = true,
	Visible = true
})

MainSection:CreateDivider({
	Name = "General Divider",
	Visible = true
})

MainSection:CreateToggle({
	Name = "Enable Feature",
	Description = "Enable or disable feature",
	Default = false,
	Visible = true,
	Callback = function(state)
		print("Toggle state:", state)
	end
})

MainSection:CreateButton({
	Name = "Run Action",
	Description = "Run an action",
	Visible = true,
	Callback = function()
		print("Button clicked")
	end
})

MainSection:CreateInput({
	Name = "Custom Value",
	Description = "Enter a value",
	Placeholder = "Type here...",
	Default = "",
	Visible = true,
	Callback = function(value, enterPressed)
		print("Input:", value, enterPressed)
	end
})

MainSection:CreateSlider({
	Name = "Speed",
	Description = "Adjust speed",
	Min = 0,
	Max = 100,
	Default = 50,
	Increment = 1,
	Visible = true,
	Callback = function(value)
		print("Slider:", value)
	end
})

MainSection:CreateCheckbox({
	Name = "Circular Check",
	Description = "Toggle circular selection",
	Default = true,
	Visible = true,
	Callback = function(state)
		print("Checkbox:", state)
	end
})

MainSection:CreateDropdown({
	Name = "Mode",
	Description = "Select mode",
	Options = { "Option 1", "Option 2", "Option 3" },
	Default = "Option 1",
	Visible = true,
	Callback = function(value)
		print("Dropdown:", value)
	end
})

MainSection:CreateMultiDropdown({
	Name = "Modules",
	Description = "Select multiple modules",
	Options = { "ESP", "Aimbot", "Movement", "Utility" },
	Default = { "ESP", "Utility" },
	Visible = true,
	Callback = function(values)
		print("MultiDropdown:", table.concat(values, ", "))
	end
})

MainSection:CreateList({
	Name = "Target List",
	Items = { "Alpha", "Beta", "Gamma", "Delta", "Epsilon" },
	Default = "Alpha",
	Searchable = true,
	Height = 136,
	Visible = true,
	Callback = function(value)
		print("List selected:", value)
	end
})

MainSection:CreateCustom({
	Name = "Custom Block",
	Height = 90,
	Visible = true,
	Children = {
		{
			Type = "TextLabel",
			Text = "Custom UI",
			Position = UDim2.fromOffset(14, 10),
			Size = UDim2.fromOffset(240, 16),
			Font = "Medium"
		},
		{
			Type = "Icon",
			Icon = "component",
			Position = UDim2.fromOffset(14, 34),
			Size = UDim2.fromOffset(16, 16),
			ImageColor3 = Color3.fromRGB(255, 120, 120)
		}
	},
	Build = function(container)
		local box = Instance.new("Frame")
		box.Size = UDim2.new(1, -28, 0, 24)
		box.Position = UDim2.fromOffset(14, 56)
		box.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
		box.BorderSizePixel = 0
		box.Parent = container

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 5)
		corner.Parent = box
	end
})

local SettingsSection = SettingsTab:CreateSection("Interface")

SettingsSection:CreateButton({
	Name = "Destroy Window",
	Description = "Close and clean up Nocturn UI",
	Visible = true,
	Callback = function()
		Window:Destroy()
	end
})
