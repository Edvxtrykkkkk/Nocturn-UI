# Nocturn UI

![Lua](https://img.shields.io/badge/Language-Lua%20%2F%20Luau-blue.svg)
![Roblox](https://img.shields.io/badge/Platform-Roblox-black.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

Nocturn UI is a dark-themed modular UI library for Roblox featuring smooth page navigation, real-time search filtering, keyboard/touch shortcut controls, automatic instance cleanup, a connected notification pipeline (`Notify` / `SetNotify`), and 12 interactive components.

---

## Quick Start

### Load Library

```lua
local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn"
})
```

### Run Full Example (`main_example.lua`)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main_example.lua"))()
```

---

## Repository Structure

```text
Nocturn-UI/
├── main.lua
├── main_example.lua
├── core/
│   ├── Environment.lua
│   ├── Theme.lua
│   ├── Icons.lua
│   ├── Utilities.lua
│   ├── Cleanup.lua
│   ├── ShortcutController.lua
│   └── Notify.lua
├── ui/
│   ├── BaseUI.lua
│   ├── Navigator.lua
│   └── Library.lua
├── components/
│   └── Components.lua
├── LICENCE
└── README.md
```

---

## API Reference

### Library & Window

| Method | Description |
| :--- | :--- |
| `Nocturn:CreateWindow(config)` / `Nocturn.new(config)` | Creates and opens a new window (`{ Title = "Nocturn" }`). |
| `Nocturn:Notify(config)` / `Window:Notify(config)` | Displays a toast notification (accepts a config table or title string). |
| `Nocturn:SetNotify(arg)` / `Window:SetNotify(arg)` | Sets a custom handler function, external notify library, default options table, or resets with `nil`. |
| `Nocturn.NotifyModule.Clear()` | Immediately closes and clears all active notifications. |
| `Nocturn.Icons.Get(name)` / `Nocturn.Icons.Resolve(name)` | Resolves a Lucide icon name, alias, or numeric/asset ID to `rbxassetid://...`. |
| `Window:CreateTab(tabName, tabIcon?)` | Registers a new navigation tab on the Home screen. |
| `Window:CreateCustom(opt)` | Adds a custom block directly to the Home screen. |
| `Window:SetVisible(visible)` | Shows or hides the window with slide animation. |
| `Window:Navigate(name)` | Navigates to `"Home"` or a registered tab name. |
| `Window:Back()` / `Window:Forward()` | Moves backward or forward through navigation history. |
| `Window:Destroy()` | Destroys the GUI, disconnects all connections, and cancels active tweens. |

### Tab & Section

- `Tab:CreateSection(sectionName)` creates a titled card section inside a tab.
- Every `Section` (and `Tab` directly as a shorthand) exposes all 12 component constructors:

| Constructor | Returns |
| :--- | :--- |
| `CreateToggle(opt)` | `{ Set(bool), Get(), SetVisible(bool) }` |
| `CreateButton(opt)` | `{ Button, SetVisible(bool) }` |
| `CreateInput(opt)` | `{ Set(str), Get(), SetVisible(bool) }` |
| `CreateSlider(opt)` | `{ Set(num), Get(), SetVisible(bool) }` |
| `CreateCheckbox(opt)` | `{ Set(bool), Get(), SetVisible(bool) }` |
| `CreateDropdown(opt)` | `{ Set(str), Get(), Refresh(options), SetVisible(bool) }` |
| `CreateMultiDropdown(opt)` | `{ Set(table), Get(), Refresh(options), SetVisible(bool) }` |
| `CreateList(opt)` | `{ SetItems(items), GetSelected(), SetVisible(bool) }` |
| `CreateCustom(opt)` | `{ Container, Row, CreateTextLabel(cfg), CreateIcon(cfg), SetVisible(bool) }` |
| `CreateDivider(opt?)` | `{ Row, SetVisible(bool) }` |
| `CreateHeader(opt)` | `{ Row, Label, SetVisible(bool) }` |
| `CreateParagraph(opt)` | `{ Row, TitleLabel, BodyLabel, SetVisible(bool) }` |

---

## Component Usage Guide

### 1. Window, Tab & Section Setup

```lua
local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({ Title = "My Script" })
local MainTab = Window:CreateTab("Main", "component")
local General = MainTab:CreateSection("General")
```

### 2. Header, Paragraph & Divider

```lua
General:CreateHeader({
	Name = "Section Header",
	Text = "Configuration",
	TextColor3 = Color3.fromRGB(165, 165, 170),
	TextSize = 11,
	Visible = true,
})

General:CreateParagraph({
	Name = "Info Block",
	Title = "About",
	Text = "Multi-line paragraph text automatically wraps and resizes inside the card.",
	TextWrapped = true,
	Visible = true,
})

General:CreateDivider({ Visible = true })
```

### 3. Toggle, Checkbox & Button

```lua
local AutoFarm = General:CreateToggle({
	Name = "Auto Farm",
	Description = "Enable or disable automatic farming",
	Default = false,
	Visible = true,
	Callback = function(state)
		Window:Notify({
			Title = "Auto Farm",
			Desc = "State: " .. tostring(state),
			Type = state and "Success" or "Info",
			Duration = 3,
		})
	end,
})

local SafeMode = General:CreateCheckbox({
	Name = "Safe Mode",
	Description = "Circular checkbox toggle",
	Default = true,
	Visible = true,
	Callback = function(state)
		print("Safe Mode:", state)
	end,
})

General:CreateButton({
	Name = "Reset Defaults",
	Description = "Calls :Set() on Toggle and Checkbox",
	Visible = true,
	Callback = function()
		AutoFarm:Set(false)
		SafeMode:Set(true)
	end,
})
```

### 4. Slider & Input

```lua
local SpeedSlider = General:CreateSlider({
	Name = "Walk Speed",
	Description = "Adjust movement speed",
	Min = 16,
	Max = 100,
	Default = 24,
	Increment = 1,
	Visible = true,
	Callback = function(value)
		print("Speed:", value)
	end,
})

local PrecisionSlider = General:CreateSlider({
	Name = "Multiplier",
	Description = "Supports decimal increments",
	Min = 0.5,
	Max = 5.0,
	Default = 1.5,
	Increment = 0.25,
	Visible = true,
	Callback = function(value)
		print("Multiplier:", value)
	end,
})

local KeyInput = General:CreateInput({
	Name = "Config Name",
	Description = "Submits on Enter or focus loss",
	Placeholder = "Enter name...",
	Default = "Default",
	Visible = true,
	Callback = function(value, enterPressed)
		print("Input:", value, "Enter:", enterPressed)
	end,
})
```

### 5. Dropdown, MultiDropdown & List

```lua
local ModeDropdown = General:CreateDropdown({
	Name = "Mode",
	Description = "Single-select with built-in search",
	Options = { "Standard", "Fast", "Stealth", "Turbo" },
	Default = "Standard",
	Visible = true,
	Callback = function(value)
		print("Selected mode:", value)
	end,
})

local ModulesDropdown = General:CreateMultiDropdown({
	Name = "Active Modules",
	Description = "Multi-select with built-in search",
	Options = { "Player", "Visual", "Utility", "World" },
	Default = { "Player", "Visual" },
	Visible = true,
	Callback = function(values)
		print("Selected:", table.concat(values, ", "))
	end,
})

local PresetList = General:CreateList({
	Name = "Preset List",
	Items = { "Alpha", "Beta", "Gamma", "Delta", "Epsilon" },
	Default = "Alpha",
	Searchable = true,
	Height = 140,
	Visible = true,
	Callback = function(selected)
		print("List picked:", selected)
	end,
})
```

### 6. Custom Block (`CreateCustom`)

Combine declarative `Children` (`TextLabel`, `Icon`) with imperative Roblox instances inside `Build(container)` or helper methods (`CreateTextLabel`, `CreateIcon`):

```lua
local CustomBlock = General:CreateCustom({
	Name = "Status Card",
	Height = 86,
	Visible = true,
	Children = {
		{
			Type = "Icon",
			Icon = "globe",
			Position = UDim2.fromOffset(14, 12),
			Size = UDim2.fromOffset(16, 16),
			ImageColor3 = Color3.fromRGB(158, 198, 255),
		},
		{
			Type = "TextLabel",
			Text = "Custom UI Block",
			Position = UDim2.fromOffset(38, 12),
			Size = UDim2.fromOffset(220, 16),
			Font = "Medium",
		},
	},
	Build = function(container)
		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1, -28, 0, 22)
		bar.Position = UDim2.fromOffset(14, 48)
		bar.BackgroundColor3 = Color3.fromRGB(24, 24, 24)
		bar.BorderSizePixel = 0
		bar.Parent = container

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 5)
		corner.Parent = bar
	end,
})

CustomBlock:CreateTextLabel({
	Text = "v1.0",
	Position = UDim2.new(1, -56, 0, 12),
	Size = UDim2.fromOffset(42, 16),
	TextXAlignment = Enum.TextXAlignment.Right,
})
```

---

## Notifications (`Notify` & `SetNotify`)

### Sending Notifications

```lua
Window:Notify({
	Title = "Success",
	Desc = "Settings saved cleanly.",
	Type = "Success", -- "Info" | "Success" | "Warn" | "Error"
	Duration = 4,
	Icon = "check", -- Optional Lucide name or "rbxassetid://..."
})

Nocturn:Notify("Quick shorthand notification")
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Notification Title"` | Notification heading text. |
| `Desc` / `Description` | `string` | `"Notification Description"` | Notification body message. |
| `Type` | `string` | `"Info"` | Preset style: `"Info"`, `"Success"`, `"Warn"`, or `"Error"`. |
| `Duration` | `number` | `5` | Auto-dismiss duration in seconds. |
| `Icon` | `string \| number?` | Preset icon | Lucide icon name, `rbxassetid://...`, or numeric asset ID. |
| `Color` | `Color3?` | Preset color | Custom accent color for bar, title gradient, and icon. |
| `Parent` | `Instance?` | `Environment.ResolveHost()` | Custom GUI parent container. |

### Routing & Clearing (`SetNotify`)

```lua
-- Route to a custom callback
Window:SetNotify(function(config)
	print(config.Title, config.Desc, config.Type)
end)

-- Route to an external notification library
Window:SetNotify(MyExternalNotifyLib)

-- Update default notification options
Nocturn:SetNotify({ Duration = 3, Type = "Success" })

-- Restore built-in Nocturn notifications
Window:SetNotify(nil)

-- Clear all active notifications
if Nocturn.NotifyModule then
	Nocturn.NotifyModule.Clear()
end
```

---

## Icon Resolver

`core/Icons.lua` registers **1,731 Lucide icons** merged with built-in Nocturn aliases (`click`, `minimal`, `maximize`, `clear`, `chevronLeft`, etc.), supporting kebab-case, camelCase, numeric IDs, and `rbxassetid://...` URIs:

```lua
Nocturn.Icons.Get("chevron-left")
Nocturn.Icons.Get("chevronLeft")
Nocturn.Icons.Get("mouse-pointer-click")
Nocturn.Icons.Get("rbxassetid://110027788875080")
```

Unrecognized icon values automatically fall back to `component` (`rbxassetid://110027788875080`).

---

## Shortcuts

- **Desktop**: Press `RightShift` to show or hide the main window.
- **Touch / Mobile**: Double-tap outside the window to hide, or double-tap anywhere to reopen.

---

## License

Licensed under the [MIT License](./LICENCE).

Copyright (c) 2026 Nocturn
