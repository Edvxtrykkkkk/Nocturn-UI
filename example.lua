--[[
	Nocturn UI — Complete Example
	https://github.com/Edvxtrykkkkk/Nocturn-UI
]]

local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn Example",
})

Window:Notify({
	Title = "Nocturn UI Loaded",
	Desc = "Press RightShift (or double-tap outside) to toggle visibility.",
	Type = "Success",
	Icon = "sparkles",
	Duration = 4,
})

local homeBanner = Window:CreateCustom({
	Name = "Home Welcome Card",
	Height = 52,
	Visible = true,
	Children = {
		{
			Type = "Icon",
			Icon = "sparkles",
			Position = UDim2.fromOffset(14, 18),
			Size = UDim2.fromOffset(16, 16),
			ImageColor3 = Color3.fromHex("#9EC6FF"),
		},
		{
			Type = "TextLabel",
			Text = "Nocturn UI Showcase",
			Position = UDim2.fromOffset(38, 10),
			Size = UDim2.fromOffset(250, 14),
			Font = Enum.Font.BuilderSansMedium,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#FFFFFF"),
		},
		{
			Type = "TextLabel",
			Text = "All 12 components + Notify + Navigation",
			Position = UDim2.fromOffset(38, 26),
			Size = UDim2.fromOffset(260, 14),
			Font = Enum.Font.BuilderSans,
			TextSize = 10,
			TextColor3 = Color3.fromHex("#D4D4D4"),
			Transparency = 0.4,
		},
	},
})

if homeBanner then
	homeBanner:CreateTextLabel({
		Text = "v1.0",
		Position = UDim2.new(1, -56, 0.5, -7),
		Size = UDim2.fromOffset(42, 14),
		Font = Enum.Font.BuilderSansMedium,
		TextSize = 10,
		TextColor3 = Color3.fromHex("#A5A5AA"),
		TextXAlignment = Enum.TextXAlignment.Right,
	})
end

local ControlsTab = Window:CreateTab("Controls", "sliders-horizontal")

local IntroSection = ControlsTab:CreateSection("Introduction & Text")

IntroSection:CreateHeader({
	Name = "Controls Header",
	Text = "Interactive Component Suite",
	TextColor3 = Color3.fromHex("#A5A5AA"),
	TextSize = 11,
	Visible = true,
})

IntroSection:CreateParagraph({
	Name = "Controls Overview",
	Title = "Component Guide",
	Text = "Use the search bar below to filter items in real time. Every toggle, slider, input, and button triggers connected callbacks.",
	TextWrapped = true,
	Visible = true,
})

IntroSection:CreateDivider({
	Name = "Intro Divider",
	Visible = true,
})

local BasicSection = ControlsTab:CreateSection("Toggles, Checkboxes & Actions")

local featureToggle = BasicSection:CreateToggle({
	Name = "Enable Feature",
	Description = "Toggle boolean state on or off",
	Default = false,
	Visible = true,
	Callback = function(state)
		Window:Notify({
			Title = "Toggle Updated",
			Desc = "Enable Feature = " .. tostring(state),
			Type = if state then "Success" else "Info",
			Duration = 2.5,
		})
	end,
})

local autoSaveCheckbox = BasicSection:CreateCheckbox({
	Name = "Auto-Save Configuration",
	Description = "Circular checkbox selection state",
	Default = true,
	Visible = true,
	Callback = function(state)
		Window:Notify({
			Title = "Checkbox Changed",
			Desc = "Auto-Save = " .. tostring(state),
			Type = "Info",
			Icon = "check",
			Duration = 2.5,
		})
	end,
})

local InputSection = ControlsTab:CreateSection("Sliders & Text Input")

local speedSlider = InputSection:CreateSlider({
	Name = "Walk Speed",
	Description = "Integer slider (16 - 100)",
	Min = 16,
	Max = 100,
	Default = 24,
	Increment = 1,
	Visible = true,
	Callback = function(value)
		print("[Nocturn Example] Walk Speed:", value)
	end,
})

local precisionSlider = InputSection:CreateSlider({
	Name = "Opacity Multiplier",
	Description = "Decimal precision slider (0.0 - 1.0)",
	Min = 0.0,
	Max = 1.0,
	Default = 0.75,
	Increment = 0.05,
	Visible = true,
	Callback = function(value)
		print("[Nocturn Example] Opacity Multiplier:", value)
	end,
})

local profileInput = InputSection:CreateInput({
	Name = "Profile Name",
	Description = "Press Enter or unfocus to submit",
	Placeholder = "Enter profile name...",
	Default = "Default",
	Visible = true,
	Callback = function(value, enterPressed)
		Window:Notify({
			Title = "Input Submitted",
			Desc = string.format("Value: '%s' (Enter: %s)", tostring(value), tostring(enterPressed)),
			Type = "Info",
			Duration = 3,
		})
	end,
})

InputSection:CreateButton({
	Name = "Run Action & Reset Controls",
	Description = "Programmatically reads and updates controls via :Get() / :Set()",
	Visible = true,
	Callback = function()
		local currentName = profileInput:Get()
		featureToggle:Set(true)
		autoSaveCheckbox:Set(true)
		speedSlider:Set(50)
		precisionSlider:Set(1.0)
		Window:Notify({
			Title = "Controls Applied",
			Desc = "Applied profile '" .. tostring(currentName) .. "' with default preset.",
			Type = "Success",
			Duration = 3,
		})
	end,
})

local SelectionTab = Window:CreateTab("Selection", "list")

local DropdownSection = SelectionTab:CreateSection("Dropdowns")

local modeDropdown = DropdownSection:CreateDropdown({
	Name = "Execution Mode",
	Description = "Single-select dropdown with search",
	Options = { "Standard", "Fast", "Stealth", "Turbo", "Balanced", "Ultra" },
	Default = "Standard",
	Visible = true,
	Callback = function(selected)
		Window:Notify({
			Title = "Mode Selected",
			Desc = "Active mode: " .. tostring(selected),
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

local moduleMultiDropdown = DropdownSection:CreateMultiDropdown({
	Name = "Active Modules",
	Description = "Multi-select dropdown with live search",
	Options = { "Player", "Visual", "ESP", "Utility", "World", "Audio" },
	Default = { "Player", "Visual" },
	Visible = true,
	Callback = function(values)
		local summary = if #values > 0 then table.concat(values, ", ") else "None"
		Window:Notify({
			Title = "Modules Updated",
			Desc = "Selected (" .. tostring(#values) .. "): " .. summary,
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

DropdownSection:CreateButton({
	Name = "Refresh Dropdown Options",
	Description = "Dynamically updates Dropdown & MultiDropdown items",
	Visible = true,
	Callback = function()
		modeDropdown:Refresh({ "Low", "Medium", "High", "Extreme" })
		modeDropdown:Set("High")
		moduleMultiDropdown:Set({ "Player", "Utility", "World" })
		Window:Notify({
			Title = "Dropdowns Refreshed",
			Desc = "Updated option lists and active selections.",
			Type = "Success",
			Duration = 3,
		})
	end,
})

local ListSection = SelectionTab:CreateSection("Searchable List")

local targetList = ListSection:CreateList({
	Name = "Target Preset",
	Items = { "Alpha", "Beta", "Gamma", "Delta", "Epsilon", "Zeta", "Theta" },
	Default = "Alpha",
	Searchable = true,
	Height = 148,
	Visible = true,
	Callback = function(item)
		Window:Notify({
			Title = "List Item Picked",
			Desc = "Selected: " .. tostring(item),
			Type = "Success",
			Duration = 2.5,
		})
	end,
})

ListSection:CreateButton({
	Name = "Swap List Items",
	Description = "Replaces list contents via :SetItems()",
	Visible = true,
	Callback = function()
		targetList:SetItems({ "Preset One", "Preset Two", "Preset Three", "Preset Four", "Preset Five" })
		Window:Notify({
			Title = "List Updated",
			Desc = "Loaded new preset items into list.",
			Type = "Info",
			Duration = 2.5,
		})
	end,
})

local CustomTab = Window:CreateTab("Custom & Text", "globe")

local CustomSection = CustomTab:CreateSection("Declarative & Imperative Custom UI")

CustomSection:CreateCustom({
	Name = "Status Card",
	Height = 88,
	Visible = true,
	Children = {
		{
			Type = "Icon",
			Icon = "component",
			Position = UDim2.fromOffset(14, 12),
			Size = UDim2.fromOffset(16, 16),
			ImageColor3 = Color3.fromHex("#91FF80"),
		},
		{
			Type = "TextLabel",
			Text = "Custom Container Block",
			Position = UDim2.fromOffset(38, 12),
			Size = UDim2.fromOffset(240, 16),
			Font = Enum.Font.BuilderSansMedium,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#FFFFFF"),
		},
		{
			Type = "TextLabel",
			Text = "Combines Children table + Build(container)",
			Position = UDim2.fromOffset(14, 34),
			Size = UDim2.fromOffset(320, 14),
			Font = Enum.Font.BuilderSans,
			TextSize = 10,
			TextColor3 = Color3.fromHex("#D4D4D4"),
			Transparency = 0.35,
		},
	},
	Build = function(container)
		local badge = Instance.new("Frame")
		badge.Size = UDim2.new(1, -28, 0, 22)
		badge.Position = UDim2.fromOffset(14, 54)
		badge.BackgroundColor3 = Color3.fromHex("#181818")
		badge.BorderSizePixel = 0
		badge.ZIndex = 3
		badge.Parent = container

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 5)
		corner.Parent = badge

		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromHex("#26262A")
		stroke.Thickness = 1
		stroke.Parent = badge

		local badgeText = Instance.new("TextLabel")
		badgeText.Size = UDim2.fromScale(1, 1)
		badgeText.BackgroundTransparency = 1
		badgeText.Text = "Custom Roblox Instance inside Build(container)"
		badgeText.TextColor3 = Color3.fromHex("#D4D4D4")
		badgeText.TextSize = 10
		badgeText.Font = Enum.Font.BuilderSansMedium
		badgeText.ZIndex = 4
		badgeText.Parent = badge
	end,
})

CustomSection:CreateDivider({ Visible = true })

CustomSection:CreateHeader({
	Name = "Typography Header",
	Text = "Paragraph & Text Formatting",
	Visible = true,
})

CustomSection:CreateParagraph({
	Name = "Standalone Paragraph",
	Text = "Paragraph without a Title automatically adjusts vertical height for multi-line wrapped text inside Nocturn cards.",
	TextWrapped = true,
	TextSize = 11,
	Visible = true,
})

CustomTab:CreateToggle({
	Name = "Direct Tab Toggle",
	Description = "Created via Tab:CreateToggle() shorthand",
	Default = false,
	Visible = true,
	Callback = function(state)
		print("[Nocturn Example] Direct Tab Toggle:", state)
	end,
})

local NotifyTab = Window:CreateTab("Notifications", "bell")

local NotifyPresetsSection = NotifyTab:CreateSection("Built-in Notification Types")

NotifyPresetsSection:CreateButton({
	Name = "Send Info Notification",
	Description = "Window:Notify({ Type = 'Info' })",
	Visible = true,
	Callback = function()
		Window:Notify({
			Title = "Information",
			Desc = "This is a standard Info notification.",
			Type = "Info",
			Duration = 4,
		})
	end,
})

NotifyPresetsSection:CreateButton({
	Name = "Send Success Notification",
	Description = "Window:Notify({ Type = 'Success' })",
	Visible = true,
	Callback = function()
		Window:Notify({
			Title = "Saved Successfully",
			Desc = "All settings have been applied cleanly.",
			Type = "Success",
			Duration = 4,
		})
	end,
})

NotifyPresetsSection:CreateButton({
	Name = "Send Warning Notification",
	Description = "Window:Notify({ Type = 'Warn' })",
	Visible = true,
	Callback = function()
		Window:Notify({
			Title = "Warning",
			Desc = "High value detected on current preset.",
			Type = "Warn",
			Duration = 4,
		})
	end,
})

NotifyPresetsSection:CreateButton({
	Name = "Send Error Notification",
	Description = "Window:Notify({ Type = 'Error' })",
	Visible = true,
	Callback = function()
		Window:Notify({
			Title = "Action Failed",
			Desc = "Unable to complete requested operation.",
			Type = "Error",
			Duration = 4,
		})
	end,
})

NotifyPresetsSection:CreateButton({
	Name = "Custom Color, Icon & String Shorthand",
	Description = "Demonstrates custom Color3, Lucide icon, and Nocturn:Notify(str)",
	Visible = true,
	Callback = function()
		Nocturn:Notify("Quick string notification!")
		Window:Notify({
			Title = "Custom Styled Toast",
			Desc = "Uses custom purple Color3 and Lucide 'code' icon.",
			Color = Color3.fromHex("#BE91FF"),
			Icon = "code",
			Duration = 5,
		})
	end,
})

local NotifyRouterSection = NotifyTab:CreateSection("SetNotify & Pipeline Control")

NotifyRouterSection:CreateToggle({
	Name = "Use Custom SetNotify Handler",
	Description = "Routes all Notify calls to custom callback instead of UI",
	Default = false,
	Visible = true,
	Callback = function(enabled)
		if enabled then
			Window:SetNotify(function(cfg)
				warn(string.format("[Custom SetNotify] %s | %s (%s)", tostring(cfg.Title), tostring(cfg.Desc or cfg.Description), tostring(cfg.Type)))
			end)
			Window:Notify({
				Title = "Custom Handler Active",
				Desc = "Check F9 developer console for routed output.",
				Type = "Info",
			})
		else
			Window:SetNotify(nil)
			Window:Notify({
				Title = "Built-in Notify Restored",
				Desc = "Window:SetNotify(nil) restored default Nocturn UI.",
				Type = "Success",
				Duration = 3,
			})
		end
	end,
})

NotifyRouterSection:CreateButton({
	Name = "Clear All Active Notifications",
	Description = "Calls Nocturn.NotifyModule.Clear()",
	Visible = true,
	Callback = function()
		if Nocturn.NotifyModule then
			Nocturn.NotifyModule.Clear()
		end
	end,
})

local SystemTab = Window:CreateTab("System", "settings")

local NavSection = SystemTab:CreateSection("Navigation & Visibility")

local hiddenDemoRow = NavSection:CreateParagraph({
	Name = "Toggleable Paragraph",
	Title = "Dynamic Visibility Demo",
	Text = "This element can be shown or hidden dynamically via :SetVisible(bool).",
	Visible = true,
})

NavSection:CreateToggle({
	Name = "Show Dynamic Paragraph",
	Description = "Calls :SetVisible() on the paragraph above",
	Default = true,
	Visible = true,
	Callback = function(visible)
		hiddenDemoRow:SetVisible(visible)
	end,
})

NavSection:CreateButton({
	Name = "Navigate to Controls Tab",
	Description = "Calls Window:Navigate('Controls')",
	Visible = true,
	Callback = function()
		Window:Navigate("Controls")
	end,
})

NavSection:CreateButton({
	Name = "Navigate Back",
	Description = "Calls Window:Back()",
	Visible = true,
	Callback = function()
		Window:Back()
	end,
})

NavSection:CreateButton({
	Name = "Hide Window for 2 Seconds",
	Description = "Tests Window:SetVisible(false) -> Window:SetVisible(true)",
	Visible = true,
	Callback = function()
		Window:SetVisible(false)
		task.delay(2, function()
			Window:SetVisible(true)
		end)
	end,
})

local DangerSection = SystemTab:CreateSection("Cleanup")

DangerSection:CreateButton({
	Name = "Destroy Nocturn UI",
	Description = "Closes window, disconnects listeners, and cleans up",
	Visible = true,
	Callback = function()
		if Nocturn.NotifyModule then
			Nocturn.NotifyModule.Clear()
		end
		Window:Destroy()
	end,
})
