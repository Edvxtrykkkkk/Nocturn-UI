-- Nocturn UI | Components Module
return function(Context: { [string]: any })
	local UserInputService = Context.UserInputService or game:GetService("UserInputService")
	local Theme = Context.Theme
	local Icons = Context.Icons
	local Utilities = Context.Utilities

	local create = Utilities.Create
	local addCorner = Utilities.AddCorner
	local addStroke = Utilities.AddStroke
	local safeCall = Utilities.SafeCall
	local playTween = Utilities.PlayTween
	local resolveFont = Utilities.ResolveFont
	local formatNumber = Utilities.FormatNumber
	local snapNumber = Utilities.SnapNumber
	local clearArray = Utilities.ClearArray
	local clearDict = Utilities.ClearDict

	local libraryRegisterRow = Context.Library.RegisterRow
	local setRowCorner = Context.Library.SetRowCorner
	local getCornerRole = Context.Library.GetCornerRole
	local bindRowInteraction = Context.Library.BindRowInteraction
	local bindRowHoverOnly = Context.Library.BindRowHoverOnly

	local function attachComponents(api: { [string]: any }, sectionObj: { [string]: any })
		local ui = sectionObj.UI
		local connections = sectionObj.Connections
		local tweens = sectionObj.Tweens
		local rowCorners = sectionObj.RowCorners
		local dropdownDestroyers = sectionObj.DropdownDestroyers
		local isDestroyed = sectionObj.IsDestroyed
		local getActiveDropdownClose = sectionObj.GetActiveDropdownClose
		local setActiveDropdownClose = sectionObj.SetActiveDropdownClose
		local closeActiveDropdown = sectionObj.CloseActiveDropdown

		local function createFeatureText(parent: Instance, name: string, desc: string?, maxWidth: number, rowHeight: number)
			local labelY = 0
			local labelH = rowHeight
			if desc then
				labelY = 8
				labelH = 14
			end
			create("TextLabel", {
				Position = UDim2.fromOffset(14, labelY),
				Size = UDim2.fromOffset(maxWidth, labelH),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = name,
				Font = Theme.FontMedium,
				TextSize = Theme.TextSize,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Active = false,
				ZIndex = 2,
			}, parent)

			if desc then
				create("TextLabel", {
					Position = UDim2.fromOffset(14, 23),
					Size = UDim2.fromOffset(maxWidth, 14),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = desc,
					Font = Theme.FontRegular,
					TextSize = Theme.DescSize,
					TextColor3 = Theme.TextDim,
					TextTransparency = 0.45,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Active = false,
					ZIndex = 2,
				}, parent)
			end
		end

		local function registerRow(
			name: string,
			row: Frame,
			compType: string,
			getHeightFn: (() -> number)?,
			applyCornerFn: ((role: string) -> ())?,
			initialVisible: boolean?
		)
			return libraryRegisterRow(sectionObj, name, row, compType, getHeightFn, applyCornerFn, initialVisible)
		end

		function api:CreateToggle(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateToggle expects a table")
				return nil
			end
			local name = "Toggle"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local state = (opt.Default == true)
			local callback = opt.Callback
			local rowHeight = Theme.FeatureRowHeight
			if desc then
				rowHeight = Theme.FeatureDescRowHeight
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame

			local hitBtn = create("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = true,
				ZIndex = 1,
			}, row) :: TextButton
			bindRowInteraction(hitBtn, connections, tweens)

			createFeatureText(hitBtn, name, desc, 356, rowHeight)

			local initialTrackColor = Theme.ToggleOffTrack
			local initialKnobPos = UDim2.new(0, 3, 0.5, 0)
			local initialKnobColor = Theme.TextDim
			local initialKnobTrans = 0.25
			if state then
				initialTrackColor = Theme.ToggleActiveTrack
				initialKnobPos = UDim2.new(0, 19, 0.5, 0)
				initialKnobColor = Theme.Accent
				initialKnobTrans = 0
			end

			local capsuleFrame = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(34, 18),
				BackgroundColor3 = initialTrackColor,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 2,
			}, hitBtn) :: Frame
			addCorner(capsuleFrame, 9)

			local knob = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = initialKnobPos,
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = initialKnobColor,
				BackgroundTransparency = initialKnobTrans,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 3,
			}, capsuleFrame) :: Frame
			addCorner(knob, 6)

			local function applyVisual(animated: boolean)
				local targetBg = Theme.ToggleOffTrack
				local targetPos = UDim2.new(0, 3, 0.5, 0)
				local targetKnobCol = Theme.TextDim
				local targetKnobTrans = 0.25
				if state then
					targetBg = Theme.ToggleActiveTrack
					targetPos = UDim2.new(0, 19, 0.5, 0)
					targetKnobCol = Theme.Accent
					targetKnobTrans = 0
				end
				if animated then
					playTween(capsuleFrame, Theme.ControlDuration, { BackgroundColor3 = targetBg }, tweens)
					playTween(knob, Theme.ControlDuration, {
						Position = targetPos,
						BackgroundColor3 = targetKnobCol,
						BackgroundTransparency = targetKnobTrans,
					}, tweens)
				else
					capsuleFrame.BackgroundColor3 = targetBg
					knob.Position = targetPos
					knob.BackgroundColor3 = targetKnobCol
					knob.BackgroundTransparency = targetKnobTrans
				end
			end

			local obj = {}

			function obj:Set(value: boolean)
				if type(value) ~= "boolean" then
					warn("[Nocturn] Toggle:Set expects a boolean")
					return
				end
				state = value
				applyVisual(true)
				if callback then
					safeCall(callback, state)
				end
			end

			function obj:Get(): boolean
				return state
			end

			table.insert(connections, hitBtn.MouseButton1Click:Connect(function()
				obj:Set(not state)
			end))

			local setVisibleFn = registerRow(name, row, "Toggle", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
				setRowCorner(hitBtn, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateButton(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateButton expects a table")
				return nil
			end
			local name = "Button"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local callback = opt.Callback
			local rowHeight = Theme.FeatureRowHeight
			if desc then
				rowHeight = Theme.FeatureDescRowHeight
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame

			local execBtn = create("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = true,
				ZIndex = 1,
			}, row) :: TextButton
			bindRowInteraction(execBtn, connections, tweens)

			createFeatureText(execBtn, name, desc, 362, rowHeight)

			local clickIcon = create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Icons.Get("click"),
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0.15,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 2,
			}, execBtn) :: ImageLabel

			table.insert(connections, execBtn.MouseButton1Click:Connect(function()
				local iconTw = playTween(clickIcon, 0.08, {
					ImageTransparency = 0,
					ImageColor3 = Theme.Accent,
				}, tweens)
				if iconTw then
					local c: RBXScriptConnection
					c = iconTw.Completed:Connect(function()
						if c.Connected then
							c:Disconnect()
						end
						playTween(clickIcon, Theme.ControlDuration, {
							ImageTransparency = 0.15,
							ImageColor3 = Theme.TextDim,
						}, tweens)
					end)
					table.insert(connections, c)
				end
				if callback then
					safeCall(callback)
				end
			end))

			local setVisibleFn = registerRow(name, row, "Button", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
				setRowCorner(execBtn, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			local btnObj = {
				Button = execBtn,
			}

			function btnObj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return btnObj
		end

		function api:CreateInput(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateInput expects a table")
				return nil
			end
			local name = "Input"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local placeholder = "Enter text..."
			if type(opt.Placeholder) == "string" then
				placeholder = opt.Placeholder
			end
			local defaultVal = ""
			if type(opt.Default) == "string" then
				defaultVal = opt.Default
			end
			local callback = opt.Callback
			local rowHeight = Theme.FeatureRowHeight
			if desc then
				rowHeight = Theme.FeatureDescRowHeight
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame
			bindRowHoverOnly(row, connections, tweens)

			createFeatureText(row, name, desc, 212, rowHeight)

			local box = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(168, 25),
				BackgroundColor3 = Theme.ControlBg,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 2,
			}, row) :: Frame
			addCorner(box, Theme.CornerControl)
			local boxStroke = addStroke(box) :: UIStroke?

			local textBox = create("TextBox", {
				Position = UDim2.fromOffset(9, 0),
				Size = UDim2.new(1, -18, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = defaultVal,
				TextColor3 = Theme.Text,
				TextSize = Theme.InputSize,
				Font = Theme.FontMedium,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				PlaceholderText = placeholder,
				PlaceholderColor3 = Theme.Placeholder,
				ClearTextOnFocus = false,
				MultiLine = false,
				TextWrapped = false,
				ClipsDescendants = true,
				ZIndex = 2,
			}, box) :: TextBox

			local obj = {}

			function obj:Set(value: string)
				if type(value) ~= "string" then
					warn("[Nocturn] Input:Set expects a string")
					return
				end
				textBox.Text = value
				if callback then
					safeCall(callback, value, false)
				end
			end

			function obj:Get(): string
				return textBox.Text
			end

			table.insert(connections, textBox.Focused:Connect(function()
				playTween(box, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
				if boxStroke then
					playTween(boxStroke, 0.12, { Color = Theme.StrokeFocus }, tweens)
				end
			end))

			table.insert(connections, textBox.FocusLost:Connect(function(enterPressed: boolean)
				playTween(box, 0.12, { BackgroundColor3 = Theme.ControlBg }, tweens)
				if boxStroke then
					playTween(boxStroke, 0.12, { Color = Theme.Stroke }, tweens)
				end
				if callback then
					safeCall(callback, textBox.Text, enterPressed)
				end
			end))

			local setVisibleFn = registerRow(name, row, "Input", function()
				return rowHeight
			end, nil, opt.Visible)

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateSlider(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateSlider expects a table")
				return nil
			end
			local name = "Slider"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local minVal = opt.Min
			local maxVal = opt.Max
			if type(minVal) ~= "number" or type(maxVal) ~= "number" or minVal >= maxVal then
				warn("[Nocturn] Invalid slider Min/Max for '" .. name .. "'")
				minVal = 0
				maxVal = 100
			end
			local inc = 1
			if type(opt.Increment) == "number" and opt.Increment > 0 then
				inc = opt.Increment
			end
			local rawDefault = minVal
			if type(opt.Default) == "number" then
				rawDefault = opt.Default
			end
			local currentVal = snapNumber(rawDefault, minVal, maxVal, inc)
			local callback = opt.Callback

			local rowHeight = 48
			local trackY = 26
			if desc then
				rowHeight = 58
				trackY = 37
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame
			bindRowHoverOnly(row, connections, tweens)

			if desc then
				createFeatureText(row, name, desc, 324, rowHeight)
			else
				create("TextLabel", {
					Position = UDim2.fromOffset(14, 8),
					Size = UDim2.fromOffset(324, 14),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = name,
					Font = Theme.FontMedium,
					TextSize = Theme.TextSize,
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Active = false,
					ZIndex = 2,
				}, row)
			end

			local valueLabel = create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -14, 0, 8),
				Size = UDim2.fromOffset(64, 14),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = formatNumber(currentVal, inc),
				Font = Theme.FontMedium,
				TextSize = Theme.InputSize,
				TextColor3 = Theme.TextDim,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextYAlignment = Enum.TextYAlignment.Center,
				Active = false,
				ZIndex = 2,
			}, row) :: TextLabel

			local trackWidth = 392
			local thumbInset = 6
			local trackBtn = create("TextButton", {
				Position = UDim2.fromOffset(14, trackY),
				Size = UDim2.fromOffset(trackWidth, 16),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
			}, row) :: TextButton

			local trackVisual = create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.fromOffset(trackWidth, 8),
				BackgroundColor3 = Theme.SliderTrackBg,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 2,
			}, trackBtn) :: Frame
			addCorner(trackVisual, Theme.CornerControl)
			addStroke(trackVisual)

			for _, frac in ipairs({ 0.25, 0.5, 0.75 }) do
				create("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(frac, 0.5),
					Size = UDim2.fromOffset(1, 4),
					BackgroundColor3 = Theme.SliderTick,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					Active = false,
					ZIndex = 2,
				}, trackVisual)
			end

			local initialAlpha = math.clamp((currentVal - minVal) / (maxVal - minVal), 0, 1)

			local fill = create("Frame", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromScale(initialAlpha, 1),
				BackgroundColor3 = Theme.SliderFill,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 3,
			}, trackVisual) :: Frame
			addCorner(fill, Theme.CornerControl)

			local thumbBar = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0, thumbInset + initialAlpha * (trackWidth - (thumbInset * 2)), 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = Theme.SliderKnobBg,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 5,
			}, trackBtn) :: Frame
			create("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}, thumbBar)
			local thumbStroke = create("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Theme.SliderFill,
				Enabled = true,
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 1,
				Transparency = 0,
			}, thumbBar) :: UIStroke?

			local obj = {}

			local function applySliderVisual(val: number)
				local alpha = math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
				valueLabel.Text = formatNumber(val, inc)
				fill.Size = UDim2.fromScale(alpha, 1)
				thumbBar.Position = UDim2.new(0, thumbInset + alpha * (trackWidth - (thumbInset * 2)), 0.5, 0)
			end

			function obj:Set(value: number)
				if type(value) ~= "number" then
					warn("[Nocturn] Slider:Set expects a number")
					return
				end
				local nextVal = snapNumber(value, minVal, maxVal, inc)
				local changed = (nextVal ~= currentVal)
				currentVal = nextVal
				applySliderVisual(currentVal)
				if changed and callback then
					safeCall(callback, currentVal)
				end
			end

			function obj:Get(): number
				return currentVal
			end

			local sliderDragInput: InputObject? = nil

			local function setSliderActiveVisual(active: boolean)
				if active then
					playTween(fill, 0.1, { BackgroundColor3 = Theme.SliderFillActive }, tweens)
					playTween(thumbBar, 0.1, { Size = UDim2.fromOffset(14, 14) }, tweens)
					if thumbStroke then
						playTween(thumbStroke, 0.1, { Color = Theme.SliderFillActive }, tweens)
					end
					playTween(valueLabel, 0.1, { TextColor3 = Theme.Accent }, tweens)
				else
					playTween(fill, 0.12, { BackgroundColor3 = Theme.SliderFill }, tweens)
					playTween(thumbBar, 0.12, { Size = UDim2.fromOffset(12, 12) }, tweens)
					if thumbStroke then
						playTween(thumbStroke, 0.12, { Color = Theme.SliderFill }, tweens)
					end
					playTween(valueLabel, 0.12, { TextColor3 = Theme.TextDim }, tweens)
				end
			end

			local function updateFromPointer(posX: number)
				local absPos = trackBtn.AbsolutePosition.X
				local absWidth = trackBtn.AbsoluteSize.X
				if absWidth <= 0 then
					return
				end
				local alpha = math.clamp((posX - absPos) / absWidth, 0, 1)
				local raw = minVal + (maxVal - minVal) * alpha
				obj:Set(raw)
			end

			table.insert(connections, trackBtn.InputBegan:Connect(function(input: InputObject)
				if isDestroyed() then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					sliderDragInput = input
					setSliderActiveVisual(true)
					updateFromPointer(input.Position.X)
				end
			end))

			table.insert(connections, UserInputService.InputChanged:Connect(function(input: InputObject)
				if isDestroyed() or not sliderDragInput then
					return
				end
				if input == sliderDragInput then
					updateFromPointer(input.Position.X)
				elseif sliderDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
					updateFromPointer(input.Position.X)
				end
			end))

			table.insert(connections, UserInputService.InputEnded:Connect(function(input: InputObject)
				if input == sliderDragInput then
					sliderDragInput = nil
					setSliderActiveVisual(false)
				end
			end))

			table.insert(connections, ui.MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
				if not ui.MainFrame.Visible and sliderDragInput then
					sliderDragInput = nil
					setSliderActiveVisual(false)
				end
			end))

			local setVisibleFn = registerRow(name, row, "Slider", function()
				return rowHeight
			end, nil, opt.Visible)

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateCheckbox(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateCheckbox expects a table")
				return nil
			end
			local name = "Checkbox"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local state = (opt.Default == true)
			local callback = opt.Callback
			local rowHeight = Theme.FeatureRowHeight
			if desc then
				rowHeight = Theme.FeatureDescRowHeight
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame

			local hitBtn = create("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Active = true,
				ZIndex = 1,
			}, row) :: TextButton
			bindRowInteraction(hitBtn, connections, tweens)

			createFeatureText(hitBtn, name, desc, 366, rowHeight)

			local initialDotSize = UDim2.fromOffset(0, 0)
			local initialDotTrans = 1
			local initialStrokeTrans = 0.8
			if state then
				initialDotSize = UDim2.fromOffset(8, 8)
				initialDotTrans = 0
				initialStrokeTrans = 0
			end

			local circleFrame = create("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 2,
			}, hitBtn) :: Frame

			create("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}, circleFrame)

			local circleStroke = create("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Theme.CheckboxColor,
				Enabled = true,
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 1,
				Transparency = initialStrokeTrans,
			}, circleFrame) :: UIStroke?

			local dotFrame = create("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = initialDotSize,
				BackgroundColor3 = Theme.CheckboxColor,
				BackgroundTransparency = initialDotTrans,
				BorderSizePixel = 0,
				Visible = state,
				Active = false,
				ZIndex = 3,
			}, circleFrame) :: Frame

			create("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}, dotFrame)

			local obj = {}

			function obj:Set(value: boolean)
				if type(value) ~= "boolean" then
					warn("[Nocturn] Checkbox:Set expects a boolean")
					return
				end
				state = value
				if state then
					dotFrame.Visible = true
					if circleStroke then
						playTween(circleStroke, Theme.ControlDuration, { Transparency = 0 }, tweens)
					end
					playTween(dotFrame, Theme.ControlDuration, {
						Size = UDim2.fromOffset(8, 8),
						BackgroundTransparency = 0,
					}, tweens)
				else
					if circleStroke then
						playTween(circleStroke, Theme.ControlDuration, { Transparency = 0.8 }, tweens)
					end
					local tw = playTween(dotFrame, Theme.ControlDuration, {
						Size = UDim2.fromOffset(0, 0),
						BackgroundTransparency = 1,
					}, tweens)
					if tw then
						local c: RBXScriptConnection
						c = tw.Completed:Connect(function()
							if c.Connected then
								c:Disconnect()
							end
							if not state then
								dotFrame.Visible = false
							end
						end)
						table.insert(connections, c)
					else
						dotFrame.Visible = false
					end
				end
				if callback then
					safeCall(callback, state)
				end
			end

			function obj:Get(): boolean
				return state
			end

			table.insert(connections, hitBtn.MouseButton1Click:Connect(function()
				obj:Set(not state)
			end))

			local setVisibleFn = registerRow(name, row, "Checkbox", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
				setRowCorner(hitBtn, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateDropdown(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateDropdown expects a table")
				return nil
			end
			if type(opt.Options) ~= "table" then
				warn("[Nocturn] Dropdown Options must be a table")
			end
			local name = "Dropdown"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local options: { string } = {}
			if type(opt.Options) == "table" then
				for _, item in ipairs(opt.Options) do
					table.insert(options, tostring(item))
				end
			end
			local selected: string? = nil
			if type(opt.Default) == "string" then
				selected = opt.Default
			elseif #options > 0 then
				selected = options[1]
			end
			local callback = opt.Callback
			local isOpen = false
			local rowHeight = Theme.FeatureRowHeight
			if desc then
				rowHeight = Theme.FeatureDescRowHeight
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame
			bindRowHoverOnly(row, connections, tweens)

			createFeatureText(row, name, desc, 222, rowHeight)

			local dropdownBtn = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(156, 24),
				BackgroundColor3 = Theme.ControlBg,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
			}, row) :: TextButton
			addCorner(dropdownBtn, Theme.CornerControl)
			addStroke(dropdownBtn)

			local valueLabel = create("TextLabel", {
				Position = UDim2.fromOffset(9, 0),
				Size = UDim2.new(1, -26, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = selected or "None",
				Font = Theme.FontMedium,
				TextSize = Theme.InputSize,
				TextColor3 = Theme.TextDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Active = false,
				ZIndex = 2,
			}, dropdownBtn) :: TextLabel

			local arrowIcon = create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -7, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Icons.Get("chevronDown"),
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 2,
			}, dropdownBtn) :: ImageLabel

			local cardWidth = 156
			local maxVisibleOptions = 4
			local searchHeaderHeight = 27

			local dismissBtn = create("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Visible = false,
				Active = true,
				ZIndex = 24,
			}, ui.MainFrame) :: TextButton

			local optionCard = create("Frame", {
				Size = UDim2.fromOffset(cardWidth, 0),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.DropdownCard,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Visible = false,
				Active = false,
				ZIndex = 25,
			}, ui.MainFrame) :: Frame
			addCorner(optionCard, Theme.CornerCard)
			addStroke(optionCard, Theme.DropdownCardStroke)

			local searchHeader = create("Frame", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(cardWidth, searchHeaderHeight - 1),
				BackgroundColor3 = Theme.DropdownCard,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 26,
			}, optionCard) :: Frame
			setRowCorner(searchHeader, "top", Theme.CornerCard, rowCorners)

			local searchWrap = create("Frame", {
				Position = UDim2.fromOffset(6, 4),
				Size = UDim2.new(1, -12, 0, 18),
				BackgroundColor3 = Theme.ControlBg,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 26,
			}, searchHeader) :: Frame
			addCorner(searchWrap, 4)
			addStroke(searchWrap)

			create("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 5, 0.5, 0),
				Size = UDim2.fromOffset(10, 10),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Icons.Get("search"),
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0.25,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 27,
			}, searchWrap)

			local optionSearchBox = create("TextBox", {
				Position = UDim2.fromOffset(18, 0),
				Size = UDim2.new(1, -22, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				TextColor3 = Theme.Text,
				TextSize = 10,
				Font = Theme.FontRegular,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				PlaceholderText = "Search...",
				PlaceholderColor3 = Theme.Placeholder,
				ClearTextOnFocus = false,
				MultiLine = false,
				TextWrapped = false,
				ClipsDescendants = true,
				ZIndex = 27,
			}, searchWrap) :: TextBox

			create("Frame", {
				Position = UDim2.fromOffset(0, searchHeaderHeight - 1),
				Size = UDim2.fromOffset(cardWidth, 1),
				BackgroundColor3 = Theme.Line,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 27,
			}, optionCard)

			local optionScroll = create("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, -searchHeaderHeight),
				Position = UDim2.fromOffset(0, searchHeaderHeight),
				CanvasSize = UDim2.fromOffset(0, #options * Theme.DropdownOptionHeight),
				AutomaticCanvasSize = Enum.AutomaticSize.None,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollingEnabled = (#options > maxVisibleOptions),
				ScrollBarThickness = 0,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = (#options > maxVisibleOptions),
				ZIndex = 26,
			}, optionCard) :: ScrollingFrame

			local emptyLabel = create("TextLabel", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(cardWidth, Theme.DropdownOptionHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "No results",
				Font = Theme.FontRegular,
				TextSize = Theme.InputSize,
				TextColor3 = Theme.TextDim,
				TextTransparency = 0.35,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Visible = false,
				Active = false,
				ZIndex = 26,
			}, optionScroll) :: TextLabel

			local optionButtons: { { Value: string, Button: TextButton, Label: TextLabel, Check: ImageLabel } } = {}
			local optionLines: { Frame } = {}
			local filteredOptions: { string } = {}

			local function getFilteredOptions(): { string }
				clearArray(filteredOptions)
				local rawQuery = string.lower(optionSearchBox.Text)
				local hasQuery = string.gsub(rawQuery, "%s+", "") ~= ""
				if not hasQuery then
					for _, optVal in ipairs(options) do
						table.insert(filteredOptions, optVal)
					end
				else
					local trimmed = string.gsub(rawQuery, "^%s*(.-)%s*$", "%1")
					for _, optVal in ipairs(options) do
						if string.find(string.lower(optVal), trimmed, 1, true) ~= nil then
							table.insert(filteredOptions, optVal)
						end
					end
				end
				return filteredOptions
			end

			local function getTargetCardHeight(): number
				if #options == 0 then
					return 0
				end
				local count = #filteredOptions
				if count == 0 then
					return searchHeaderHeight + Theme.DropdownOptionHeight
				end
				local visibleCount = math.min(count, maxVisibleOptions)
				return searchHeaderHeight + (visibleCount * Theme.DropdownOptionHeight)
			end

			local function updateOptionCardPosition(targetH: number)
				if not ui.MainFrame or not dropdownBtn then
					return
				end
				local mainPos = ui.MainFrame.AbsolutePosition
				local btnPos = dropdownBtn.AbsolutePosition
				local btnSize = dropdownBtn.AbsoluteSize

				local relRight = (btnPos.X + btnSize.X) - mainPos.X
				local cardX = math.clamp(relRight - cardWidth, 10, Theme.WindowWidth - cardWidth - 10)
				local belowY = (btnPos.Y + btnSize.Y) - mainPos.Y + 4
				local aboveY = (btnPos.Y - mainPos.Y) - targetH - 4
				local maxBottom = Theme.WindowHeight - Theme.BottombarHeight - 4

				local cardY = belowY
				if (belowY + targetH) > maxBottom and aboveY >= (Theme.TrackHeight + 4) then
					cardY = aboveY
				end
				optionCard.Position = UDim2.fromOffset(cardX, cardY)
			end

			local function updateOptionHighlight()
				for _, entry in ipairs(optionButtons) do
					local isSel = (entry.Value == selected)
					if isSel then
						entry.Button.BackgroundColor3 = Theme.ControlBg
						entry.Label.TextColor3 = Theme.Text
						entry.Label.Font = Theme.FontMedium
						entry.Check.Visible = true
					else
						entry.Button.BackgroundColor3 = Theme.DropdownCard
						entry.Label.TextColor3 = Theme.TextDim
						entry.Label.Font = Theme.FontRegular
						entry.Check.Visible = false
					end
				end
			end

			local closeCard: () -> ()

			local function rebuildOptions()
				for _, entry in ipairs(optionButtons) do
					entry.Button:Destroy()
				end
				clearArray(optionButtons)
				for _, line in ipairs(optionLines) do
					line:Destroy()
				end
				clearArray(optionLines)

				local visibleList = getFilteredOptions()
				local optCount = #visibleList
				if optCount == 0 then
					emptyLabel.Visible = true
					optionScroll.CanvasSize = UDim2.fromOffset(0, Theme.DropdownOptionHeight)
					optionScroll.ScrollingEnabled = false
					optionScroll.Active = false
					return
				end

				emptyLabel.Visible = false
				local canScroll = (optCount > maxVisibleOptions)
				optionScroll.CanvasSize = UDim2.fromOffset(0, optCount * Theme.DropdownOptionHeight)
				optionScroll.ScrollingEnabled = canScroll
				optionScroll.Active = canScroll

				for idx, optVal in ipairs(visibleList) do
					local isSel = (optVal == selected)
					local btnBg = Theme.DropdownCard
					local lblCol = Theme.TextDim
					local lblFont = Theme.FontRegular
					if isSel then
						btnBg = Theme.ControlBg
						lblCol = Theme.Text
						lblFont = Theme.FontMedium
					end

					local optBtn = create("TextButton", {
						Position = UDim2.fromOffset(0, (idx - 1) * Theme.DropdownOptionHeight),
						Size = UDim2.fromOffset(cardWidth, Theme.DropdownOptionHeight),
						BackgroundColor3 = btnBg,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Text = "",
						AutoButtonColor = false,
						Active = true,
						ZIndex = 26,
					}, optionScroll) :: TextButton
					setRowCorner(optBtn, if idx == optCount then "bottom" else "middle", Theme.CornerCard, rowCorners)

					local optLabel = create("TextLabel", {
						Position = UDim2.fromOffset(12, 0),
						Size = UDim2.fromOffset(cardWidth - 34, Theme.DropdownOptionHeight),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Text = optVal,
						Font = lblFont,
						TextSize = Theme.InputSize,
						TextColor3 = lblCol,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Active = false,
						ZIndex = 26,
					}, optBtn) :: TextLabel

					local optCheck = create("ImageLabel", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -10, 0.5, 0),
						Size = UDim2.fromOffset(11, 11),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = Icons.Get("check"),
						ImageColor3 = Theme.Accent,
						Visible = isSel,
						ScaleType = Enum.ScaleType.Fit,
						Active = false,
						ZIndex = 26,
					}, optBtn) :: ImageLabel

					if idx < optCount then
						local divLine = create("Frame", {
							Position = UDim2.fromOffset(8, idx * Theme.DropdownOptionHeight),
							Size = UDim2.fromOffset(cardWidth - 16, 1),
							BackgroundColor3 = Theme.Line,
							BackgroundTransparency = 0,
							BorderSizePixel = 0,
							Active = false,
							ZIndex = 27,
						}, optionScroll) :: Frame
						table.insert(optionLines, divLine)
					end

					table.insert(optionButtons, {
						Value = optVal,
						Button = optBtn,
						Label = optLabel,
						Check = optCheck,
					})

					table.insert(connections, optBtn.MouseEnter:Connect(function()
						if optVal ~= selected then
							playTween(optBtn, 0.1, { BackgroundColor3 = Theme.RowHover }, tweens)
						end
					end))

					table.insert(connections, optBtn.MouseLeave:Connect(function()
						local restCol = Theme.DropdownCard
						if optVal == selected then
							restCol = Theme.ControlBg
						end
						playTween(optBtn, 0.1, { BackgroundColor3 = restCol }, tweens)
					end))

					table.insert(connections, optBtn.MouseButton1Click:Connect(function()
						selected = optVal
						valueLabel.Text = optVal
						updateOptionHighlight()
						closeCard()
						if callback then
							safeCall(callback, optVal)
						end
					end))
				end
			end

			closeCard = function()
				if not isOpen then
					return
				end
				isOpen = false
				if getActiveDropdownClose() == closeCard then
					setActiveDropdownClose(nil)
				end
				optionSearchBox.Text = ""
				arrowIcon.Image = Icons.Get("chevronDown")
				playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.ControlBg }, tweens)
				dismissBtn.Visible = false
				optionCard.Visible = false
				optionCard.Size = UDim2.fromOffset(cardWidth, 0)
			end

			local function openCard()
				if #options == 0 then
					return
				end
				local currentActive = getActiveDropdownClose()
				if currentActive and currentActive ~= closeCard then
					closeActiveDropdown()
				end
				optionSearchBox.Text = ""
				isOpen = true
				setActiveDropdownClose(closeCard)
				rebuildOptions()
				arrowIcon.Image = Icons.Get("chevronUp")
				playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
				local targetH = getTargetCardHeight()
				updateOptionCardPosition(targetH)
				dismissBtn.Visible = true
				optionCard.Size = UDim2.fromOffset(cardWidth, targetH)
				optionCard.Visible = true
				optionScroll.CanvasPosition = Vector2.new(0, 0)
			end

			table.insert(connections, optionSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
				if isDestroyed() or not isOpen then
					return
				end
				rebuildOptions()
				optionScroll.CanvasPosition = Vector2.new(0, 0)
				local targetH = getTargetCardHeight()
				updateOptionCardPosition(targetH)
				optionCard.Size = UDim2.fromOffset(cardWidth, targetH)
			end))

			rebuildOptions()

			table.insert(dropdownDestroyers, function()
				closeCard()
				if dismissBtn then
					pcall(function()
						dismissBtn:Destroy()
					end)
				end
				if optionCard then
					pcall(function()
						optionCard:Destroy()
					end)
				end
			end)

			table.insert(connections, dismissBtn.MouseButton1Click:Connect(function()
				closeCard()
			end))

			local obj = {}

			function obj:Set(value: string)
				if type(value) ~= "string" then
					warn("[Nocturn] Dropdown:Set expects a string")
					return
				end
				selected = value
				valueLabel.Text = value
				updateOptionHighlight()
				if callback then
					safeCall(callback, value)
				end
			end

			function obj:Get(): string?
				return selected
			end

			function obj:Refresh(newOptions: { string })
				if type(newOptions) ~= "table" then
					warn("[Nocturn] Dropdown:Refresh expects a table")
					return
				end
				clearArray(options)
				for _, item in ipairs(newOptions) do
					table.insert(options, tostring(item))
				end
				local stillExists = false
				for _, item in ipairs(options) do
					if item == selected then
						stillExists = true
						break
					end
				end
				if not stillExists then
					selected = options[1]
					valueLabel.Text = selected or "None"
				end
				rebuildOptions()
				if isOpen then
					if #options == 0 then
						closeCard()
					else
						local targetH = getTargetCardHeight()
						updateOptionCardPosition(targetH)
						optionCard.Size = UDim2.fromOffset(cardWidth, targetH)
					end
				end
			end

			table.insert(connections, dropdownBtn.MouseEnter:Connect(function()
				if not isOpen then
					playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
				end
			end))

			table.insert(connections, dropdownBtn.MouseLeave:Connect(function()
				if not isOpen then
					playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.ControlBg }, tweens)
				end
			end))

			table.insert(connections, dropdownBtn.MouseButton1Click:Connect(function()
				if isOpen then
					closeCard()
				else
					openCard()
				end
			end))

			local setVisibleFn = registerRow(name, row, "Dropdown", function()
				return rowHeight
			end, nil, opt.Visible)

			function obj:SetVisible(visible: boolean)
				if visible == false then
					closeCard()
				end
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateCustom(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateCustom expects a table")
				return nil
			end
			local name = "Custom"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local rowHeight = Theme.FeatureRowHeight
			if type(opt.Height) == "number" and opt.Height > 0 then
				rowHeight = opt.Height
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame
			bindRowHoverOnly(row, connections, tweens)

			local container = create("Frame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = false,
				Active = false,
				ZIndex = 2,
			}, row) :: Frame

			local obj: { [string]: any } = {
				Container = container,
				Row = row,
			}

			local function resolveCustomFont(fontVal: any): Enum.Font
				if typeof(fontVal) == "EnumItem" then
					return fontVal :: Enum.Font
				end
				if type(fontVal) == "string" and fontVal ~= "" then
					if fontVal == "Regular" then
						return Theme.FontRegular
					elseif fontVal == "Medium" then
						return Theme.FontMedium
					end
					return resolveFont(fontVal, Theme.FontRegular)
				end
				return Theme.FontRegular
			end

			local function resolveCustomIcon(iconVal: any): string
				if type(iconVal) == "string" and iconVal ~= "" then
					return Icons.Get(iconVal)
				elseif type(iconVal) == "number" then
					return Icons.Get("rbxassetid://" .. tostring(iconVal))
				end
				return ""
			end

			local function createCustomTextLabel(selfOrConfig: any, maybeConfig: { [string]: any }?)
				local cfg = if selfOrConfig == obj then maybeConfig else selfOrConfig
				if type(cfg) ~= "table" then
					warn("[Nocturn] CreateTextLabel expects a table")
					return nil
				end
				local targetParent = if typeof(cfg.Parent) == "Instance" then cfg.Parent else container
				local textTrans = 0
				if type(cfg.TextTransparency) == "number" then
					textTrans = cfg.TextTransparency
				elseif type(cfg.Transparency) == "number" then
					textTrans = cfg.Transparency
				end
				local bgTrans = 1
				if type(cfg.BackgroundTransparency) == "number" then
					bgTrans = cfg.BackgroundTransparency
				end
				return create("TextLabel", {
					Position = if typeof(cfg.Position) == "UDim2" then cfg.Position else UDim2.fromOffset(14, 10),
					Size = if typeof(cfg.Size) == "UDim2" then cfg.Size else UDim2.fromOffset(200, 16),
					BackgroundColor3 = if typeof(cfg.BackgroundColor3) == "Color3" then cfg.BackgroundColor3 else Theme.Card,
					BackgroundTransparency = bgTrans,
					BorderSizePixel = 0,
					Text = if cfg.Text ~= nil then tostring(cfg.Text) else "",
					TextColor3 = if typeof(cfg.TextColor3) == "Color3" then cfg.TextColor3 else Theme.Text,
					TextSize = if type(cfg.TextSize) == "number" then cfg.TextSize else Theme.TextSize,
					Font = resolveCustomFont(cfg.Font),
					TextTransparency = textTrans,
					TextXAlignment = if typeof(cfg.TextXAlignment) == "EnumItem" then cfg.TextXAlignment else Enum.TextXAlignment.Left,
					TextYAlignment = if typeof(cfg.TextYAlignment) == "EnumItem" then cfg.TextYAlignment else Enum.TextYAlignment.Center,
					TextWrapped = if type(cfg.TextWrapped) == "boolean" then cfg.TextWrapped else false,
					RichText = if type(cfg.RichText) == "boolean" then cfg.RichText else false,
					TextTruncate = if typeof(cfg.TextTruncate) == "EnumItem" then cfg.TextTruncate else Enum.TextTruncate.None,
					Visible = if type(cfg.Visible) == "boolean" then cfg.Visible else true,
					Active = false,
					ZIndex = if type(cfg.ZIndex) == "number" then cfg.ZIndex else 3,
				}, targetParent) :: TextLabel
			end

			local function createCustomIcon(selfOrConfig: any, maybeConfig: { [string]: any }?)
				local cfg = if selfOrConfig == obj then maybeConfig else selfOrConfig
				if type(cfg) ~= "table" then
					warn("[Nocturn] CreateIcon expects a table")
					return nil
				end
				local targetParent = if typeof(cfg.Parent) == "Instance" then cfg.Parent else container
				local rawIcon = cfg.Icon
				if rawIcon == nil then
					rawIcon = cfg.Image
				end
				local imgTrans = 0
				if type(cfg.ImageTransparency) == "number" then
					imgTrans = cfg.ImageTransparency
				elseif type(cfg.Transparency) == "number" then
					imgTrans = cfg.Transparency
				end
				local bgTrans = 1
				if type(cfg.BackgroundTransparency) == "number" then
					bgTrans = cfg.BackgroundTransparency
				end
				return create("ImageLabel", {
					Position = if typeof(cfg.Position) == "UDim2" then cfg.Position else UDim2.fromOffset(14, 10),
					Size = if typeof(cfg.Size) == "UDim2" then cfg.Size else UDim2.fromOffset(16, 16),
					BackgroundColor3 = if typeof(cfg.BackgroundColor3) == "Color3" then cfg.BackgroundColor3 else Theme.Card,
					BackgroundTransparency = bgTrans,
					BorderSizePixel = 0,
					Image = resolveCustomIcon(rawIcon),
					ImageColor3 = if typeof(cfg.ImageColor3) == "Color3" then cfg.ImageColor3 else Theme.TextDim,
					ImageTransparency = imgTrans,
					ScaleType = if typeof(cfg.ScaleType) == "EnumItem" then cfg.ScaleType else Enum.ScaleType.Fit,
					Visible = if type(cfg.Visible) == "boolean" then cfg.Visible else true,
					Active = false,
					ZIndex = if type(cfg.ZIndex) == "number" then cfg.ZIndex else 3,
				}, targetParent) :: ImageLabel
			end

			obj.CreateTextLabel = createCustomTextLabel
			obj.CreateIcon = createCustomIcon

			if type(opt.Children) == "table" then
				for _, childCfg in ipairs(opt.Children) do
					if type(childCfg) == "table" then
						local childType = childCfg.Type
						if childType == "TextLabel" then
							createCustomTextLabel(childCfg)
						elseif childType == "Icon" then
							createCustomIcon(childCfg)
						else
							warn("[Nocturn] Unsupported custom child Type: " .. tostring(childType))
						end
					end
				end
			end

			if type(opt.Build) == "function" then
				safeCall(opt.Build, container)
			end

			local setVisibleFn = registerRow(name, row, "Custom", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateDivider(opt: { [string]: any }?)
			if opt ~= nil and type(opt) ~= "table" then
				warn("[Nocturn] CreateDivider expects a table")
				return nil
			end
			local cfg = if type(opt) == "table" then opt else {}
			local name = "Divider"
			if type(cfg.Name) == "string" and cfg.Name ~= "" then
				name = cfg.Name
			end
			local rowHeight = 9

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame

			create("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
				Size = UDim2.fromOffset(Theme.LineWidth, 1),
				BackgroundColor3 = Theme.Line,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 2,
			}, row)

			local setVisibleFn = registerRow(name, row, "Divider", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
			end, cfg.Visible)

			local obj = {
				Row = row,
			}

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateHeader(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateHeader expects a table")
				return nil
			end
			local name = "Header"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			elseif type(opt.Text) == "string" and opt.Text ~= "" then
				name = opt.Text
			end
			local text = name
			if opt.Text ~= nil then
				text = tostring(opt.Text)
			end
			local textColor = Theme.HintHeading
			if typeof(opt.TextColor3) == "Color3" then
				textColor = opt.TextColor3
			end
			local textSize = Theme.InputSize
			if type(opt.TextSize) == "number" and opt.TextSize > 0 then
				textSize = opt.TextSize
			end
			local rowHeight = 28

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame

			local headerLabel = create("TextLabel", {
				Position = UDim2.fromOffset(14, 0),
				Size = UDim2.fromOffset(Theme.CardWidth - 28, rowHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = text,
				Font = Theme.FontMedium,
				TextSize = textSize,
				TextColor3 = textColor,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Active = false,
				ZIndex = 2,
			}, row) :: TextLabel

			local setVisibleFn = registerRow(name, row, "Header", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			local obj = {
				Row = row,
				Label = headerLabel,
			}

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateParagraph(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateParagraph expects a table")
				return nil
			end
			local name = "Paragraph"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			elseif type(opt.Title) == "string" and opt.Title ~= "" then
				name = opt.Title
			end
			local titleText: string? = nil
			if type(opt.Title) == "string" and opt.Title ~= "" then
				titleText = opt.Title
			end
			local bodyText = ""
			if opt.Text ~= nil then
				bodyText = tostring(opt.Text)
			end
			local textWrapped = true
			if type(opt.TextWrapped) == "boolean" then
				textWrapped = opt.TextWrapped
			end
			local bodySize = Theme.DescSize + 1
			if type(opt.TextSize) == "number" and opt.TextSize > 0 then
				bodySize = opt.TextSize
			end
			local bodyColor = Theme.TextDim
			if typeof(opt.TextColor3) == "Color3" then
				bodyColor = opt.TextColor3
			end

			local contentWidth = Theme.CardWidth - 28
			local bodyY = if titleText then 29 else 10
			local bodyHeight = bodySize + 4
			if bodyText ~= "" then
				local okTs, ts = pcall(game.GetService, game, "TextService")
				if okTs and ts then
					local okBounds, bounds = pcall(function()
						local maxWidth = if textWrapped then contentWidth else 10000
						return (ts :: any):GetTextSize(bodyText, bodySize, Theme.FontRegular, Vector2.new(maxWidth, 2000))
					end)
					if okBounds and typeof(bounds) == "Vector2" then
						bodyHeight = math.max(bodySize + 4, math.ceil(bounds.Y) + 2)
					end
				else
					local charsPerLine = math.max(12, math.floor(contentWidth / math.max(5, bodySize * 0.55)))
					local explicitLines = 1
					for _ in string.gmatch(bodyText, "\n") do
						explicitLines = explicitLines + 1
					end
					local estLines = if textWrapped then math.max(explicitLines, math.ceil(#bodyText / charsPerLine)) else explicitLines
					bodyHeight = math.max(bodySize + 4, estLines * (bodySize + 3))
				end
			end

			local rowHeight = bodyY + bodyHeight + 10
			if type(opt.Height) == "number" and opt.Height > 0 then
				rowHeight = opt.Height
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame

			local titleLabel: TextLabel? = nil
			if titleText then
				titleLabel = create("TextLabel", {
					Position = UDim2.fromOffset(14, 10),
					Size = UDim2.fromOffset(contentWidth, 15),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = titleText,
					Font = Theme.FontMedium,
					TextSize = Theme.TextSize,
					TextColor3 = Theme.Text,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Active = false,
					ZIndex = 2,
				}, row) :: TextLabel
			end

			local bodyLabel = create("TextLabel", {
				Position = UDim2.fromOffset(14, bodyY),
				Size = UDim2.fromOffset(contentWidth, math.max(14, rowHeight - bodyY - 8)),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = bodyText,
				Font = Theme.FontRegular,
				TextSize = bodySize,
				TextColor3 = bodyColor,
				TextTransparency = 0.15,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = textWrapped,
				Active = false,
				ZIndex = 2,
			}, row) :: TextLabel

			local setVisibleFn = registerRow(name, row, "Paragraph", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			local obj = {
				Row = row,
				TitleLabel = titleLabel,
				BodyLabel = bodyLabel,
			}

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateMultiDropdown(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateMultiDropdown expects a table")
				return nil
			end
			if type(opt.Options) ~= "table" then
				warn("[Nocturn] MultiDropdown Options must be a table")
			end
			local name = "MultiDropdown"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local desc: string? = nil
			if type(opt.Description) == "string" and opt.Description ~= "" then
				desc = opt.Description
			end
			local options: { string } = {}
			if type(opt.Options) == "table" then
				for _, item in ipairs(opt.Options) do
					table.insert(options, tostring(item))
				end
			end
			local selectedSet: { [string]: boolean } = {}
			if type(opt.Default) == "table" then
				for _, item in ipairs(opt.Default) do
					local valStr = tostring(item)
					for _, optVal in ipairs(options) do
						if optVal == valStr then
							selectedSet[valStr] = true
							break
						end
					end
				end
			end
			local callback = opt.Callback
			local isOpen = false
			local rowHeight = Theme.FeatureRowHeight
			if desc then
				rowHeight = Theme.FeatureDescRowHeight
			end

			local function getSelectedArray(): { string }
				local result: { string } = {}
				for _, optVal in ipairs(options) do
					if selectedSet[optVal] then
						table.insert(result, optVal)
					end
				end
				return result
			end

			local function getSummaryText(): string
				local count = #getSelectedArray()
				if count == 0 then
					return "None"
				end
				return tostring(count) .. " selected"
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame
			bindRowHoverOnly(row, connections, tweens)

			createFeatureText(row, name, desc, 222, rowHeight)

			local dropdownBtn = create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(156, 24),
				BackgroundColor3 = Theme.ControlBg,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
			}, row) :: TextButton
			addCorner(dropdownBtn, Theme.CornerControl)
			addStroke(dropdownBtn)

			local valueLabel = create("TextLabel", {
				Position = UDim2.fromOffset(9, 0),
				Size = UDim2.new(1, -26, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = getSummaryText(),
				Font = Theme.FontMedium,
				TextSize = Theme.InputSize,
				TextColor3 = Theme.TextDim,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Active = false,
				ZIndex = 2,
			}, dropdownBtn) :: TextLabel

			local arrowIcon = create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -7, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Icons.Get("chevronDown"),
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 2,
			}, dropdownBtn) :: ImageLabel

			local cardWidth = 156
			local maxVisibleOptions = 4
			local searchHeaderHeight = 27

			local dismissBtn = create("TextButton", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				Visible = false,
				Active = true,
				ZIndex = 24,
			}, ui.MainFrame) :: TextButton

			local optionCard = create("Frame", {
				Size = UDim2.fromOffset(cardWidth, 0),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.DropdownCard,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Visible = false,
				Active = false,
				ZIndex = 25,
			}, ui.MainFrame) :: Frame
			addCorner(optionCard, Theme.CornerCard)
			addStroke(optionCard, Theme.DropdownCardStroke)

			local searchHeader = create("Frame", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(cardWidth, searchHeaderHeight - 1),
				BackgroundColor3 = Theme.DropdownCard,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 26,
			}, optionCard) :: Frame
			setRowCorner(searchHeader, "top", Theme.CornerCard, rowCorners)

			local searchWrap = create("Frame", {
				Position = UDim2.fromOffset(6, 4),
				Size = UDim2.new(1, -12, 0, 18),
				BackgroundColor3 = Theme.ControlBg,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 26,
			}, searchHeader) :: Frame
			addCorner(searchWrap, 4)
			addStroke(searchWrap)

			create("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 5, 0.5, 0),
				Size = UDim2.fromOffset(10, 10),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Icons.Get("search"),
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0.25,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 27,
			}, searchWrap)

			local optionSearchBox = create("TextBox", {
				Position = UDim2.fromOffset(18, 0),
				Size = UDim2.new(1, -22, 1, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "",
				TextColor3 = Theme.Text,
				TextSize = 10,
				Font = Theme.FontRegular,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				PlaceholderText = "Search...",
				PlaceholderColor3 = Theme.Placeholder,
				ClearTextOnFocus = false,
				MultiLine = false,
				TextWrapped = false,
				ClipsDescendants = true,
				ZIndex = 27,
			}, searchWrap) :: TextBox

			create("Frame", {
				Position = UDim2.fromOffset(0, searchHeaderHeight - 1),
				Size = UDim2.fromOffset(cardWidth, 1),
				BackgroundColor3 = Theme.Line,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = false,
				ZIndex = 27,
			}, optionCard)

			local optionScroll = create("ScrollingFrame", {
				Size = UDim2.new(1, 0, 1, -searchHeaderHeight),
				Position = UDim2.fromOffset(0, searchHeaderHeight),
				CanvasSize = UDim2.fromOffset(0, #options * Theme.DropdownOptionHeight),
				AutomaticCanvasSize = Enum.AutomaticSize.None,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollingEnabled = (#options > maxVisibleOptions),
				ScrollBarThickness = 0,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = (#options > maxVisibleOptions),
				ZIndex = 26,
			}, optionCard) :: ScrollingFrame

			local emptyLabel = create("TextLabel", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(cardWidth, Theme.DropdownOptionHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "No results",
				Font = Theme.FontRegular,
				TextSize = Theme.InputSize,
				TextColor3 = Theme.TextDim,
				TextTransparency = 0.35,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Visible = false,
				Active = false,
				ZIndex = 26,
			}, optionScroll) :: TextLabel

			local optionButtons: { { Value: string, Button: TextButton, Label: TextLabel, Check: ImageLabel } } = {}
			local optionLines: { Frame } = {}
			local filteredOptions: { string } = {}

			local function getFilteredOptions(): { string }
				clearArray(filteredOptions)
				local rawQuery = string.lower(optionSearchBox.Text)
				local hasQuery = string.gsub(rawQuery, "%s+", "") ~= ""
				if not hasQuery then
					for _, optVal in ipairs(options) do
						table.insert(filteredOptions, optVal)
					end
				else
					local trimmed = string.gsub(rawQuery, "^%s*(.-)%s*$", "%1")
					for _, optVal in ipairs(options) do
						if string.find(string.lower(optVal), trimmed, 1, true) ~= nil then
							table.insert(filteredOptions, optVal)
						end
					end
				end
				return filteredOptions
			end

			local function getTargetCardHeight(): number
				if #options == 0 then
					return 0
				end
				local count = #filteredOptions
				if count == 0 then
					return searchHeaderHeight + Theme.DropdownOptionHeight
				end
				local visibleCount = math.min(count, maxVisibleOptions)
				return searchHeaderHeight + (visibleCount * Theme.DropdownOptionHeight)
			end

			local function updateOptionCardPosition(targetH: number)
				if not ui.MainFrame or not dropdownBtn then
					return
				end
				local mainPos = ui.MainFrame.AbsolutePosition
				local btnPos = dropdownBtn.AbsolutePosition
				local btnSize = dropdownBtn.AbsoluteSize

				local relRight = (btnPos.X + btnSize.X) - mainPos.X
				local cardX = math.clamp(relRight - cardWidth, 10, Theme.WindowWidth - cardWidth - 10)
				local belowY = (btnPos.Y + btnSize.Y) - mainPos.Y + 4
				local aboveY = (btnPos.Y - mainPos.Y) - targetH - 4
				local maxBottom = Theme.WindowHeight - Theme.BottombarHeight - 4

				local cardY = belowY
				if (belowY + targetH) > maxBottom and aboveY >= (Theme.TrackHeight + 4) then
					cardY = aboveY
				end
				optionCard.Position = UDim2.fromOffset(cardX, cardY)
			end

			local function updateOptionHighlight()
				for _, entry in ipairs(optionButtons) do
					local isSel = (selectedSet[entry.Value] == true)
					if isSel then
						entry.Button.BackgroundColor3 = Theme.ControlBg
						entry.Label.TextColor3 = Theme.Text
						entry.Label.Font = Theme.FontMedium
						entry.Check.Visible = true
					else
						entry.Button.BackgroundColor3 = Theme.DropdownCard
						entry.Label.TextColor3 = Theme.TextDim
						entry.Label.Font = Theme.FontRegular
						entry.Check.Visible = false
					end
				end
			end

			local function rebuildOptions()
				for _, entry in ipairs(optionButtons) do
					entry.Button:Destroy()
				end
				clearArray(optionButtons)
				for _, line in ipairs(optionLines) do
					line:Destroy()
				end
				clearArray(optionLines)

				local visibleList = getFilteredOptions()
				local optCount = #visibleList
				if optCount == 0 then
					emptyLabel.Visible = true
					optionScroll.CanvasSize = UDim2.fromOffset(0, Theme.DropdownOptionHeight)
					optionScroll.ScrollingEnabled = false
					optionScroll.Active = false
					return
				end

				emptyLabel.Visible = false
				local canScroll = (optCount > maxVisibleOptions)
				optionScroll.CanvasSize = UDim2.fromOffset(0, optCount * Theme.DropdownOptionHeight)
				optionScroll.ScrollingEnabled = canScroll
				optionScroll.Active = canScroll

				for idx, optVal in ipairs(visibleList) do
					local isSel = (selectedSet[optVal] == true)
					local btnBg = Theme.DropdownCard
					local lblCol = Theme.TextDim
					local lblFont = Theme.FontRegular
					if isSel then
						btnBg = Theme.ControlBg
						lblCol = Theme.Text
						lblFont = Theme.FontMedium
					end

					local optBtn = create("TextButton", {
						Position = UDim2.fromOffset(0, (idx - 1) * Theme.DropdownOptionHeight),
						Size = UDim2.fromOffset(cardWidth, Theme.DropdownOptionHeight),
						BackgroundColor3 = btnBg,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Text = "",
						AutoButtonColor = false,
						Active = true,
						ZIndex = 26,
					}, optionScroll) :: TextButton
					setRowCorner(optBtn, if idx == optCount then "bottom" else "middle", Theme.CornerCard, rowCorners)

					local optLabel = create("TextLabel", {
						Position = UDim2.fromOffset(12, 0),
						Size = UDim2.fromOffset(cardWidth - 34, Theme.DropdownOptionHeight),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Text = optVal,
						Font = lblFont,
						TextSize = Theme.InputSize,
						TextColor3 = lblCol,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Active = false,
						ZIndex = 26,
					}, optBtn) :: TextLabel

					local optCheck = create("ImageLabel", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -10, 0.5, 0),
						Size = UDim2.fromOffset(11, 11),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = Icons.Get("check"),
						ImageColor3 = Theme.Accent,
						Visible = isSel,
						ScaleType = Enum.ScaleType.Fit,
						Active = false,
						ZIndex = 26,
					}, optBtn) :: ImageLabel

					if idx < optCount then
						local divLine = create("Frame", {
							Position = UDim2.fromOffset(8, idx * Theme.DropdownOptionHeight),
							Size = UDim2.fromOffset(cardWidth - 16, 1),
							BackgroundColor3 = Theme.Line,
							BackgroundTransparency = 0,
							BorderSizePixel = 0,
							Active = false,
							ZIndex = 27,
						}, optionScroll) :: Frame
						table.insert(optionLines, divLine)
					end

					table.insert(optionButtons, {
						Value = optVal,
						Button = optBtn,
						Label = optLabel,
						Check = optCheck,
					})

					table.insert(connections, optBtn.MouseEnter:Connect(function()
						if not selectedSet[optVal] then
							playTween(optBtn, 0.1, { BackgroundColor3 = Theme.RowHover }, tweens)
						end
					end))

					table.insert(connections, optBtn.MouseLeave:Connect(function()
						local restCol = Theme.DropdownCard
						if selectedSet[optVal] then
							restCol = Theme.ControlBg
						end
						playTween(optBtn, 0.1, { BackgroundColor3 = restCol }, tweens)
					end))

					table.insert(connections, optBtn.MouseButton1Click:Connect(function()
						if selectedSet[optVal] then
							selectedSet[optVal] = nil
						else
							selectedSet[optVal] = true
						end
						valueLabel.Text = getSummaryText()
						updateOptionHighlight()
						if callback then
							safeCall(callback, getSelectedArray())
						end
					end))
				end
			end

			local function closeCard()
				if not isOpen then
					return
				end
				isOpen = false
				if getActiveDropdownClose() == closeCard then
					setActiveDropdownClose(nil)
				end
				optionSearchBox.Text = ""
				arrowIcon.Image = Icons.Get("chevronDown")
				playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.ControlBg }, tweens)
				dismissBtn.Visible = false
				optionCard.Visible = false
				optionCard.Size = UDim2.fromOffset(cardWidth, 0)
			end

			local function openCard()
				if #options == 0 then
					return
				end
				local currentActive = getActiveDropdownClose()
				if currentActive and currentActive ~= closeCard then
					closeActiveDropdown()
				end
				optionSearchBox.Text = ""
				isOpen = true
				setActiveDropdownClose(closeCard)
				rebuildOptions()
				arrowIcon.Image = Icons.Get("chevronUp")
				playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
				local targetH = getTargetCardHeight()
				updateOptionCardPosition(targetH)
				dismissBtn.Visible = true
				optionCard.Size = UDim2.fromOffset(cardWidth, targetH)
				optionCard.Visible = true
				optionScroll.CanvasPosition = Vector2.new(0, 0)
			end

			table.insert(connections, optionSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
				if isDestroyed() or not isOpen then
					return
				end
				rebuildOptions()
				optionScroll.CanvasPosition = Vector2.new(0, 0)
				local targetH = getTargetCardHeight()
				updateOptionCardPosition(targetH)
				optionCard.Size = UDim2.fromOffset(cardWidth, targetH)
			end))

			rebuildOptions()

			table.insert(dropdownDestroyers, function()
				closeCard()
				if dismissBtn then
					pcall(function()
						dismissBtn:Destroy()
					end)
				end
				if optionCard then
					pcall(function()
						optionCard:Destroy()
					end)
				end
			end)

			table.insert(connections, dismissBtn.MouseButton1Click:Connect(function()
				closeCard()
			end))

			local obj = {}

			function obj:Set(selected: { string })
				if type(selected) ~= "table" then
					warn("[Nocturn] MultiDropdown:Set expects a table")
					return
				end
				clearDict(selectedSet)
				for _, item in ipairs(selected) do
					local valStr = tostring(item)
					for _, optVal in ipairs(options) do
						if optVal == valStr then
							selectedSet[valStr] = true
							break
						end
					end
				end
				valueLabel.Text = getSummaryText()
				updateOptionHighlight()
				if callback then
					safeCall(callback, getSelectedArray())
				end
			end

			function obj:Get(): { string }
				return getSelectedArray()
			end

			function obj:Refresh(newOptions: { string })
				if type(newOptions) ~= "table" then
					warn("[Nocturn] MultiDropdown:Refresh expects a table")
					return
				end
				clearArray(options)
				local validLookup: { [string]: boolean } = {}
				for _, item in ipairs(newOptions) do
					local valStr = tostring(item)
					table.insert(options, valStr)
					validLookup[valStr] = true
				end
				for key in pairs(selectedSet) do
					if not validLookup[key] then
						selectedSet[key] = nil
					end
				end
				valueLabel.Text = getSummaryText()
				rebuildOptions()
				if isOpen then
					if #options == 0 then
						closeCard()
					else
						local targetH = getTargetCardHeight()
						updateOptionCardPosition(targetH)
						optionCard.Size = UDim2.fromOffset(cardWidth, targetH)
					end
				end
			end

			table.insert(connections, dropdownBtn.MouseEnter:Connect(function()
				if not isOpen then
					playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
				end
			end))

			table.insert(connections, dropdownBtn.MouseLeave:Connect(function()
				if not isOpen then
					playTween(dropdownBtn, 0.12, { BackgroundColor3 = Theme.ControlBg }, tweens)
				end
			end))

			table.insert(connections, dropdownBtn.MouseButton1Click:Connect(function()
				if isOpen then
					closeCard()
				else
					openCard()
				end
			end))

			local setVisibleFn = registerRow(name, row, "MultiDropdown", function()
				return rowHeight
			end, nil, opt.Visible)

			function obj:SetVisible(visible: boolean)
				if visible == false then
					closeCard()
				end
				setVisibleFn(visible)
			end

			return obj
		end

		function api:CreateList(opt: { [string]: any })
			if type(opt) ~= "table" then
				warn("[Nocturn] CreateList expects a table")
				return nil
			end
			local name = "List"
			if type(opt.Name) == "string" and opt.Name ~= "" then
				name = opt.Name
			end
			local items: { string } = {}
			if type(opt.Items) == "table" then
				for _, item in ipairs(opt.Items) do
					table.insert(items, tostring(item))
				end
			end
			local selected: string? = nil
			if type(opt.Default) == "string" then
				for _, item in ipairs(items) do
					if item == opt.Default then
						selected = item
						break
					end
				end
			end
			local searchable = (opt.Searchable == true)
			local callback = opt.Callback
			local rowHeight = 140
			if type(opt.Height) == "number" and opt.Height >= 76 then
				rowHeight = opt.Height
			end

			local row = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, rowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 1,
			}, sectionObj.Card) :: Frame
			bindRowHoverOnly(row, connections, tweens)

			create("TextLabel", {
				Position = UDim2.fromOffset(14, 8),
				Size = UDim2.fromOffset(Theme.CardWidth - 28, 14),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = name,
				Font = Theme.FontMedium,
				TextSize = Theme.TextSize,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Active = false,
				ZIndex = 2,
			}, row)

			local listSearchBox: TextBox? = nil
			local listTopY = 28

			if searchable then
				local searchWrap = create("Frame", {
					Position = UDim2.fromOffset(14, 28),
					Size = UDim2.fromOffset(Theme.CardWidth - 28, 24),
					BackgroundColor3 = Theme.ControlBg,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Active = false,
					ZIndex = 2,
				}, row) :: Frame
				addCorner(searchWrap, Theme.CornerControl)
				local searchStroke = addStroke(searchWrap) :: UIStroke?

				create("ImageLabel", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 8, 0.5, 0),
					Size = UDim2.fromOffset(12, 12),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Image = Icons.Get("search"),
					ImageColor3 = Theme.TextDim,
					ImageTransparency = 0.25,
					ScaleType = Enum.ScaleType.Fit,
					Active = false,
					ZIndex = 3,
				}, searchWrap)

				listSearchBox = create("TextBox", {
					Position = UDim2.fromOffset(25, 0),
					Size = UDim2.new(1, -33, 1, 0),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Text = "",
					TextColor3 = Theme.Text,
					TextSize = Theme.InputSize,
					Font = Theme.FontRegular,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					PlaceholderText = "Search...",
					PlaceholderColor3 = Theme.Placeholder,
					ClearTextOnFocus = false,
					MultiLine = false,
					TextWrapped = false,
					ClipsDescendants = true,
					ZIndex = 3,
				}, searchWrap) :: TextBox

				table.insert(connections, listSearchBox.Focused:Connect(function()
					playTween(searchWrap, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
					if searchStroke then
						playTween(searchStroke, 0.12, { Color = Theme.StrokeFocus }, tweens)
					end
				end))

				table.insert(connections, listSearchBox.FocusLost:Connect(function()
					playTween(searchWrap, 0.12, { BackgroundColor3 = Theme.ControlBg }, tweens)
					if searchStroke then
						playTween(searchStroke, 0.12, { Color = Theme.Stroke }, tweens)
					end
				end))

				listTopY = 58
			end

			local listWidth = Theme.CardWidth - 28
			local listHeight = math.max(30, rowHeight - listTopY - 10)
			local itemHeight = 26

			local listFrame = create("Frame", {
				Position = UDim2.fromOffset(14, listTopY),
				Size = UDim2.fromOffset(listWidth, listHeight),
				BackgroundColor3 = Theme.DropdownCard,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = false,
				ZIndex = 2,
			}, row) :: Frame
			addCorner(listFrame, Theme.CornerControl)
			addStroke(listFrame, Theme.DropdownCardStroke)

			local listScroll = create("ScrollingFrame", {
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(0, 0),
				CanvasSize = UDim2.fromOffset(0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.None,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarThickness = 2,
				ScrollBarImageColor3 = Theme.Handle,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Active = true,
				ZIndex = 3,
			}, listFrame) :: ScrollingFrame

			local emptyLabel = create("TextLabel", {
				Position = UDim2.fromOffset(0, 0),
				Size = UDim2.fromOffset(listWidth, listHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = "No results",
				Font = Theme.FontRegular,
				TextSize = Theme.InputSize,
				TextColor3 = Theme.TextDim,
				TextTransparency = 0.35,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				Visible = false,
				Active = false,
				ZIndex = 3,
			}, listScroll) :: TextLabel

			local itemButtons: { { Value: string, Button: TextButton, Label: TextLabel, Check: ImageLabel } } = {}
			local itemLines: { Frame } = {}

			local function updateItemHighlight()
				for _, entry in ipairs(itemButtons) do
					local isSel = (entry.Value == selected)
					if isSel then
						entry.Button.BackgroundColor3 = Theme.ControlBg
						entry.Label.TextColor3 = Theme.Text
						entry.Label.Font = Theme.FontMedium
						entry.Check.Visible = true
					else
						entry.Button.BackgroundColor3 = Theme.DropdownCard
						entry.Label.TextColor3 = Theme.TextDim
						entry.Label.Font = Theme.FontRegular
						entry.Check.Visible = false
					end
				end
			end

			local function rebuildList()
				for _, entry in ipairs(itemButtons) do
					entry.Button:Destroy()
				end
				clearArray(itemButtons)
				for _, line in ipairs(itemLines) do
					line:Destroy()
				end
				clearArray(itemLines)

				local visibleItems: { string } = {}
				local rawQuery = if listSearchBox then string.lower(listSearchBox.Text) else ""
				local hasQuery = string.gsub(rawQuery, "%s+", "") ~= ""
				if not hasQuery then
					for _, itemVal in ipairs(items) do
						table.insert(visibleItems, itemVal)
					end
				else
					local trimmed = string.gsub(rawQuery, "^%s*(.-)%s*$", "%1")
					for _, itemVal in ipairs(items) do
						if string.find(string.lower(itemVal), trimmed, 1, true) ~= nil then
							table.insert(visibleItems, itemVal)
						end
					end
				end

				local count = #visibleItems
				if count == 0 then
					emptyLabel.Visible = true
					listScroll.CanvasSize = UDim2.fromOffset(0, listHeight)
					listScroll.ScrollingEnabled = false
					return
				end

				emptyLabel.Visible = false
				local totalHeight = count * itemHeight
				listScroll.CanvasSize = UDim2.fromOffset(0, totalHeight)
				listScroll.ScrollingEnabled = (totalHeight > listHeight)

				for idx, itemVal in ipairs(visibleItems) do
					local isSel = (itemVal == selected)
					local btnBg = if isSel then Theme.ControlBg else Theme.DropdownCard
					local lblCol = if isSel then Theme.Text else Theme.TextDim
					local lblFont = if isSel then Theme.FontMedium else Theme.FontRegular

					local itemBtn = create("TextButton", {
						Position = UDim2.fromOffset(0, (idx - 1) * itemHeight),
						Size = UDim2.fromOffset(listWidth, itemHeight),
						BackgroundColor3 = btnBg,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Text = "",
						AutoButtonColor = false,
						Active = true,
						ZIndex = 3,
					}, listScroll) :: TextButton

					local itemLabel = create("TextLabel", {
						Position = UDim2.fromOffset(10, 0),
						Size = UDim2.fromOffset(listWidth - 32, itemHeight),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Text = itemVal,
						Font = lblFont,
						TextSize = Theme.InputSize,
						TextColor3 = lblCol,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextTruncate = Enum.TextTruncate.AtEnd,
						Active = false,
						ZIndex = 4,
					}, itemBtn) :: TextLabel

					local itemCheck = create("ImageLabel", {
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, -10, 0.5, 0),
						Size = UDim2.fromOffset(11, 11),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Image = Icons.Get("check"),
						ImageColor3 = Theme.Accent,
						Visible = isSel,
						ScaleType = Enum.ScaleType.Fit,
						Active = false,
						ZIndex = 4,
					}, itemBtn) :: ImageLabel

					if idx < count then
						local divLine = create("Frame", {
							Position = UDim2.fromOffset(8, idx * itemHeight),
							Size = UDim2.fromOffset(listWidth - 16, 1),
							BackgroundColor3 = Theme.Line,
							BackgroundTransparency = 0,
							BorderSizePixel = 0,
							Active = false,
							ZIndex = 4,
						}, listScroll) :: Frame
						table.insert(itemLines, divLine)
					end

					table.insert(itemButtons, {
						Value = itemVal,
						Button = itemBtn,
						Label = itemLabel,
						Check = itemCheck,
					})

					table.insert(connections, itemBtn.MouseEnter:Connect(function()
						if itemVal ~= selected then
							playTween(itemBtn, 0.1, { BackgroundColor3 = Theme.RowHover }, tweens)
						end
					end))

					table.insert(connections, itemBtn.MouseLeave:Connect(function()
						local restCol = if itemVal == selected then Theme.ControlBg else Theme.DropdownCard
						playTween(itemBtn, 0.1, { BackgroundColor3 = restCol }, tweens)
					end))

					table.insert(connections, itemBtn.MouseButton1Click:Connect(function()
						selected = itemVal
						updateItemHighlight()
						if callback then
							safeCall(callback, itemVal)
						end
					end))
				end
			end

			if listSearchBox then
				table.insert(connections, listSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
					if isDestroyed() then
						return
					end
					rebuildList()
					listScroll.CanvasPosition = Vector2.new(0, 0)
				end))
			end

			rebuildList()

			local setVisibleFn = registerRow(name, row, "List", function()
				return rowHeight
			end, function(role: string)
				setRowCorner(row, role, Theme.CornerCard, rowCorners)
			end, opt.Visible)

			local obj = {
				Row = row,
			}

			function obj:SetItems(newItems: { string })
				if type(newItems) ~= "table" then
					warn("[Nocturn] List:SetItems expects a table")
					return
				end
				clearArray(items)
				local stillExists = false
				for _, item in ipairs(newItems) do
					local valStr = tostring(item)
					table.insert(items, valStr)
					if valStr == selected then
						stillExists = true
					end
				end
				if not stillExists then
					selected = nil
				end
				rebuildList()
				listScroll.CanvasPosition = Vector2.new(0, 0)
			end

			function obj:GetSelected(): string?
				return selected
			end

			function obj:SetVisible(visible: boolean)
				setVisibleFn(visible)
			end

			return obj
		end
	end

	Context.Components = attachComponents
	if Context.Library and type(Context.Library._scheduleDefaultUI) == "function" then
		Context.Library._scheduleDefaultUI()
	end
	return attachComponents
end
