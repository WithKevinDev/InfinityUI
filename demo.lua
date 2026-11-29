local LINKS = {
	{ Name = "Discord", URL = "https://discord.gg/7s8wWGmFqN", Color = Color3.fromRGB(88, 101, 242) },
	{ Name = "TikTok", URL = "https://www.tiktok.com/@infinityhubofficial", Color = Color3.fromRGB(255, 45, 85) },
}

local env = (getgenv and getgenv()) or _G
env.LiquidGlassSkipIntro = true

local LiquidGlass = loadstring(game:HttpGet("https://raw.githubusercontent.com/WithKevinDev/InfinityUI/main/dist/LiquidGlass.lua"))()

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local LocalPlayer = Players.LocalPlayer

local gameName = "this experience"
pcall(function()
	gameName = MarketplaceService:GetProductInfo(game.PlaceId).Name
end)

local function copyText(text)
	local fn = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if not fn then
		return false
	end
	return (pcall(fn, text))
end

local function executorInfo()
	if not identifyexecutor then
		return "Unknown"
	end
	local ok, name, version = pcall(identifyexecutor)
	if not ok or not name then
		return "Unknown"
	end
	if version then
		return tostring(name) .. " " .. tostring(version)
	end
	return tostring(name)
end

local function hardwareId()
	if gethwid then
		local ok, value = pcall(gethwid)
		if ok and type(value) == "string" and value ~= "" then
			return value, "gethwid"
		end
	end
	local ok, value = pcall(function()
		return game:GetService("RbxAnalyticsService"):GetClientId()
	end)
	if ok and type(value) == "string" and value ~= "" then
		return value, "Roblox client id"
	end
	return nil, nil
end

local function shorten(text)
	if #text > 16 then
		return text:sub(1, 7) .. "…" .. text:sub(-7)
	end
	return text
end

local function accountAgeText()
	local days = LocalPlayer.AccountAge
	local years = days // 365
	local months = (days % 365) // 30
	local rest = (days % 365) % 30
	return string.format("%dy %dm %dd  (%d days)", years, months, rest, days)
end

local Window = LiquidGlass:CreateWindow({
	Title = "Infinity Hub",
	Subtitle = "dsc.gg/infinityhub",
	Icon = "sparkle",
	Size = Vector2.new(760, 520),
	ToggleKey = Enum.KeyCode.RightControl,
})

local AboutTab = Window:AddTab({ Title = "About", Icon = "info" })

local Brand = AboutTab:AddSection("Infinity Hub")
Brand:AddParagraph({ Title = "About", Content = "A script hub built on the InfinityUI liquid glass library. Press Right Ctrl to hide or show the window. Tap a link below to copy it to your clipboard." })

local Social = AboutTab:AddSection("Links")
for _, link in ipairs(LINKS) do
	local hasUrl = link.URL ~= ""
	Social:AddButton({
		Title = link.Name,
		Description = hasUrl and link.URL or "Link not set",
		Icon = "link",
		IconColor = link.Color,
		Accessory = "Copy",
		Tooltip = "Copies the link to your clipboard",
		Callback = function()
			if not hasUrl then
				LiquidGlass:Notify({ Title = link.Name .. " link not set", Content = "Fill it in the LINKS table at the top of the script.", Type = "Warning", Duration = 4 })
			elseif copyText(link.URL) then
				LiquidGlass:Notify({ Title = link.Name .. " link copied", Content = link.URL, Type = "Success", Duration = 3 })
			else
				LiquidGlass:Notify({ Title = "Clipboard unavailable", Content = link.URL, Type = "Warning", Duration = 5 })
			end
		end,
	})
end

local Dash = Window:AddTab({ Title = "Dashboard", Icon = "home" })

local Welcome = Dash:AddSection("Welcome back")
Welcome:AddImage({ Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=512&h=512", Height = 140, Caption = gameName })
Welcome:AddParagraph({ Title = "Hi, " .. LocalPlayer.DisplayName .. " 👋", Content = "Everything in Infinity Hub is real liquid glass. Drag the switches, sliders and segmented controls — the glass follows your finger and snaps back like a drop." })
Welcome:AddButtons({
	{ Title = "What's new", Style = "Primary", Icon = "bell", Callback = function()
		LiquidGlass:Notify({
			Title = "Infinity Hub updated",
			Content = "Every size now follows one grid: rows, controls and buttons line up everywhere.",
			Type = "Success",
			Duration = 8,
			Actions = { { Title = "Nice" } },
		})
	end },
	{ Title = "About", Icon = "info", Callback = function()
		Window:SelectTab(AboutTab)
	end },
})

local Stats = Dash:AddSection("Session")
local playersLabel = Stats:AddButton({ Title = "Players in server", Icon = "users", IconColor = Color3.fromRGB(10, 132, 255), Accessory = tostring(#Players:GetPlayers()) })
local timeLabel = Stats:AddButton({ Title = "Time in server", Icon = "clock", IconColor = Color3.fromRGB(255, 159, 10), Accessory = "0:00" })
local fpsBar = Stats:AddProgress({ Title = "Frame rate", Max = 120, Suffix = " fps", Default = 60 })
task.spawn(function()
	local started = os.clock()
	local frames, last = 0, os.clock()
	local conn = game:GetService("RunService").RenderStepped:Connect(function()
		frames += 1
	end)
	while not LiquidGlass:IsUnloaded() do
		task.wait(1)
		local now = os.clock()
		fpsBar:Set(math.floor(frames / (now - last) + 0.5))
		frames, last = 0, now
		local t = math.floor(now - started)
		timeLabel:SetAccessory(string.format("%d:%02d", t // 60, t % 60))
		playersLabel:SetAccessory(tostring(#Players:GetPlayers()))
	end
	conn:Disconnect()
end)

local System = Dash:AddSection("This device")
local executorText = executorInfo()
System:AddButton({ Title = "Executor", Icon = "bolt", IconColor = Color3.fromRGB(255, 204, 0), Accessory = executorText, Tooltip = "Click to copy", Callback = function()
	if copyText(executorText) then
		LiquidGlass:Notify({ Title = "Copied", Content = executorText, Type = "Success", Duration = 2.5 })
	else
		LiquidGlass:Notify({ Title = "Clipboard unavailable", Type = "Warning", Duration = 3 })
	end
end })
System:AddButton({ Title = "Account age", Icon = "user", IconColor = Color3.fromRGB(94, 92, 230), Accessory = accountAgeText() })

local hwid, hwidSource = hardwareId()
System:AddButton({
	Title = "HWID",
	Description = hwidSource and ("Source: " .. hwidSource) or "Not available on this executor",
	Icon = "lock",
	IconColor = Color3.fromRGB(48, 209, 88),
	Accessory = hwid and shorten(hwid) or "Unavailable",
	Tooltip = "Click to copy the full value",
	Disabled = hwid == nil,
	Callback = function()
		if not hwid then
			return
		end
		if copyText(hwid) then
			LiquidGlass:Notify({ Title = "HWID copied", Type = "Success", Duration = 2.5 })
		else
			LiquidGlass:Notify({ Title = "Clipboard unavailable", Type = "Warning", Duration = 3 })
		end
	end,
})

Window:AddSettingsTab()

LiquidGlass:Notify({ Title = "Infinity Hub loaded", Content = "Press Right Ctrl to hide or show the window.", Type = "Success", Duration = 5 })
