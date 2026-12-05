-- Nocturn UI | Core Notify Module
-- Adapted from NoyaUI Notification Library for Nocturn Context & SetNotify compatibility
return function(Context: { [string]: any })
	local TweenService = Context.TweenService or game:GetService("TweenService")
	local Environment = Context.Environment
	local Theme = Context.Theme
	local Utilities = Context.Utilities
	local Icons = Context.Icons

	local safeCall = if Utilities and Utilities.SafeCall
		then Utilities.SafeCall
		else function(fn: any, ...: any)
			if type(fn) ~= "function" then
				return false
			end
			return pcall(fn, ...)
		end

	local activeNotifications: { any }
	do
		local okShared, sharedTbl = pcall(function()
			return shared
		end)
		if okShared and type(sharedTbl) == "table" then
			sharedTbl.NoyaActiveNotifications = sharedTbl.NoyaActiveNotifications or {}
			activeNotifications = sharedTbl.NoyaActiveNotifications
		else
			activeNotifications = {}
		end
	end

	local customNotifyHandler: ((config: { [string]: any }) -> any)? = nil
	local defaultOptions: { [string]: any } = {
		Title = "Notification Title",
		Desc = "Notification Description",
		Type = "Info",
		Duration = 5,
	}

	local TYPE_PRESETS: { [string]: { Color: Color3, Icon: string } } = {
		Info = {
			Color = Color3.fromRGB(158, 198, 255),
			Icon = "rbxassetid://70718918423383",
		},
		Error = {
			Color = Color3.fromRGB(255, 82, 82),
			Icon = "rbxassetid://113114601887005",
		},
		Success = {
			Color = Color3.fromRGB(145, 255, 128),
			Icon = "rbxassetid://18567015051",
		},
		Warn = {
			Color = Color3.fromRGB(255, 225, 117),
			Icon = "rbxassetid://14863060512",
		},
	}

	local function resolvePreset(rawType: any): { Color: Color3, Icon: string }
		local key = string.lower(tostring(rawType or "info"))
		if key == "error" then
			return TYPE_PRESETS.Error
		elseif key == "success" then
			return TYPE_PRESETS.Success
		elseif key == "warn" or key == "warning" then
			return TYPE_PRESETS.Warn
		end
		return TYPE_PRESETS.Info
	end

	local function resolveTargetParent(): Instance?
		if Environment and type(Environment.ResolveHost) == "function" then
			local resolved = Environment.ResolveHost()
			if typeof(resolved) == "Instance" then
				return resolved
			end
		end
		if Environment and type(Environment.GetCoreGui) == "function" then
			local okCore, coreGui = Environment.GetCoreGui()
			if okCore and typeof(coreGui) == "Instance" then
				return coreGui
			end
		end
		if Environment and type(Environment.ResolvePlayerGui) == "function" then
			local playerGui = Environment.ResolvePlayerGui()
			if typeof(playerGui) == "Instance" then
				return playerGui
			end
		end
		local okCore, coreGui = pcall(game.GetService, game, "CoreGui")
		if okCore and typeof(coreGui) == "Instance" then
			return coreGui
		end
		local okPlayers, players = pcall(game.GetService, game, "Players")
		if okPlayers and typeof(players) == "Instance" then
			local lp = (players :: Players).LocalPlayer
			if lp then
				return lp:FindFirstChildOfClass("PlayerGui")
			end
		end
		return nil
	end

	local function applyFredokaFont(label: TextLabel | TextButton)
		label.Font = if Theme and Theme.FontMedium then Theme.FontMedium else Enum.Font.GothamMedium
		pcall(function()
			(label :: any).FontFace = Font.new(
				"rbxasset://fonts/families/FredokaOne.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Normal
			)
		end)
	end

	local function updatePositions()
		for i, notif in ipairs(activeNotifications) do
			if notif and notif.Frame and notif.Frame.Parent then
				local targetOffsetY = -24 - ((#activeNotifications - i) * 72)
				local okTween, moveTween = pcall(function()
					return TweenService:Create(
						notif.Frame,
						TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ Position = UDim2.new(1, -16, 1, targetOffsetY) }
					)
				end)
				if okTween and moveTween then
					moveTween:Play()
				end
			end
		end
	end

	local function resolveNotifyIcon(configIcon: any, fallbackId: string): string
		if type(configIcon) == "number" then
			return "rbxassetid://" .. tostring(configIcon)
		end
		if type(configIcon) == "string" and configIcon ~= "" then
			if string.sub(configIcon, 1, 13) == "rbxassetid://" or string.sub(configIcon, 1, 11) == "rbxasset://" then
				return configIcon
			end
			if Icons and type(Icons.Get) == "function" then
				return Icons.Get(configIcon)
			end
		end
		return fallbackId
	end

	local function dispatchDefaultNotify(config: { [string]: any })
		local titleText = tostring(config.Title or defaultOptions.Title)
		local descText = tostring(config.Desc or config.Description or defaultOptions.Desc)
		local duration = if type(config.Duration) == "number" and config.Duration > 0
			then config.Duration
			else defaultOptions.Duration
		local preset = resolvePreset(config.Type or defaultOptions.Type)
		local typeColor = if typeof(config.Color) == "Color3" then config.Color else preset.Color
		local iconId = resolveNotifyIcon(config.Icon, preset.Icon)

		local parentTarget: Instance? = if typeof(config.Parent) == "Instance"
			then config.Parent
			elseif typeof(defaultOptions.Parent) == "Instance" then defaultOptions.Parent
			else resolveTargetParent()

		local ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Name = "NoyaNotificationLibrary"
		ScreenGui.ClipToDeviceSafeArea = false
		ScreenGui.ResetOnSpawn = false
		ScreenGui.DisplayOrder = 1000
		ScreenGui.IgnoreGuiInset = true

		local okParent = false
		if parentTarget then
			okParent = pcall(function()
				ScreenGui.Parent = parentTarget
			end)
		end
		if not okParent or not ScreenGui.Parent then
			local fallbackGui = if Environment and type(Environment.ResolvePlayerGui) == "function"
				then Environment.ResolvePlayerGui()
				else nil
			if fallbackGui then
				pcall(function()
					ScreenGui.Parent = fallbackGui
				end)
			end
		end

		local Folder = Instance.new("Folder")
		Folder.Name = "NoyaUI"
		Folder.Parent = ScreenGui

		local MainFrame = Instance.new("Frame")
		MainFrame.Name = "MainFrame"
		MainFrame.Parent = Folder
		MainFrame.BorderSizePixel = 0
		MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		MainFrame.AnchorPoint = Vector2.new(1, 1)
		MainFrame.Size = UDim2.new(0, 200, 0, 55)
		MainFrame.Position = UDim2.new(1, 220, 1, -24)

		local Glow = Instance.new("ImageLabel")
		Glow.Name = "Glow"
		Glow.Parent = MainFrame
		Glow.ZIndex = 0
		Glow.BorderSizePixel = 0
		Glow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Glow.ImageTransparency = 0.8
		Glow.ImageColor3 = Color3.fromRGB(0, 0, 0)
		Glow.Image = "rbxassetid://4654143143"
		Glow.Size = UDim2.new(0, 375, 0, 125)
		Glow.BackgroundTransparency = 1
		Glow.Position = UDim2.new(0, -85, 0, -35)

		local NotificationTitle = Instance.new("TextLabel")
		NotificationTitle.Name = "NotificationTitle"
		NotificationTitle.Parent = MainFrame
		NotificationTitle.BorderSizePixel = 0
		NotificationTitle.TextSize = 14
		NotificationTitle.TextXAlignment = Enum.TextXAlignment.Left
		NotificationTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		applyFredokaFont(NotificationTitle)
		NotificationTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		NotificationTitle.BackgroundTransparency = 1
		NotificationTitle.Size = UDim2.new(0, 150, 0, 20)
		NotificationTitle.Text = titleText
		NotificationTitle.TextTruncate = Enum.TextTruncate.AtEnd
		NotificationTitle.Position = UDim2.new(0, 20, 0, 0)

		local UIGradient = Instance.new("UIGradient")
		UIGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.000, typeColor),
			ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 255, 255)),
		})
		UIGradient.Parent = NotificationTitle

		local UICorner_Main = Instance.new("UICorner")
		UICorner_Main.Parent = MainFrame

		local DurationFrame = Instance.new("Frame")
		DurationFrame.Name = "DurationFrame"
		DurationFrame.Parent = MainFrame
		DurationFrame.BorderSizePixel = 0
		DurationFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		DurationFrame.Size = UDim2.new(0, 150, 0, 5)
		DurationFrame.Position = UDim2.new(0, 25, 0, 60)
		DurationFrame.BackgroundTransparency = 0.7

		local UICorner_Duration = Instance.new("UICorner")
		UICorner_Duration.Parent = DurationFrame

		local Border = Instance.new("ImageLabel")
		Border.Name = "Border"
		Border.Parent = MainFrame
		Border.BorderSizePixel = 0
		Border.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Border.ImageTransparency = 0.7
		Border.Image = "rbxassetid://120997033468887"
		Border.Size = UDim2.new(0, 70, 0, 70)
		Border.BackgroundTransparency = 1
		Border.Rotation = -90
		Border.Position = UDim2.new(0, 155, 0, -25)

		local TypeEffect = Instance.new("Frame")
		TypeEffect.Name = "TypeEffect"
		TypeEffect.Parent = MainFrame
		TypeEffect.ZIndex = 0
		TypeEffect.BorderSizePixel = 0
		TypeEffect.BackgroundColor3 = typeColor
		TypeEffect.Size = UDim2.new(0, 20, 0, 55)
		TypeEffect.Position = UDim2.new(0, -3, 0, 0)

		local UICorner_Type = Instance.new("UICorner")
		UICorner_Type.Parent = TypeEffect

		local CloseButton = Instance.new("TextButton")
		CloseButton.Name = "CloseButton"
		CloseButton.Parent = MainFrame
		CloseButton.BorderSizePixel = 0
		CloseButton.TextXAlignment = Enum.TextXAlignment.Center
		CloseButton.TextSize = 18
		CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
		CloseButton.TextYAlignment = Enum.TextYAlignment.Center
		CloseButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		applyFredokaFont(CloseButton)
		CloseButton.BackgroundTransparency = 1
		CloseButton.Size = UDim2.new(0, 20, 0, 20)
		CloseButton.AnchorPoint = Vector2.new(0, 0)
		CloseButton.Position = UDim2.new(0, 174, 0, 0)
		CloseButton.Text = "x"

		local NotificationDescription = Instance.new("TextLabel")
		NotificationDescription.Name = "NotificationDescription"
		NotificationDescription.Parent = MainFrame
		NotificationDescription.TextWrapped = true
		NotificationDescription.BorderSizePixel = 0
		NotificationDescription.TextSize = 10
		NotificationDescription.TextXAlignment = Enum.TextXAlignment.Left
		NotificationDescription.TextTransparency = 0.6
		NotificationDescription.TextYAlignment = Enum.TextYAlignment.Top
		NotificationDescription.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		applyFredokaFont(NotificationDescription)
		NotificationDescription.TextColor3 = Color3.fromRGB(255, 255, 255)
		NotificationDescription.BackgroundTransparency = 1
		NotificationDescription.Size = UDim2.new(0, 180, 0, 28)
		NotificationDescription.Text = descText
		NotificationDescription.Position = UDim2.new(0, 10, 0, 20)

		local FrameEffect = Instance.new("Frame")
		FrameEffect.Name = "FrameEffect"
		FrameEffect.Parent = MainFrame
		FrameEffect.BorderSizePixel = 0
		FrameEffect.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		FrameEffect.Size = UDim2.new(0, 200, 0, 20)
		FrameEffect.Position = UDim2.new(0, 0, 0, 35)
		FrameEffect.BackgroundTransparency = 0.85

		local UICorner_Effect = Instance.new("UICorner")
		UICorner_Effect.Parent = FrameEffect

		local FrameEffect2 = Instance.new("Frame")
		FrameEffect2.Name = "FrameEffect2"
		FrameEffect2.Parent = FrameEffect
		FrameEffect2.BorderSizePixel = 0
		FrameEffect2.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		FrameEffect2.Size = UDim2.new(0, 200, 0, 12)

		local TypeIcon = Instance.new("ImageLabel")
		TypeIcon.Name = "TypeIcon"
		TypeIcon.Parent = MainFrame
		TypeIcon.BorderSizePixel = 0
		TypeIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TypeIcon.ImageColor3 = typeColor
		TypeIcon.Image = iconId
		TypeIcon.Size = UDim2.new(0, 15, 0, 15)
		TypeIcon.BackgroundTransparency = 1
		TypeIcon.ScaleType = Enum.ScaleType.Fit
		TypeIcon.Position = UDim2.new(0, 3, 0, 3)

		local notifData = { Frame = MainFrame, Gui = ScreenGui }
		table.insert(activeNotifications, notifData)

		local isClosing = false
		local tweenBar = TweenService:Create(
			DurationFrame,
			TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, 0, 0, 5) }
		)

		local function closeUI(forcedByButton: boolean?)
			if isClosing then
				return
			end
			isClosing = true

			if tweenBar and tweenBar.PlaybackState == Enum.PlaybackState.Playing then
				pcall(function()
					tweenBar:Cancel()
				end)
			end

			if forcedByButton and MainFrame and MainFrame.Parent then
				local buttonTween = TweenService:Create(
					CloseButton,
					TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						TextColor3 = Color3.fromRGB(255, 82, 82),
						Rotation = 360,
						TextTransparency = 1,
					}
				)

				local barScaleTween = TweenService:Create(
					DurationFrame,
					TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						Size = UDim2.new(0, 0, 0, 5),
					}
				)

				local barColorTween = TweenService:Create(
					DurationFrame,
					TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						BackgroundColor3 = Color3.fromRGB(255, 82, 82),
					}
				)

				buttonTween:Play()
				barScaleTween:Play()
				barColorTween:Play()

				task.wait(0.35)
			end

			for i, v in ipairs(activeNotifications) do
				if v == notifData then
					table.remove(activeNotifications, i)
					break
				end
			end

			updatePositions()

			if MainFrame and MainFrame.Parent then
				local tweenOut = TweenService:Create(
					MainFrame,
					TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(1, 220, 1, MainFrame.Position.Y.Offset) }
				)
				tweenOut:Play()
				tweenOut.Completed:Connect(function()
					pcall(function()
						ScreenGui:Destroy()
					end)
				end)
			else
				pcall(function()
					ScreenGui:Destroy()
				end)
			end
		end

		CloseButton.MouseButton1Click:Connect(function()
			closeUI(true)
		end)

		local targetOffsetY = -24
		MainFrame.Position = UDim2.new(1, 220, 1, targetOffsetY)
		local tweenIn = TweenService:Create(
			MainFrame,
			TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = UDim2.new(1, -16, 1, targetOffsetY) }
		)

		tweenIn:Play()
		updatePositions()

		tweenIn.Completed:Connect(function()
			if not isClosing and tweenBar and MainFrame and MainFrame.Parent then
				tweenBar:Play()
			end
		end)

		tweenBar.Completed:Connect(function(state: Enum.PlaybackState)
			if not isClosing and state == Enum.PlaybackState.Completed then
				closeUI(false)
			end
		end)

		return {
			Close = function()
				closeUI(false)
			end,
			Frame = MainFrame,
			ScreenGui = ScreenGui,
		}
	end

	local Notify: { [string]: any } = {}
	local NotifyHandle: any

	function Notify.Send(configOrSelf: any, maybeConfig: { [string]: any }? | string?)
		local cfg: any = configOrSelf
		if configOrSelf == Notify or configOrSelf == NotifyHandle then
			cfg = maybeConfig
		end
		if type(cfg) == "string" then
			cfg = { Title = cfg }
		elseif type(cfg) ~= "table" then
			cfg = {}
		end

		if customNotifyHandler then
			local ok, result = safeCall(customNotifyHandler, cfg)
			if ok then
				return result
			end
		end

		return dispatchDefaultNotify(cfg)
	end

	function Notify.Notify(selfOrConfig: any, maybeConfig: { [string]: any }? | string?)
		local cfg: any = selfOrConfig
		if selfOrConfig == Notify or selfOrConfig == NotifyHandle then
			cfg = maybeConfig
		end
		return Notify.Send(cfg)
	end

	function Notify.SetNotify(selfOrArg: any, maybeArg: any)
		local arg = selfOrArg
		if selfOrArg == Notify or selfOrArg == NotifyHandle then
			arg = maybeArg
		end

		if type(arg) == "function" then
			customNotifyHandler = arg
			return NotifyHandle or Notify
		elseif type(arg) == "table" then
			if type(arg.Handler) == "function" then
				customNotifyHandler = arg.Handler
				return NotifyHandle or Notify
			end
			if arg ~= Notify and arg ~= NotifyHandle then
				if type(arg.Notify) == "function" then
					customNotifyHandler = function(cfg)
						return arg:Notify(cfg)
					end
					return NotifyHandle or Notify
				elseif type(arg.Send) == "function" then
					customNotifyHandler = function(cfg)
						return arg:Send(cfg)
					end
					return NotifyHandle or Notify
				end
			end
			if arg.Title ~= nil or arg.Desc ~= nil or arg.Description ~= nil then
				return Notify.Send(arg)
			end
			for k, v in pairs(arg) do
				if k ~= "Handler" then
					defaultOptions[k] = v
				end
			end
			return NotifyHandle or Notify
		elseif arg == nil then
			customNotifyHandler = nil
			return NotifyHandle or Notify
		end

		warn("[Nocturn] SetNotify expects a function, config table, or nil")
		return NotifyHandle or Notify
	end

	function Notify.Clear()
		for i = #activeNotifications, 1, -1 do
			local notif = activeNotifications[i]
			activeNotifications[i] = nil
			if notif and notif.Gui then
				pcall(function()
					notif.Gui:Destroy()
				end)
			end
		end
	end

	NotifyHandle = setmetatable(Notify, {
		__call = function(_, config)
			return Notify.Send(config)
		end,
	})

	Context.Notify = NotifyHandle
	return NotifyHandle
end
