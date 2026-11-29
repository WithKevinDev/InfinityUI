# Infinity Hub

A script hub for Roblox with a glass-style interface. The interface is built with the **LiquidGlass** UI library (see [Credits](#credits)). This page shows how to run the hub and how to build your own tabs, toggles, sliders and more with it.

---

## Contents

- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Tutorial](#tutorial)
  - [1. Create a window](#1-create-a-window)
  - [2. Add tabs and sections](#2-add-tabs-and-sections)
  - [3. Add controls](#3-add-controls)
  - [4. Read and change values](#4-read-and-change-values)
  - [5. Notifications and dialogs](#5-notifications-and-dialogs)
  - [6. Tab bar layout](#6-tab-bar-layout)
  - [7. Themes, accent and size](#7-themes-accent-and-size)
  - [8. Save and load configs](#8-save-and-load-configs)
  - [9. Settings tab](#9-settings-tab)
- [Full example](#full-example)
- [Controls and hotkeys](#controls-and-hotkeys)
- [Troubleshooting](#troubleshooting)
- [Credits](#credits)

---

## Requirements

Your executor needs `writefile`, `isfile` and `getcustomasset`. Most current executors have them.

- Without file access the interface still works, but it shows plain outlines instead of glass textures and plays no sounds.
- The 3D intro needs `EditableMesh`. Without it, a 2D intro plays. You can turn the intro off completely, see below.

---

## Quick start

Copy this into your executor and run it:

```lua
getgenv().LiquidGlassSkipIntro = true -- no intro, set this BEFORE loading the library

local LiquidGlass = loadstring(game:HttpGet("https://raw.githubusercontent.com/fischgesichtert/LiquidGlass/main/dist/LiquidGlass.lua"))()

local Window = LiquidGlass:CreateWindow({
	Title = "Infinity Hub",
	Subtitle = "v1.0",
	Icon = "bolt",
})

local Main = Window:AddTab({ Title = "Main", Icon = "home" })
local Player = Main:AddSection("Player")

Player:AddToggle({ Title = "Infinite jump", Flag = "infJump", Callback = function(on)
	print("infinite jump", on)
end })

Player:AddSlider({ Title = "Walk speed", Min = 16, Max = 200, Default = 16, Callback = function(v)
	local char = game.Players.LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v end
end })

Player:AddButton({ Title = "Reset character", Style = "Primary", Callback = function()
	local char = game.Players.LocalPlayer.Character
	if char then char:BreakJoints() end
end })

Window:AddSettingsTab()

LiquidGlass:Notify({ Title = "Loaded", Content = "Press Right Ctrl to hide the window.", Type = "Success" })
```

Press **Right Ctrl** to hide or show the window.

### Turning the intro off

The library plays a short 3D intro before the first window. To skip it, put this line **above** the `loadstring`:

```lua
getgenv().LiquidGlassSkipIntro = true
```

If the intro is on, players can also skip it with a click, Space or Enter.

---

## Tutorial

### 1. Create a window

```lua
local Window = LiquidGlass:CreateWindow({
	Title = "Infinity Hub",
	Subtitle = "v1.0",
	Icon = "bolt",
	Size = Vector2.new(720, 500),
	ToggleKey = Enum.KeyCode.RightControl,
})
```

| Option | What it does |
| --- | --- |
| `Title`, `Subtitle` | Text in the window header. |
| `Icon` | An icon name, an asset id, a thumbnail or a web URL. |
| `Size` | Window size. It is clamped to the screen. |
| `ToggleKey` | Key that hides and shows the window. |
| `Navigation` | `"Sidebar"` (default) or `"TabBar"`. |
| `Theme` | `"Dark"` or `"Light"`. |
| `Accent` | A `Color3` or a hex string like `"#FF2D55"`. |
| `Density` | `"Compact"`, `"Regular"` or `"Large"`. |
| `Scale` | Scale of the whole interface (0.4 to 2). |
| `ConfirmClose` | `true`: the close button asks Hide or Unload. `false`: unloads immediately. |

You can drag the window by its header, resize it from the edges, and minimize it into a small glass pill.

### 2. Add tabs and sections

```lua
local Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye" })
local ESP = Visuals:AddSection("ESP")
```

A tab holds sections, and a section is a card that holds controls. If you add a control to a tab directly, it goes into the most recent section.

### 3. Add controls

Every control takes `Title`, `Description`, `Icon`, `Flag` and `Callback`.

**Toggle**

```lua
ESP:AddToggle({ Title = "Boxes", Default = false, Flag = "espBoxes", Callback = function(on) end })
```

**Slider**

```lua
ESP:AddSlider({ Title = "Distance", Min = 100, Max = 2000, Default = 500, Suffix = " studs", Callback = function(v) end })
```

**Dropdown** (single, multi and searchable)

```lua
ESP:AddDropdown({ Title = "Target", Options = { "Players", "NPCs", "Bosses" }, Default = "Players", Flag = "target" })
ESP:AddDropdown({ Title = "Show", Options = { "Name", "Health", "Distance" }, Multi = true, Default = { "Name" } })
```

**Input**

```lua
ESP:AddInput({ Title = "Label", Placeholder = "Type here", Callback = function(text) end })
```

**Keybind**

```lua
ESP:AddKeybind({ Title = "Toggle ESP", Default = Enum.KeyCode.F, Mode = "Toggle", Callback = function(state) end })
```

Modes: `"Toggle"`, `"Hold"` and `"Always"`. Click the row and press a key to rebind. Escape cancels, Backspace clears.

**Color picker**

```lua
ESP:AddColorPicker({ Title = "Color", Default = Color3.fromRGB(255, 45, 85), Callback = function(color) end })
```

Add `Transparency = 0.3` to get an alpha bar.

**Button**

```lua
ESP:AddButton({ Title = "Refresh", Icon = "refresh", Callback = function() end })
ESP:AddButton({ Title = "Go", Style = "Primary" }) -- glass capsule instead of a list row
ESP:AddButtons({
	{ Title = "Save", Style = "Primary", Callback = save },
	{ Title = "Load", Callback = load },
}) -- a row of capsules
```

**Other elements**

```lua
ESP:AddSegmented({ Title = "Mode", Options = { "Legit", "Rage" }, Default = "Legit" })
ESP:AddStepper({ Title = "Amount", Min = 1, Max = 10, Default = 3 })
ESP:AddProgress({ Title = "Download", Default = 0.4 })
ESP:AddLabel("Plain text")
ESP:AddParagraph({ Title = "About", Content = "Longer text that wraps." })
ESP:AddCode({ Title = "Join script", Code = "print('hello')" })
ESP:AddImage({ Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=512&h=512", Height = 150 })
ESP:AddDivider()
ESP:AddSpacer(16)
```

### 4. Read and change values

Give a control a `Flag` and you can reach it from anywhere:

```lua
local boxes = LiquidGlass.Options["espBoxes"]
print(boxes.Value)       -- current value
boxes:Set(true)          -- change it
boxes:Set(true, true)    -- change it without running the callback
boxes:OnChanged(function(v) print("changed", v) end)
```

Every control also has `:SetTitle()`, `:SetDescription()`, `:SetVisible()`, `:SetDisabled()` and `:Destroy()`.

A dropdown's `.Value` is the selected option, or a list when `Multi = true`.

### 5. Notifications and dialogs

```lua
LiquidGlass:Notify({
	Title = "Saved",
	Content = "Your config was saved.",
	Type = "Success",   -- Info | Success | Warning | Error
	Duration = 5,       -- 0 keeps it open until dismissed
})
```

```lua
Window:Dialog({
	Title = "Reset everything?",
	Content = "This cannot be undone.",
	Icon = "warning",
	IconColor = "Danger",
	Buttons = {
		{ Title = "Cancel", Style = "Cancel" },
		{ Title = "Reset", Style = "Destructive", Callback = function() end },
	},
})
```

Choose where notifications appear with `LiquidGlass.NotifyPosition = "TopRight"` (`TopRight`, `TopLeft`, `TopCenter`, `BottomRight`, `BottomLeft`).

### 6. Tab bar layout

Use an iOS-style tab bar instead of the sidebar:

```lua
local Window = LiquidGlass:CreateWindow({
	Title = "Infinity Hub",
	Navigation = "TabBar",
	TabBar = { Position = "Bottom", Floating = true }, -- Bottom | Left | Top | Right
})
```

Pin it to the edge of the screen like a dock. Tapping a tab opens the window next to it:

```lua
TabBar = { Screen = true, Position = "Left", Align = "Bottom" }
```

Use `Locked = true` to stop players from moving the bar.

### 7. Themes, accent and size

```lua
LiquidGlass:SetTheme("Light")                       -- "Dark" | "Light"
LiquidGlass:SetAccent(Color3.fromRGB(255, 45, 85))  -- or "#FF2D55"
LiquidGlass:SetScale(1.2)
LiquidGlass:SetDensity("Compact")                   -- call before creating windows
```

### 8. Save and load configs

Every control with a `Flag` is saved automatically into the config.

```lua
LiquidGlass:SetConfigFolder("InfinityHub")
LiquidGlass:SaveConfig("legit")
LiquidGlass:LoadConfig("legit")
LiquidGlass:SetAutoload("legit")
LiquidGlass:LoadAutoload()
```

Add `NoSave = true` to a control to keep it out of configs.

### 9. Settings tab

```lua
Window:AddSettingsTab()
```

This adds a ready-made page with theme, accent, blur, scale, sounds, the show/hide key, notification position, config management and unloading.

---

## Full example

```lua
getgenv().LiquidGlassSkipIntro = true

local LiquidGlass = loadstring(game:HttpGet("https://raw.githubusercontent.com/fischgesichtert/LiquidGlass/main/dist/LiquidGlass.lua"))()
LiquidGlass:SetConfigFolder("InfinityHub")

local Window = LiquidGlass:CreateWindow({
	Title = "Infinity Hub",
	Subtitle = "v1.0",
	Icon = "bolt",
	Accent = "#5E5CE6",
})

-- Player
local Player = Window:AddTab({ Title = "Player", Icon = "user" })
local Move = Player:AddSection("Movement")

Move:AddSlider({ Title = "Walk speed", Min = 16, Max = 200, Default = 16, Flag = "speed", Callback = function(v)
	local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v end
end })

local jumpConn
Move:AddToggle({ Title = "Infinite jump", Flag = "infJump", Callback = function(on)
	if jumpConn then jumpConn:Disconnect() jumpConn = nil end
	if on then
		jumpConn = game:GetService("UserInputService").JumpRequest:Connect(function()
			local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
	end
end })

-- Visuals
local Visuals = Window:AddTab({ Title = "Visuals", Icon = "eye" })
local View = Visuals:AddSection("Camera")

View:AddSlider({ Title = "Field of view", Min = 50, Max = 110, Default = 70, Suffix = "°", Flag = "fov", Callback = function(v)
	workspace.CurrentCamera.FieldOfView = v
end })

-- Misc
local Misc = Window:AddTab({ Title = "Misc", Icon = "sliders" })
local Server = Misc:AddSection("Server")

Server:AddButton({ Title = "Rejoin", Icon = "refresh", Callback = function()
	game:GetService("TeleportService"):Teleport(game.PlaceId, game.Players.LocalPlayer)
end })

Window:AddSettingsTab()

LiquidGlass:Notify({ Title = "Infinity Hub", Content = "Loaded. Press Right Ctrl to hide.", Type = "Success" })
```

---

## Controls and hotkeys

| Action | Input |
| --- | --- |
| Show or hide the window | Right Ctrl (change with `ToggleKey` or in the settings tab) |
| Move the window | Drag the header |
| Resize | Drag an edge or the bottom-right corner |
| Minimize | Minimize button, which turns the window into a pill. Tap the pill to restore. |
| Type an exact slider value | Click the value |
| Skip the intro (if enabled) | Click, Space or Enter |

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| The intro plays | Add `getgenv().LiquidGlassSkipIntro = true` above the `loadstring`. |
| No glass look, no sounds | Your executor is missing `writefile`, `isfile` or `getcustomasset`. |
| A callback errors | It only prints a warning. It will not break the interface. |
| Ran the script twice | The second run replaces the first one completely. |
| An icon doesn't show | Use a valid icon name (`LiquidGlass.Icons` lists all 165), an asset id or a URL. Unknown names print a warning. |

---

## Credits

The interface is **LiquidGlass**, a UI library made by its original author, who is also credited by the "Entity" word in its intro. Its license applies to the library, so check it before using it in your own project. Infinity Hub only uses the library, and every script above loads the official build.

- Library: [fischgesichtert/LiquidGlass](https://github.com/fischgesichtert/LiquidGlass)
- Hub and scripts: WithKevinDev
