# Nocturn UI

![Lua](https://img.shields.io/badge/Language-Lua%20%2F%20Luau-blue.svg)
![Roblox](https://img.shields.io/badge/Platform-Roblox-black.svg)
![License](https://img.shields.io/badge/License-MIT-green.svg)

Nocturn UI is a sleek, dark-themed modular UI library for Roblox featuring smooth page navigation, real-time search filtering, keyboard/touch shortcut controls, automatic cleanup, and a rich set of interactive components.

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
│   └── ShortcutController.lua
├── ui/
│   ├── BaseUI.lua
│   ├── Navigator.lua
│   └── Library.lua
├── components/
│   └── Components.lua
├── Example.lua
└── README.md
```

### Folder Overview

- **`core/`** — Core runtime services, executor/GUI host resolution (`Environment.lua`), visual tokens (`Theme.lua`), icon asset registry and resolver (`Icons.lua`), shared instance/tween/math helpers (`Utilities.lua`), previous-instance cleanup (`Cleanup.lua`), and toggle key/gesture controls (`ShortcutController.lua`).
- **`ui/`** — Base ScreenGui/window layout construction (`BaseUI.lua`), animated page/history navigation (`Navigator.lua`), and the main `Library` / `Window` / `Tab` / `Section` API (`Library.lua`).
- **`components/`** — All interactive UI controls and layout blocks (`Components.lua`).

### File Overview

- **`main.lua`** — Main entry point that loads all modules sequentially from GitHub raw into a shared `Context` table and returns `Context.Library`.
- **`Example.lua`** — Complete usage example showing how to load Nocturn UI, create windows, tabs, sections, and all available components.
- **`README.md`** — Project documentation, API reference, and usage guides.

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
		print("Toggle state:", state)
	end
})
```

---

## Window API

- `Nocturn:CreateWindow(config)` / `Nocturn.new(config)` — Creates and displays a new window (`{ Title = "Nocturn" }`).
- `Window:CreateTab(tabName, tabIcon?)` — Registers a new navigation tab on the home card using an icon name or `rbxassetid://...` string.
- `Window:CreateCustom(opt)` — Adds a custom component block directly to the Home screen.
- `Window:SetVisible(visible)` — Shows or hides the window with animation.
- `Window:SetHintVisible(visible)` — Reserved hint visibility hook.
- `Window:Navigate(name)` — Navigates to `"Home"` or a registered tab name.
- `Window:Back()` — Navigates back in history.
- `Window:Forward()` — Navigates forward in history.
- `Window:Destroy()` — Destroys the GUI, disconnects all listeners, and cancels active tweens.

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

`core/Icons.lua` provides `Context.Icons.Get(value)` (aliased as `Context.Icons.Resolve(value)`), supporting both named icons and direct Roblox asset IDs:

- **By icon name:** `Context.Icons.Get("component")`, `Context.Icons.Get("search")`, `Context.Icons.Get("check")`
- **By direct asset ID:** `Context.Icons.Get("rbxassetid://110027788875080")`
- **Fallback:** Any unrecognized value automatically falls back to `Icon.component` (`"rbxassetid://110027788875080"`).

---

## Running `Example.lua`

1. Upload the `Nocturn-UI/` repository structure to GitHub (`Edvxtrykkkkk/Nocturn-UI`, branch `main`).
2. Execute `Example.lua` in your Roblox environment or run:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/Example.lua"))()
```

3. Press `RightShift` (or double-tap outside the window on touch devices) to toggle visibility.

---

## License

MIT License.
