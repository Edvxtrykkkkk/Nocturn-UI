# Nocturn UI

![Nocturn UI Preview](PREVIEW_IMAGE_URL)

![Lua](https://img.shields.io/badge/Language-Lua%20%2F%20Luau-blue.svg)
![Roblox](https://img.shields.io/badge/Platform-Roblox-black.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

Nocturn UI is a dark-themed modular UI library for Roblox featuring smooth page navigation, real-time search filtering, keyboard/touch shortcut controls, automatic instance cleanup, a connected notification pipeline (`Notify` / `SetNotify`), and 12 interactive components.

- **`main.lua`** — Main entry point that loads all modules in order via `game:HttpGet` + `loadstring` and returns `Context.Library`.
- **`example.lua`** — Complete usage example demonstrating every component, custom UI block, navigation, and notification flow.

---

## Quick Start

### Load Library

```lua
local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn"
})
```

### Run Full Example (`example.lua`)

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/example.lua"))()
```

---

## Repository Structure

```text
Nocturn-UI/
├── main.lua
├── example.lua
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

### Module Overview

- **`core/`** — Environment & service resolution (`Environment.lua`), hex color & typography tokens (`Theme.lua`), 1,731 Lucide icon mappings (`Icons.lua`), instance/tween helpers (`Utilities.lua`), previous-instance cleanup (`Cleanup.lua`), `RightShift` / touch gesture visibility controller (`ShortcutController.lua`), and toast notifications (`Notify.lua`).
- **`ui/`** — Base ScreenGui & window layout (`BaseUI.lua`), slide page transitions with history stack (`Navigator.lua`), and the `Window` / `Tab` / `Section` API (`Library.lua`).
- **`components/`** — All 12 interactive UI components registered with layout, search, visibility, corner rounding, and cleanup (`Components.lua`).

---

## Typography

Nocturn UI uses Roblox `BuilderSans` fonts consistently across windows, components, and notifications:

- **`Enum.Font.BuilderSansMedium`** — Titles, primary labels, buttons, inputs, headers, and emphasized elements.
- **`Enum.Font.BuilderSans`** — Body text, descriptions, placeholders, and secondary text.

---

## API Reference

### Library & Window

| Method | Description |
| :--- | :--- |
| `Nocturn:CreateWindow(config)` / `Nocturn.new(config)` | Creates and opens a new window (`{ Title = "Nocturn" }`). |
| `Nocturn:Notify(config)` / `Window:Notify(config)` | Displays a toast notification (accepts a config table or title string). |
| `Nocturn:SetNotify(arg)` / `Window:SetNotify(arg)` | Sets a custom handler function, external notify library, default options table, or resets with `nil`. |
| `Nocturn.NotifyModule.Clear()` | Closes and clears all active notifications. |
| `Nocturn.Icons.Get(name)` / `Nocturn.Icons.Resolve(name)` | Resolves a Lucide icon name, alias, numeric asset ID, or `rbxassetid://...` string. |
| `Window:CreateTab(tabName, tabIcon?)` | Registers a new navigation tab on the Home screen. |
| `Window:CreateCustom(opt)` | Adds a custom component block directly to the Home screen. |
| `Window:SetVisible(visible)` | Shows or hides the window with animation. |
| `Window:SetHintVisible(visible)` | Reserved hint visibility hook. |
| `Window:Navigate(name)` | Navigates to `"Home"` or a registered tab name. |
| `Window:Back()` / `Window:Forward()` | Navigates backward or forward through history. |
| `Window:Destroy()` | Destroys the GUI, disconnects all listeners, and cancels active tweens. |

### Tab & Section

- `Tab:CreateSection(sectionName)` creates a titled card section inside a tab.
- Every `Section` (and `Tab` directly as a shorthand) exposes all 12 component constructors:

| Component | Key Options | Methods |
| :--- | :--- | :--- |
| **Toggle** | `Name`, `Description`, `Default`, `Visible`, `Callback(state)` | `:Set(bool)`, `:Get()`, `:SetVisible(bool)` |
| **Button** | `Name`, `Description`, `Visible`, `Callback()` | `:SetVisible(bool)` |
| **Input** | `Name`, `Description`, `Placeholder`, `Default`, `Visible`, `Callback(value, enterPressed)` | `:Set(str)`, `:Get()`, `:SetVisible(bool)` |
| **Slider** | `Name`, `Description`, `Min`, `Max`, `Default`, `Increment`, `Visible`, `Callback(value)` | `:Set(num)`, `:Get()`, `:SetVisible(bool)` |
| **Checkbox** | `Name`, `Description`, `Default`, `Visible`, `Callback(state)` | `:Set(bool)`, `:Get()`, `:SetVisible(bool)` |
| **Dropdown** | `Name`, `Description`, `Options`, `Default`, `Visible`, `Callback(value)` | `:Set(str)`, `:Get()`, `:Refresh(options)`, `:SetVisible(bool)` |
| **MultiDropdown** | `Name`, `Description`, `Options`, `Default`, `Visible`, `Callback(values)` | `:Set(table)`, `:Get()`, `:Refresh(options)`, `:SetVisible(bool)` |
| **List** | `Name`, `Items`, `Default`, `Searchable`, `Height`, `Visible`, `Callback(value)` | `:SetItems(items)`, `:GetSelected()`, `:SetVisible(bool)` |
| **Custom** | `Name`, `Height`, `Visible`, `Children`, `Build(container)` | `:CreateTextLabel(cfg)`, `:CreateIcon(cfg)`, `:SetVisible(bool)` |
| **Divider** | `Name`, `Visible` | `:SetVisible(bool)` |
| **Header** | `Name`, `Text`, `TextColor3`, `TextSize`, `Visible` | `:SetVisible(bool)` |
| **Paragraph** | `Name`, `Title`, `Text`, `TextWrapped`, `TextSize`, `TextColor3`, `Height`, `Visible` | `:SetVisible(bool)` |

---

## Component Usage Guide

### 1. Window, Tab & Section Setup

```lua
local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn Example",
})

local ControlsTab = Window:CreateTab("Controls", "sliders-horizontal")
local General = ControlsTab:CreateSection("General")
```

### 2. Header, Paragraph & Divider

```lua
General:CreateHeader({
	Name = "Controls Header",
	Text = "Interactive Component Suite",
	TextColor3 = Color3.fromHex("#A5A5AA"),
	TextSize = 11,
	Visible = true,
})

General:CreateParagraph({
	Name = "Controls Overview",
	Title = "Component Guide",
	Text = "Use the search bar below to filter items in real time.",
	TextWrapped = true,
	Visible = true,
})

General:CreateDivider({
	Name = "Intro Divider",
	Visible = true,
})
```

### 3. Toggle, Checkbox & Button

```lua
local featureToggle = General:CreateToggle({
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

local autoSaveCheckbox = General:CreateCheckbox({
	Name = "Auto-Save Configuration",
	Description = "Circular checkbox selection state",
	Default = true,
	Visible = true,
	Callback = function(state)
		print("Auto-Save:", state)
	end,
})

General:CreateButton({
	Name = "Reset Controls",
	Description = "Updates controls via :Set()",
	Visible = true,
	Callback = function()
		featureToggle:Set(false)
		autoSaveCheckbox:Set(true)
	end,
})
```

### 4. Slider & Input

```lua
local speedSlider = General:CreateSlider({
	Name = "Walk Speed",
	Description = "Integer slider (16 - 100)",
	Min = 16,
	Max = 100,
	Default = 24,
	Increment = 1,
	Visible = true,
	Callback = function(value)
		print("Walk Speed:", value)
	end,
})

local profileInput = General:CreateInput({
	Name = "Profile Name",
	Description = "Press Enter or unfocus to submit",
	Placeholder = "Enter profile name...",
	Default = "Default",
	Visible = true,
	Callback = function(value, enterPressed)
		print("Profile:", value, "Enter:", enterPressed)
	end,
})
```

### 5. Dropdown, MultiDropdown & List

```lua
local modeDropdown = General:CreateDropdown({
	Name = "Execution Mode",
	Description = "Single-select dropdown with search",
	Options = { "Standard", "Fast", "Stealth", "Turbo" },
	Default = "Standard",
	Visible = true,
	Callback = function(selected)
		print("Mode:", selected)
	end,
})

local moduleMultiDropdown = General:CreateMultiDropdown({
	Name = "Active Modules",
	Description = "Multi-select dropdown with live search",
	Options = { "Player", "Visual", "ESP", "Utility" },
	Default = { "Player", "Visual" },
	Visible = true,
	Callback = function(values)
		print("Selected:", table.concat(values, ", "))
	end,
})

local targetList = General:CreateList({
	Name = "Target Preset",
	Items = { "Alpha", "Beta", "Gamma", "Delta" },
	Default = "Alpha",
	Searchable = true,
	Height = 148,
	Visible = true,
	Callback = function(item)
		print("Picked:", item)
	end,
})
```

### 6. Custom Block (`CreateCustom`)

Combine declarative `Children` (`TextLabel`, `Icon`) with imperative Roblox instances inside `Build(container)` or helper methods (`CreateTextLabel`, `CreateIcon`):

```lua
local customBlock = General:CreateCustom({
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
	},
	Build = function(container)
		local badge = Instance.new("Frame")
		badge.Size = UDim2.new(1, -28, 0, 22)
		badge.Position = UDim2.fromOffset(14, 54)
		badge.BackgroundColor3 = Color3.fromHex("#181818")
		badge.BorderSizePixel = 0
		badge.Parent = container

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 5)
		corner.Parent = badge
	end,
})

customBlock:CreateTextLabel({
	Text = "v1.0",
	Position = UDim2.new(1, -56, 0, 12),
	Size = UDim2.fromOffset(42, 16),
	Font = Enum.Font.BuilderSansMedium,
	TextXAlignment = Enum.TextXAlignment.Right,
})
```

---

## Notifications (`Notify` & `SetNotify`)

### Sending Notifications

```lua
Window:Notify({
	Title = "Saved Successfully",
	Desc = "All settings have been applied cleanly.",
	Type = "Success", -- "Info" | "Success" | "Warn" | "Error"
	Duration = 4,
	Icon = "check", -- Optional Lucide name, numeric ID, or "rbxassetid://..."
})

Nocturn:Notify("Quick string notification!")
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Notification Title"` | Notification heading text. |
| `Desc` / `Description` | `string` | `"Notification Description"` | Notification body message. |
| `Type` | `string` | `"Info"` | Preset style: `"Info"`, `"Success"`, `"Warn"`, or `"Error"`. |
| `Duration` | `number` | `5` | Auto-dismiss duration in seconds. |
| `Icon` | `string \| number?` | Preset icon | Lucide icon name, numeric asset ID, or `rbxassetid://...`. |
| `Color` | `Color3?` | Preset color | Custom accent color for bar, title gradient, and icon. |
| `Parent` | `Instance?` | `Environment.ResolveHost()` | Custom GUI parent container. |

### Routing & Clearing (`SetNotify`)

```lua
Window:SetNotify(function(config)
	print(config.Title, config.Desc, config.Type)
end)

Window:SetNotify(MyExternalNotifyLib)

Nocturn:SetNotify({ Duration = 3, Type = "Success" })

Window:SetNotify(nil)

if Nocturn.NotifyModule then
	Nocturn.NotifyModule.Clear()
end
```

---

## Icon Resolver

`core/Icons.lua` registers **1,731 Lucide icons** merged with built-in Nocturn aliases (`click`, `minimal`, `maximize`, `clear`, `chevronLeft`, `x`, etc.), supporting kebab-case, camelCase, numeric asset IDs, and `rbxassetid://...` strings:

```lua
Nocturn.Icons.Get("chevron-left")
Nocturn.Icons.Get("chevronLeft")
Nocturn.Icons.Get("mouse-pointer-click")
Nocturn.Icons.Get("rbxassetid://110027788875080")
```

Unrecognized icon values automatically fall back to `component` (`rbxassetid://110027788875080`).

---

## Shortcuts

- **Desktop**: Press `RightShift` to show or hide the window.
- **Touch / Mobile**: Double-tap outside the window to hide, or double-tap anywhere to reopen.

---

## Credits

- Create UI Nocturn
- Lucide Icons
- NoyaUI Notify

---

## License

Licensed under the [MIT License](./LICENCE).

Copyright (c) 2026 Nocturn
