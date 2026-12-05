# Nocturn UI

![Lua](https://img.shields.io/badge/Language-Lua%20%2F%20Luau-blue.svg)
![Roblox](https://img.shields.io/badge/Platform-Roblox-black.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

Nocturn UI is a sleek, dark-themed modular UI library for Roblox featuring smooth page navigation, real-time search filtering, keyboard/touch shortcut controls, automatic cleanup, a connected notification system (`Notify` / `SetNotify`), and a rich set of interactive components.

---

## Loading from GitHub

```lua
local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn"
})
```

---

## Repository Structure

```text
Nocturn-UI/
├── main.lua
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

## Basic Usage

```lua
local Nocturn = loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/main.lua"))()

local Window = Nocturn:CreateWindow({
	Title = "Nocturn Example"
})

local MainTab = Window:CreateTab("Main", "component")
local MainSection = MainTab:CreateSection("General")

MainSection:CreateToggle({
	Name = "Enable Feature",
	Description = "Enable or disable feature",
	Default = false,
	Visible = true,
	Callback = function(state)
		Window:Notify({
			Title = "Feature Updated",
			Desc = "Enabled: " .. tostring(state),
			Type = state and "Success" or "Info",
			Duration = 3
		})
	end
})
```

---

## Window & Library API

- `Nocturn:CreateWindow(config)` / `Nocturn.new(config)` — Creates and displays a new window (`{ Title = "Nocturn" }`).
- `Nocturn:Notify(config)` / `Window:Notify(config)` — Displays a toast notification (accepts a config table or title string).
- `Nocturn:SetNotify(handlerOrConfig)` / `Window:SetNotify(handlerOrConfig)` — Connects a custom notification handler, external notify library, default options table, or resets with `nil`.
- `Window:CreateTab(tabName, tabIcon?)` — Registers a new navigation tab on the home card using an icon name or `rbxassetid://...` string.
- `Window:CreateCustom(opt)` — Adds a custom component block directly to the Home screen.
- `Window:SetVisible(visible)` — Shows or hides the window with animation.
- `Window:SetHintVisible(visible)` — Reserved hint visibility hook.
- `Window:Navigate(name)` — Navigates to `"Home"` or a registered tab name.
- `Window:Back()` — Navigates back in history.
- `Window:Forward()` — Navigates forward in history.
- `Window:Destroy()` — Destroys the GUI, disconnects all listeners, and cancels active tweens.

---

## Notifications (`core/Notify.lua` & `SetNotify`)

Nocturn UI includes `core/Notify.lua`, integrated directly into `Nocturn` (`Library`) and every `Window` instance so components, tabs, and external scripts share one connected notification pipeline.

### Sending Notifications

```lua
-- Via Window
Window:Notify({
	Title = "Nocturn Info",
	Desc = "Connected SetNotify & Notify notification",
	Type = "Info", -- "Info" | "Success" | "Warn" | "Error"
	Duration = 4
})

-- Via Library
Nocturn:Notify({
	Title = "Saved",
	Description = "Settings updated cleanly",
	Type = "Success",
	Icon = "check", -- Optional Lucide icon name or "rbxassetid://..."
	Duration = 3
})

-- Shorthand string
Window:Notify("Quick notification")
```

| Option | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `Title` | `string` | `"Notification Title"` | Notification heading text. |
| `Desc` / `Description` | `string` | `"Notification Description"` | Notification body message. |
| `Type` | `string` | `"Info"` | Preset style: `"Info"`, `"Success"`, `"Warn"`, or `"Error"`. |
| `Duration` | `number` | `5` | Auto-dismiss duration in seconds. |
| `Icon` | `string?` | Preset icon | Lucide icon name (via `core/Icons.lua`) or `rbxassetid://...`. |
| `Color` | `Color3?` | Preset color | Custom accent `Color3` for bar, title gradient, and icon. |
| `Parent` | `Instance?` | `Environment.ResolveHost()` | Custom GUI parent container. |

### Connecting External Libraries or Custom Handlers (`SetNotify`)

Use `Window:SetNotify(...)` or `Nocturn:SetNotify(...)` to route all `Notify` calls through your own callback or external notification library, update defaults, or restore the built-in renderer:

```lua
-- 1. Custom callback handler
Window:SetNotify(function(config)
	print(config.Title, config.Desc, config.Type)
end)

-- 2. External notification library (exposing :Notify and SetNotify, or Handler)
Window:SetNotify(MyExternalNotifyLib)
-- or:
Nocturn:SetNotify({
	Handler = function(config)
		MyExternalNotifyLib:Send(config)
	end
})

-- 3. Update default notification options
Nocturn:SetNotify({
	Duration = 3,
	Type = "Success"
})

-- 4. Reset back to built-in Nocturn notification UI
Window:SetNotify(nil)

-- Clear all active notifications
if Nocturn.NotifyModule then
	Nocturn.NotifyModule.Clear()
end
```

---

## Tab API

- `Tab:CreateSection(sectionName)` — Creates a titled section card inside the tab.
- Direct component shorthand methods on `Tab` (attached to a default section):
  - `Tab:CreateToggle(opt)`
  - `Tab:CreateButton(opt)`
  - `Tab:CreateInput(opt)`
  - `Tab:CreateSlider(opt)`
  - `Tab:CreateCheckbox(opt)`
  - `Tab:CreateDropdown(opt)`
  - `Tab:CreateCustom(opt)`
  - `Tab:CreateDivider(opt)`
  - `Tab:CreateHeader(opt)`
  - `Tab:CreateParagraph(opt)`
  - `Tab:CreateMultiDropdown(opt)`
  - `Tab:CreateList(opt)`

---

## Section API

Every section returned by `Tab:CreateSection(sectionName)` exposes all component constructors:

- `Section:CreateToggle(opt)`
- `Section:CreateButton(opt)`
- `Section:CreateInput(opt)`
- `Section:CreateSlider(opt)`
- `Section:CreateCheckbox(opt)`
- `Section:CreateDropdown(opt)`
- `Section:CreateCustom(opt)`
- `Section:CreateDivider(opt)`
- `Section:CreateHeader(opt)`
- `Section:CreateParagraph(opt)`
- `Section:CreateMultiDropdown(opt)`
- `Section:CreateList(opt)`

---

## Available Components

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

## Custom Block (`CreateCustom`)

`CreateCustom` lets you combine declarative `Children` (`TextLabel` and `Icon`) with imperative Roblox Instances inside `Build(container)`:

```lua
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
```

You can also pass a direct asset ID (`Icon = "rbxassetid://110027788875080"`) or call `customObj:CreateTextLabel(cfg)` / `customObj:CreateIcon(cfg)`.

---

## Icon Resolver

`core/Icons.lua` registers **1,731 Lucide icons** merged with all built-in Nocturn icon aliases (`Context.Icons.Get(value)` / `Context.Icons.Resolve(value)` and `Nocturn.Icons`), supporting both naming styles and direct Roblox asset IDs:

- **By Lucide asset name:** `Context.Icons.Get("chevron-left")`, `Context.Icons.Get("chevronLeft")`, `Context.Icons.Get("mouse-pointer-click")`, `Context.Icons.Get("click")`
- **By direct asset ID:** `Context.Icons.Get("rbxassetid://110027788875080")`
- **Fallback:** Any unrecognized value automatically falls back to `component` (`"rbxassetid://110027788875080"`).

---

## Shortcuts

- Press `RightShift` (or double-tap outside the window on touch devices) to toggle visibility.
- Mobile support `dooble-tap finger` open mainframe and close

---

## License

This project is licensed under the [MIT License](./LICENCE).

Copyright (c) 2026 Nocturn
