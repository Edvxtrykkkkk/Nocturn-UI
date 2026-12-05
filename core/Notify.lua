-- Nocturn UI | core Notify
-- Made by @C00l_Ch4os on Roblox, @torawa_noya / @niroko_kinawa On Discord
return function(Context: { [string]: any })
	local Services = Context.Services
	local Environment = Context.Environment
	local Theme = Context.Theme
	local Utilities = Context.Utilities
	local Icons = Context.Icons
	local Cleanup = Context.Cleanup

	local TweenService = Services.TweenService or Environment.GetService("TweenService")
	local safeCall = Utilities.SafeCall
	local activeNotifications: { any } = {}
	local customNotifyHandler: ((config: { [string]: any }) -> any)? = nil

	local defaultOptions: { [string]: any } = {
		Title = "Notification Title",
		Desc = "Notification Description",
		Type = "Info",
		Duration = 5,
	}

	local typePresets: { [string]: { Color: Color3, Icon: string } } = {
		Info = {
			Color = Color3.fromHex("#9EC6FF"),
			Icon = "rbxassetid://70718918423383",
		},
		Error = {
			Color = Color3.fromHex("#FF5252"),
			Icon = "rbxassetid://113114601887005",
		},
		Success = {
			Color = Color3.fromHex("#91FF80"),
			Icon = "rbxassetid://18567015051",
		},
		Warn = {
			Color = Color3.fromHex("#FFE175"),
			Icon = "rbxassetid://14863060512",
		},
	}

	local function resolvePreset(rawType: any): { Color: Color3, Icon: string }
		local key = string.lower(tostring(rawType or "info"))
		if key == "error" then
			return typePresets.Error
		elseif key == "success" then
			return typePresets.Success
		elseif key == "warn" or key == "warning" then
			return typePresets.Warn
		end
		return typePresets.Info
	end

	local function resolveNotifyIcon(configIcon: any, fallbackId: string): string
		if type(configIcon) == "number" or (type(configIcon) == "string" and configIcon ~= "") then
			return Icons.Get(configIcon)
		end
		return Icons.Get(fallbackId)
	end

	local function updatePositions()
		for i, notif in ipairs(activeNotifications) do
			if notif and notif.Frame and notif.Frame.Parent and TweenService then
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
			else Environment.ResolveHost()

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = Utilities.GenerateName()
		screenGui.ClipToDeviceSafeArea = false
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 1000
		screenGui.IgnoreGuiInset = true

		if Cleanup and Cleanup.instanceAttr then
			pcall(function()
				screenGui:SetAttribute(Cleanup.instanceAttr, true)
			end)
		end

		local okParent = false
		if parentTarget then
			okParent = pcall(function()
				screenGui.Parent = parentTarget
			end)
		end
		if not okParent or not screenGui.Parent then
			local fallbackGui = Environment.ResolvePlayerGui()
			if fallbackGui then
				pcall(function()
					screenGui.Parent = fallbackGui
				end)
			end
		end

		local folder = Instance.new("Folder")
		folder.Name = "NocturnNotify"
		folder.Parent = screenGui

		local mainFrame = Instance.new("Frame")
		mainFrame.Name = "MainFrame"
		mainFrame.Parent = folder
		mainFrame.BorderSizePixel = 0
		mainFrame.BackgroundColor3 = Theme.Background
		mainFrame.AnchorPoint = Vector2.new(1, 1)
		mainFrame.Size = UDim2.new(0, 200, 0, 55)
		mainFrame.Position = UDim2.new(1, 220, 1, -24)

		local glow = Instance.new("ImageLabel")
		glow.Name = "Glow"
		glow.Parent = mainFrame
		glow.ZIndex = 0
		glow.BorderSizePixel = 0
		glow.BackgroundColor3 = Theme.Text
		glow.ImageTransparency = 0.8
		glow.ImageColor3 = Theme.Background
		glow.Image = Icons.Get("rbxassetid://4654143143")
		glow.Size = UDim2.new(0, 375, 0, 125)
		glow.BackgroundTransparency = 1
		glow.Position = UDim2.new(0, -85, 0, -35)

		local notificationTitle = Instance.new("TextLabel")
		notificationTitle.Name = "NotificationTitle"
		notificationTitle.Parent = mainFrame
		notificationTitle.BorderSizePixel = 0
		notificationTitle.TextSize = 14
		notificationTitle.TextXAlignment = Enum.TextXAlignment.Left
		notificationTitle.BackgroundColor3 = Theme.Text
		notificationTitle.Font = Theme.FontMedium
		notificationTitle.TextColor3 = Theme.Text
		notificationTitle.BackgroundTransparency = 1
		notificationTitle.Size = UDim2.new(0, 150, 0, 20)
		notificationTitle.Text = titleText
		notificationTitle.TextTruncate = Enum.TextTruncate.AtEnd
		notificationTitle.Position = UDim2.new(0, 22, 0, 1)

		local uiGradient = Instance.new("UIGradient")
		uiGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0.000, typeColor),
			ColorSequenceKeypoint.new(1.000, Theme.Text),
		})
		uiGradient.Parent = notificationTitle

		local mainCorner = Instance.new("UICorner")
		mainCorner.Parent = mainFrame

		local durationFrame = Instance.new("Frame")
		durationFrame.Name = "DurationFrame"
		durationFrame.Parent = mainFrame
		durationFrame.BorderSizePixel = 0
		durationFrame.BackgroundColor3 = Theme.Text
		durationFrame.Size = UDim2.new(0, 150, 0, 5)
		durationFrame.Position = UDim2.new(0, 25, 0, 60)
		durationFrame.BackgroundTransparency = 0.7

		local durationCorner = Instance.new("UICorner")
		durationCorner.Parent = durationFrame

		local border = Instance.new("ImageLabel")
		border.Name = "Border"
		border.Parent = mainFrame
		border.BorderSizePixel = 0
		border.BackgroundColor3 = Theme.Text
		border.ImageTransparency = 0.7
		border.Image = Icons.Get("rbxassetid://120997033468887")
		border.Size = UDim2.new(0, 70, 0, 70)
		border.BackgroundTransparency = 1
		border.Rotation = -90
		border.Position = UDim2.new(0, 155, 0, -25)

		local typeEffect = Instance.new("Frame")
		typeEffect.Name = "TypeEffect"
		typeEffect.Parent = mainFrame
		typeEffect.ZIndex = 0
		typeEffect.BorderSizePixel = 0
		typeEffect.BackgroundColor3 = typeColor
		typeEffect.Size = UDim2.new(0, 20, 0, 55)
		typeEffect.Position = UDim2.new(0, -3, 0, 0)

		local typeCorner = Instance.new("UICorner")
		typeCorner.Parent = typeEffect

		local closeButton = Instance.new("ImageButton")
		closeButton.Name = "CloseButton"
		closeButton.Parent = mainFrame
		closeButton.BorderSizePixel = 0
		closeButton.BackgroundTransparency = 1
		closeButton.AutoButtonColor = false
		closeButton.Image = ""
		closeButton.Size = UDim2.new(0, 20, 0, 20)
		closeButton.AnchorPoint = Vector2.new(0, 0)
		closeButton.Position = UDim2.new(0, 176, 0, 1)
		closeButton.ZIndex = 3

		local closeIcon = Instance.new("ImageLabel")
		closeIcon.Name = "CloseIcon"
		closeIcon.Parent = closeButton
		closeIcon.BorderSizePixel = 0
		closeIcon.BackgroundTransparency = 1
		closeIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		closeIcon.Position = UDim2.fromScale(0.5, 0.5)
		closeIcon.Size = UDim2.fromOffset(12, 12)
		closeIcon.Image = Icons.Get("x")
		closeIcon.ImageColor3 = Theme.Text
		closeIcon.ImageTransparency = 0.15
		closeIcon.ScaleType = Enum.ScaleType.Fit
		closeIcon.ZIndex = 4

		local notificationDescription = Instance.new("TextLabel")
		notificationDescription.Name = "NotificationDescription"
		notificationDescription.Parent = mainFrame
		notificationDescription.TextWrapped = true
		notificationDescription.BorderSizePixel = 0
		notificationDescription.TextSize = 10
		notificationDescription.TextXAlignment = Enum.TextXAlignment.Left
		notificationDescription.TextTransparency = 0.6
		notificationDescription.TextYAlignment = Enum.TextYAlignment.Top
		notificationDescription.BackgroundColor3 = Theme.Text
		notificationDescription.Font = Theme.FontRegular
		notificationDescription.TextColor3 = Theme.Text
		notificationDescription.BackgroundTransparency = 1
		notificationDescription.Size = UDim2.new(0, 180, 0, 28)
		notificationDescription.Text = descText
		notificationDescription.Position = UDim2.new(0, 10, 0, 20)

		local frameEffect = Instance.new("Frame")
		frameEffect.Name = "FrameEffect"
		frameEffect.Parent = mainFrame
		frameEffect.BorderSizePixel = 0
		frameEffect.BackgroundColor3 = Theme.Text
		frameEffect.Size = UDim2.new(0, 200, 0, 20)
		frameEffect.Position = UDim2.new(0, 0, 0, 35)
		frameEffect.BackgroundTransparency = 0.85

		local effectCorner = Instance.new("UICorner")
		effectCorner.Parent = frameEffect

		local frameEffect2 = Instance.new("Frame")
		frameEffect2.Name = "FrameEffect2"
		frameEffect2.Parent = frameEffect
		frameEffect2.BorderSizePixel = 0
		frameEffect2.BackgroundColor3 = Theme.Background
		frameEffect2.Size = UDim2.new(0, 200, 0, 12)

		local typeIcon = Instance.new("ImageLabel")
		typeIcon.Name = "TypeIcon"
		typeIcon.Parent = mainFrame
		typeIcon.BorderSizePixel = 0
		typeIcon.BackgroundColor3 = Theme.Text
		typeIcon.ImageColor3 = typeColor
		typeIcon.Image = iconId
		typeIcon.Size = UDim2.new(0, 15, 0, 15)
		typeIcon.BackgroundTransparency = 1
		typeIcon.ScaleType = Enum.ScaleType.Fit
		typeIcon.Position = UDim2.new(0, 4, 0, 4)

		local notifData = { Frame = mainFrame, Gui = screenGui }
		table.insert(activeNotifications, notifData)

		local isClosing = false
		local tweenBar = if TweenService
			then TweenService:Create(
				durationFrame,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				{ Size = UDim2.new(0, 0, 0, 5) }
			)
			else nil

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

			if forcedByButton and mainFrame and mainFrame.Parent and TweenService then
				local iconTween = TweenService:Create(
					closeIcon,
					TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{
						ImageColor3 = typePresets.Error.Color,
						Rotation = 360,
						ImageTransparency = 1,
					}
				)
				local barScaleTween = TweenService:Create(
					durationFrame,
					TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Size = UDim2.new(0, 0, 0, 5) }
				)
				local barColorTween = TweenService:Create(
					durationFrame,
					TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ BackgroundColor3 = typePresets.Error.Color }
				)

				iconTween:Play()
				barScaleTween:Play()
				barColorTween:Play()
				task.wait(0.35)
			end

			for i, item in ipairs(activeNotifications) do
				if item == notifData then
					table.remove(activeNotifications, i)
					break
				end
			end

			updatePositions()

			if mainFrame and mainFrame.Parent and TweenService then
				local tweenOut = TweenService:Create(
					mainFrame,
					TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Position = UDim2.new(1, 220, 1, mainFrame.Position.Y.Offset) }
				)
				tweenOut:Play()
				tweenOut.Completed:Connect(function()
					pcall(function()
						screenGui:Destroy()
					end)
				end)
			else
				pcall(function()
					screenGui:Destroy()
				end)
			end
		end

		closeButton.MouseEnter:Connect(function()
			if not isClosing and TweenService then
				pcall(function()
					TweenService:Create(
						closeIcon,
						TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ ImageTransparency = 0 }
					):Play()
				end)
			end
		end)

		closeButton.MouseLeave:Connect(function()
			if not isClosing and TweenService then
				pcall(function()
					TweenService:Create(
						closeIcon,
						TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
						{ ImageTransparency = 0.15 }
					):Play()
				end)
			end
		end)

		closeButton.MouseButton1Click:Connect(function()
			closeUI(true)
		end)

		local targetOffsetY = -24
		mainFrame.Position = UDim2.new(1, 220, 1, targetOffsetY)
		if TweenService then
			local tweenIn = TweenService:Create(
				mainFrame,
				TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Position = UDim2.new(1, -16, 1, targetOffsetY) }
			)
			tweenIn:Play()
			updatePositions()

			tweenIn.Completed:Connect(function()
				if not isClosing and tweenBar and mainFrame and mainFrame.Parent then
					tweenBar:Play()
				end
			end)
		else
			mainFrame.Position = UDim2.new(1, -16, 1, targetOffsetY)
			updatePositions()
		end

		if tweenBar then
			tweenBar.Completed:Connect(function(state: Enum.PlaybackState)
				if not isClosing and state == Enum.PlaybackState.Completed then
					closeUI(false)
				end
			end)
		else
			task.delay(duration, function()
				if not isClosing then
					closeUI(false)
				end
			end)
		end

		return {
			Close = function()
				closeUI(false)
			end,
			Frame = mainFrame,
			ScreenGui = screenGui,
		}
	end

	local Notify: { [string]: any } = {}
	local notifyHandle: any

	function Notify.Send(configOrSelf: any, maybeConfig: ({ [string]: any } | string)?)
		local cfg: any = configOrSelf
		if configOrSelf == Notify or configOrSelf == notifyHandle then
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

	function Notify.Notify(selfOrConfig: any, maybeConfig: ({ [string]: any } | string)?)
		local cfg: any = selfOrConfig
		if selfOrConfig == Notify or selfOrConfig == notifyHandle then
			cfg = maybeConfig
		end
		return Notify.Send(cfg)
	end

	function Notify.SetNotify(selfOrArg: any, maybeArg: any)
		local arg = selfOrArg
		if selfOrArg == Notify or selfOrArg == notifyHandle then
			arg = maybeArg
		end

		if type(arg) == "function" then
			customNotifyHandler = arg
			return notifyHandle or Notify
		elseif type(arg) == "table" then
			if type(arg.Handler) == "function" then
				customNotifyHandler = arg.Handler
				return notifyHandle or Notify
			end
			if arg ~= Notify and arg ~= notifyHandle then
				if type(arg.Notify) == "function" then
					customNotifyHandler = function(cfg)
						return arg:Notify(cfg)
					end
					return notifyHandle or Notify
				elseif type(arg.Send) == "function" then
					customNotifyHandler = function(cfg)
						return arg:Send(cfg)
					end
					return notifyHandle or Notify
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
			return notifyHandle or Notify
		elseif arg == nil then
			customNotifyHandler = nil
			return notifyHandle or Notify
		end

		warn("[Nocturn] SetNotify expects a function, config table, or nil")
		return notifyHandle or Notify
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

	notifyHandle = setmetatable(Notify, {
		__call = function(_, config)
			return Notify.Send(config)
		end,
	})

	Context.Notify = notifyHandle
	return notifyHandle
end
