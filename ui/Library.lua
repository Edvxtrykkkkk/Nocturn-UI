-- Nocturn UI | UI Library Module
return function(Context: { [string]: any })
	local UserInputService = Context.UserInputService
	local Environment = Context.Environment
	local Utilities = Context.Utilities
	local Cleanup = Context.Cleanup
	local Theme = Context.Theme
	local Icons = Context.Icons
	local ShortcutController = Context.ShortcutController
	local Navigator = Context.Navigator
	local BaseUI = Context.BaseUI
	local NotifyModule = Context.Notify

	local create = Utilities.Create
	local addCorner = Utilities.AddCorner
	local playTween = Utilities.PlayTween
	local clearArray = Utilities.ClearArray
	local clearDict = Utilities.ClearDict

	local Library = {}
	Library.Icons = Icons.Table or Icons
	Library.NotifyModule = NotifyModule
	local hasExternalWindow = false

	function Library.Notify(selfOrConfig: any, maybeConfig: { [string]: any }?)
		local cfg = if selfOrConfig == Library then maybeConfig else selfOrConfig
		local activeNotify = Context.Notify or NotifyModule
		if activeNotify then
			return activeNotify:Notify(cfg)
		end
		warn("[Nocturn] Notify module is not loaded")
		return nil
	end

	function Library.SetNotify(selfOrArg: any, maybeArg: any)
		local arg = if selfOrArg == Library then maybeArg else selfOrArg
		local activeNotify = Context.Notify or NotifyModule
		if activeNotify and type(activeNotify.SetNotify) == "function" then
			return activeNotify.SetNotify(arg)
		end
		return Library
	end

	local function getCornerRole(idx: number, count: number): string
		if count <= 1 then
			return "single"
		elseif idx == 1 then
			return "top"
		elseif idx == count then
			return "bottom"
		end
		return "middle"
	end

	local function setRowCorner(target: GuiObject?, role: string, radius: number, rowCorners: { [GuiObject]: UICorner? }?)
		if not target then
			return
		end
		local cornerMap = rowCorners or Library._activeRowCorners
		local existing = if cornerMap then cornerMap[target] else nil
		if role == "middle" then
			if existing then
				pcall(function()
					existing:Destroy()
				end)
				if cornerMap then
					cornerMap[target] = nil
				end
			end
			return
		end

		local corner = existing
		if not corner or not corner.Parent then
			corner = create("UICorner", {
				CornerRadius = UDim.new(0, 0),
			}, target) :: UICorner?
			if cornerMap then
				cornerMap[target] = corner
			end
		end
		if not corner then
			return
		end

		local r = UDim.new(0, radius)
		local z = UDim.new(0, 0)
		local tl = z
		local tr = z
		local bl = z
		local br = z
		local baseRadius = z

		if role == "single" then
			tl = r
			tr = r
			bl = r
			br = r
			baseRadius = r
		elseif role == "top" then
			tl = r
			tr = r
		elseif role == "bottom" then
			bl = r
			br = r
		end

		pcall(function()
			corner.CornerRadius = baseRadius
		end)
		local cornerAny: any = corner
		pcall(function()
			cornerAny.TopLeftRadius = tl
			cornerAny.TopRightRadius = tr
			cornerAny.BottomLeftRadius = bl
			cornerAny.BottomRightRadius = br
		end)
	end

	local function bindRowInteraction(btn: GuiObject, connections: { RBXScriptConnection }?, tweens: { Tween }?)
		local connList = connections or Library._activeConnections
		local tweenList = tweens or Library._activeTweens
		local hovering = false
		table.insert(connList, btn.MouseEnter:Connect(function()
			hovering = true
			playTween(btn, 0.12, { BackgroundColor3 = Theme.RowHover }, tweenList)
		end))
		table.insert(connList, btn.MouseLeave:Connect(function()
			hovering = false
			playTween(btn, 0.12, { BackgroundColor3 = Theme.Card }, tweenList)
		end))
		table.insert(connList, btn.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				playTween(btn, 0.08, { BackgroundColor3 = Theme.ControlBg }, tweenList)
			end
		end))
		table.insert(connList, btn.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local targetCol = Theme.Card
				if hovering then
					targetCol = Theme.RowHover
				end
				playTween(btn, 0.12, { BackgroundColor3 = targetCol }, tweenList)
			end
		end))
	end

	local function bindRowHoverOnly(row: Frame, connections: { RBXScriptConnection }?, tweens: { Tween }?)
		local connList = connections or Library._activeConnections
		local tweenList = tweens or Library._activeTweens
		local hovering = false
		table.insert(connList, row.MouseEnter:Connect(function()
			hovering = true
			playTween(row, 0.12, { BackgroundColor3 = Theme.RowHover }, tweenList)
		end))
		table.insert(connList, row.MouseLeave:Connect(function()
			hovering = false
			playTween(row, 0.12, { BackgroundColor3 = Theme.Card }, tweenList)
		end))
		table.insert(connList, row.InputBegan:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch then
				playTween(row, 0.08, { BackgroundColor3 = Theme.RowHover }, tweenList)
			end
		end))
		table.insert(connList, row.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.Touch then
				local targetCol = Theme.Card
				if hovering then
					targetCol = Theme.RowHover
				end
				playTween(row, 0.12, { BackgroundColor3 = targetCol }, tweenList)
			end
		end))
	end

	local function registerRow(
		sectionObj: { [string]: any },
		name: string,
		row: Frame,
		compType: string,
		getHeightFn: (() -> number)?,
		applyCornerFn: ((role: string) -> ())?,
		initialVisible: boolean?
	)
		local baseVis = (initialVisible == true)
		row.Visible = baseVis
		local heightFn = getHeightFn or function()
			return Theme.FeatureRowHeight
		end
		local rowCorners = sectionObj.RowCorners
		local cornerFn = applyCornerFn or function(role: string)
			setRowCorner(row, role, Theme.CornerCard, rowCorners)
		end
		local itemEntry = {
			Name = name,
			Row = row,
			BaseVisible = baseVis,
			GetHeight = heightFn,
			ApplyCorner = cornerFn,
			Type = compType,
		}
		table.insert(sectionObj.Items, itemEntry)
		local tabName = sectionObj.TabName
		local tabData = sectionObj.TabData
		local homeCustomRegistry = sectionObj.HomeCustomRegistry
		local pageRegistry = if tabData and tabData[tabName] then tabData[tabName].Registry else homeCustomRegistry
		if pageRegistry then
			table.insert(pageRegistry, {
				Name = name,
				Row = row,
				Type = compType,
			})
		end
		sectionObj.RefreshLayout()
		return function(visible: boolean)
			if type(visible) ~= "boolean" then
				warn("[Nocturn] SetVisible expects a boolean")
				return
			end
			itemEntry.BaseVisible = visible
			row.Visible = visible
			sectionObj.RefreshLayout()
		end
	end

	Library.GetCornerRole = getCornerRole
	Library.SetRowCorner = setRowCorner
	Library.BindRowInteraction = bindRowInteraction
	Library.BindRowHoverOnly = bindRowHoverOnly
	Library.RegisterRow = registerRow

	function Library.new(selfOrConfig: any, maybeConfig: { [string]: any }?)
		hasExternalWindow = true
		local config: { [string]: any }? = selfOrConfig
		if selfOrConfig == Library then
			config = maybeConfig
		end
		if config ~= nil and type(config) ~= "table" then
			warn("[Nocturn] Library.new config must be a table")
		end
		local titleText = Theme.DefaultTitle
		if type(config) == "table" and type(config.Title) == "string" and config.Title ~= "" then
			titleText = config.Title
		end

		local host = Environment.Host or Environment.ResolveHost()
		Cleanup.DestroyExistingInstances(host)

		local ui = BaseUI.Build(host, titleText)

		local connections: { RBXScriptConnection } = {}
		local tweens: { Tween } = {}
		local destroyed = false
		local activeDragInput: InputObject? = nil
		local dragStartMouse = Vector3.new(0, 0, 0)
		local dragStartPos = ui.MainFrame.Position

		local function stopDrag()
			activeDragInput = nil
		end

		local function updateDragPosition(inputPos: Vector3)
			if not ui.MainFrame or not ui.ScreenGui then
				return
			end
			local vp = ui.ScreenGui.AbsoluteSize
			local halfW = Theme.WindowWidth * 0.5
			local halfH = Theme.WindowHeight * 0.5
			local delta = inputPos - dragStartMouse
			local rawCenterX = dragStartPos.X.Scale * vp.X + dragStartPos.X.Offset + delta.X
			local rawCenterY = dragStartPos.Y.Scale * vp.Y + dragStartPos.Y.Offset + delta.Y
			local minX = math.min(halfW, vp.X * 0.5)
			local maxX = math.max(vp.X - halfW, vp.X * 0.5)
			local minY = math.min(halfH, vp.Y * 0.5)
			local maxY = math.max(vp.Y - halfH, vp.Y * 0.5)
			local clampedX = math.clamp(rawCenterX, minX, maxX)
			local clampedY = math.clamp(rawCenterY, minY, maxY)
			ui.MainFrame.Position = UDim2.new(
				dragStartPos.X.Scale,
				clampedX - dragStartPos.X.Scale * vp.X,
				dragStartPos.Y.Scale,
				clampedY - dragStartPos.Y.Scale * vp.Y
			)
		end

		local shortcutController: any

		local function attachDragTrigger(trigger: GuiObject)
			table.insert(connections, trigger.InputBegan:Connect(function(input: InputObject)
				if destroyed or not ui.MainFrame.Visible then
					return
				end
				if shortcutController and not shortcutController:IsVisible() then
					return
				end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					activeDragInput = input
					dragStartMouse = input.Position
					dragStartPos = ui.MainFrame.Position
				end
			end))
		end

		attachDragTrigger(ui.Track)
		attachDragTrigger(ui.DragHandle)

		table.insert(connections, UserInputService.InputChanged:Connect(function(input: InputObject)
			if destroyed or not activeDragInput then
				return
			end
			if input == activeDragInput then
				updateDragPosition(input.Position)
			elseif activeDragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
				updateDragPosition(input.Position)
			end
		end))

		table.insert(connections, UserInputService.InputEnded:Connect(function(input: InputObject)
			if input == activeDragInput then
				stopDrag()
				if shortcutController then
					shortcutController:SyncOpenPosition()
				end
			end
		end))

		local homeRows: { { Name: string, Row: GuiObject } } = {}
		local homeLines: { Frame } = {}
		local tabData: { [string]: any } = {}
		local homeCustomRegistry: { any } = {}
		local homeCustomSection: { [string]: any }? = nil
		local homeCustomApi: any = nil
		local rowCorners: { [GuiObject]: UICorner? } = {}

		Library._activeRowCorners = rowCorners
		Library._activeConnections = connections
		Library._activeTweens = tweens

		local function refreshHomeLayout()
			local visibleRows: { GuiObject } = {}
			for _, item in ipairs(homeRows) do
				if item.Row.Visible then
					table.insert(visibleRows, item.Row)
				end
			end

			local count = #visibleRows
			if count == 0 then
				ui.HomeCard.Visible = false
				ui.HomeCard.Size = UDim2.fromOffset(Theme.CardWidth, 0)
				for _, line in ipairs(homeLines) do
					line.Visible = false
				end
				return
			end

			ui.HomeCard.Visible = true
			for idx, row in ipairs(visibleRows) do
				row.Position = UDim2.fromOffset(0, (idx - 1) * Theme.RowHeight)
				setRowCorner(row, getCornerRole(idx, count), Theme.CornerCard, rowCorners)
			end

			while #homeLines < (count - 1) do
				local newLine = create("Frame", {
					AnchorPoint = Vector2.new(0, 0),
					Size = UDim2.fromOffset(Theme.LineWidth, 1),
					Position = UDim2.fromOffset(10, 0),
					BackgroundColor3 = Theme.Line,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					ClipsDescendants = false,
					Visible = false,
					Active = false,
					ZIndex = 4,
				}, ui.HomeCard) :: Frame
				table.insert(homeLines, newLine)
			end

			for idx, line in ipairs(homeLines) do
				if idx <= (count - 1) then
					line.Visible = true
					line.Position = UDim2.fromOffset(10, idx * Theme.RowHeight)
				else
					line.Visible = false
				end
			end

			ui.HomeCard.Size = UDim2.fromOffset(Theme.CardWidth, count * Theme.RowHeight)
		end

		local currentSearchPage = "Home"
		local activeDropdownClose: (() -> ())? = nil
		local dropdownDestroyers: { () -> () } = {}

		local function closeActiveDropdown()
			if activeDropdownClose then
				local fn = activeDropdownClose
				activeDropdownClose = nil
				fn()
			end
		end

		local function applySearch(queryText: string)
			closeActiveDropdown()
			local query = string.lower(queryText)
			local hasQuery = string.gsub(query, "%s+", "") ~= ""

			if currentSearchPage == "Home" then
				for _, item in ipairs(homeRows) do
					if not hasQuery then
						item.Row.Visible = true
					else
						item.Row.Visible = string.find(string.lower(item.Name), query, 1, true) ~= nil
					end
				end
				refreshHomeLayout()
				if homeCustomSection then
					for _, entry in ipairs(homeCustomSection.Items) do
						if entry.BaseVisible == false then
							entry.Row.Visible = false
						elseif not hasQuery then
							entry.Row.Visible = true
						else
							entry.Row.Visible = string.find(string.lower(entry.Name), query, 1, true) ~= nil
						end
					end
					homeCustomSection.RefreshLayout()
				end
			else
				local pageInfo = tabData[currentSearchPage]
				if not pageInfo then
					return
				end
				for _, section in ipairs(pageInfo.Sections) do
					for _, entry in ipairs(section.Items) do
						if entry.BaseVisible == false then
							entry.Row.Visible = false
						elseif not hasQuery then
							entry.Row.Visible = true
						else
							entry.Row.Visible = string.find(string.lower(entry.Name), query, 1, true) ~= nil
						end
					end
					section.RefreshLayout()
				end
			end
		end

		bindRowInteraction(ui.BackBtn, connections, tweens)

		local navigator = Navigator.new({
			Home = ui.HomeFrame,
			Content = ui.ContentFrame,
			Title = ui.NamePage,
			BackButton = ui.BackBtn,
			Scrolling = ui.ContentScrolling,
			OnPageChanged = function(pageName: string)
				closeActiveDropdown()
				currentSearchPage = pageName
				if ui.InputSearch.Text ~= "" then
					ui.InputSearch.Text = ""
				else
					applySearch("")
				end
			end,
		})

		shortcutController = ShortcutController.new({
			Target = ui.MainFrame,
			Bounds = ui.MainFrame,
			Key = Enum.KeyCode.RightShift,
			Gesture = true,
			TapWindow = 0.35,
			StartWindow = 0.25,
			MoveTolerance = 24,
			OnBeforeHide = function()
				stopDrag()
				closeActiveDropdown()
				if navigator then
					navigator:CancelTransition()
				end
			end,
		})

		if shortcutController then
			shortcutController:Show(true)
		end

		table.insert(connections, ui.InputSearch.Focused:Connect(function()
			if destroyed then
				return
			end
			playTween(ui.SearchBox, 0.12, { BackgroundColor3 = Theme.InputFocusBg }, tweens)
			if ui.SearchStroke then
				playTween(ui.SearchStroke, 0.12, { Color = Theme.StrokeFocus }, tweens)
			end
		end))

		table.insert(connections, ui.InputSearch.FocusLost:Connect(function()
			if destroyed then
				return
			end
			playTween(ui.SearchBox, 0.12, { BackgroundColor3 = Theme.SearchBox }, tweens)
			if ui.SearchStroke then
				playTween(ui.SearchStroke, 0.12, { Color = Theme.Stroke }, tweens)
			end
		end))

		table.insert(connections, ui.InputSearch:GetPropertyChangedSignal("Text"):Connect(function()
			if destroyed then
				return
			end
			applySearch(ui.InputSearch.Text)
		end))

		table.insert(connections, ui.ContentScrolling:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			if destroyed then
				return
			end
			closeActiveDropdown()
		end))

		local function isDestroyedFn(): boolean
			return destroyed
		end

		local function getActiveDropdownCloseFn(): (() -> ())?
			return activeDropdownClose
		end

		local function setActiveDropdownCloseFn(fn: (() -> ())?)
			activeDropdownClose = fn
		end

		local function attachComponentsToContainer(tabName: string, sectionObj: { [string]: any })
			sectionObj.TabName = tabName
			sectionObj.UI = ui
			sectionObj.Connections = connections
			sectionObj.Tweens = tweens
			sectionObj.RowCorners = rowCorners
			sectionObj.TabData = tabData
			sectionObj.HomeCustomRegistry = homeCustomRegistry
			sectionObj.DropdownDestroyers = dropdownDestroyers
			sectionObj.IsDestroyed = isDestroyedFn
			sectionObj.GetActiveDropdownClose = getActiveDropdownCloseFn
			sectionObj.SetActiveDropdownClose = setActiveDropdownCloseFn
			sectionObj.CloseActiveDropdown = closeActiveDropdown

			local api = {}
			if type(Context.Components) == "function" then
				Context.Components(api, sectionObj)
			end
			return api
		end

		local Window = {}

		function Window:CreateTab(tabName: string, tabIcon: string?)
			if type(tabName) ~= "string" or tabName == "" then
				warn("[Nocturn] CreateTab expects a non-empty string")
				return nil
			end
			if tabData[tabName] then
				warn("[Nocturn] Duplicate tab name: " .. tabName)
				return nil
			end

			local resolvedIcon = Icons.Get("code")
			if type(tabIcon) == "string" and tabIcon ~= "" then
				resolvedIcon = Icons.Get(tabIcon)
			end

			local menuRow = create("TextButton", {
				Size = UDim2.fromOffset(Theme.CardWidth, Theme.RowHeight),
				Position = UDim2.fromOffset(0, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 1,
			}, ui.HomeCard) :: TextButton
			bindRowInteraction(menuRow, connections, tweens)

			create("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 14, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = resolvedIcon,
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0.1,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 2,
			}, menuRow)

			create("TextLabel", {
				Position = UDim2.fromOffset(36, 0),
				Size = UDim2.fromOffset(342, Theme.RowHeight),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Text = tabName,
				Font = Theme.FontMedium,
				TextSize = Theme.TextSize,
				TextColor3 = Theme.Text,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Active = false,
				ZIndex = 2,
			}, menuRow)

			create("ImageLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -14, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Image = Icons.Get("chevronRight"),
				ImageColor3 = Theme.TextDim,
				ImageTransparency = 0.15,
				ScaleType = Enum.ScaleType.Stretch,
				Active = false,
				ZIndex = 2,
			}, menuRow)

			table.insert(homeRows, {
				Name = tabName,
				Row = menuRow,
			})
			refreshHomeLayout()

			table.insert(connections, menuRow.MouseButton1Click:Connect(function()
				if navigator then
					navigator:Navigate(tabName)
				end
			end))

			local tabContainer = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Active = false,
				Visible = false,
			}, ui.ContentScrolling) :: Frame

			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, 5),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}, tabContainer)

			tabData[tabName] = {
				Sections = {},
				Registry = {},
			}

			if navigator then
				navigator:Register(tabName, {
					Container = tabContainer,
					Title = tabName,
				})
			end

			local Tab = {}
			local defaultSection: any = nil

			local function createSectionInternal(sectionName: string?)
				local wrapper = create("Frame", {
					Size = UDim2.fromOffset(Theme.CardWidth, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Active = false,
					Visible = true,
				}, tabContainer) :: Frame

				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Padding = UDim.new(0, 4),
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Top,
				}, wrapper)

				local headerLabel: TextLabel? = nil
				if type(sectionName) == "string" and sectionName ~= "" then
					headerLabel = create("TextLabel", {
						Size = UDim2.fromOffset(Theme.CardWidth, 16),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Text = sectionName,
						Font = Theme.FontMedium,
						TextSize = Theme.InputSize,
						TextColor3 = Theme.HintHeading,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						Active = false,
					}, wrapper) :: TextLabel
				end

				local card = create("Frame", {
					Size = UDim2.fromOffset(Theme.CardWidth, 0),
					BackgroundColor3 = Theme.Card,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					ClipsDescendants = true,
					Visible = false,
					Active = false,
				}, wrapper) :: Frame
				addCorner(card, Theme.CornerCard)

				local sectionObj = {
					Wrapper = wrapper,
					Header = headerLabel,
					Card = card,
					Items = {},
					Lines = {},
					RefreshLayout = function() end,
				}

				sectionObj.RefreshLayout = function()
					local visibleItems = {}
					for _, item in ipairs(sectionObj.Items) do
						if item.Row.Visible then
							table.insert(visibleItems, item)
						end
					end

					local count = #visibleItems
					if count == 0 then
						card.Visible = false
						wrapper.Visible = false
						card.Size = UDim2.fromOffset(Theme.CardWidth, 0)
						for _, line in ipairs(sectionObj.Lines) do
							line.Visible = false
						end
						return
					end

					wrapper.Visible = true
					card.Visible = true

					while #sectionObj.Lines < (count - 1) do
						local line = create("Frame", {
							AnchorPoint = Vector2.new(0, 0),
							Size = UDim2.fromOffset(Theme.LineWidth, 1),
							Position = UDim2.fromOffset(10, 0),
							BackgroundColor3 = Theme.Line,
							BackgroundTransparency = 0,
							BorderSizePixel = 0,
							Visible = false,
							Active = false,
							ZIndex = 4,
						}, card) :: Frame
						table.insert(sectionObj.Lines, line)
					end

					local yOffset = 0
					for idx, item in ipairs(visibleItems) do
						local h = item.GetHeight()
						item.Row.Position = UDim2.fromOffset(0, yOffset)
						item.Row.Size = UDim2.fromOffset(Theme.CardWidth, h)
						if item.ApplyCorner then
							item.ApplyCorner(getCornerRole(idx, count))
						end
						yOffset = yOffset + h
						if idx < count then
							local line = sectionObj.Lines[idx]
							local nextItem = visibleItems[idx + 1]
							if item.Type == "Divider" or (nextItem and nextItem.Type == "Divider") then
								line.Visible = false
							else
								line.Visible = true
								line.Position = UDim2.fromOffset(10, yOffset)
							end
						end
					end

					for idx = count, #sectionObj.Lines do
						sectionObj.Lines[idx].Visible = false
					end

					card.Size = UDim2.fromOffset(Theme.CardWidth, yOffset)
				end

				table.insert(tabData[tabName].Sections, sectionObj)
				return attachComponentsToContainer(tabName, sectionObj)
			end

			local function ensureDefaultSection()
				if not defaultSection then
					defaultSection = createSectionInternal(nil)
				end
				return defaultSection
			end

			function Tab:CreateSection(sectionName: string)
				if sectionName ~= nil and type(sectionName) ~= "string" then
					warn("[Nocturn] CreateSection expects a string")
					return createSectionInternal("Section")
				end
				return createSectionInternal(sectionName)
			end

			function Tab:CreateToggle(opt)
				return ensureDefaultSection():CreateToggle(opt)
			end

			function Tab:CreateButton(opt)
				return ensureDefaultSection():CreateButton(opt)
			end

			function Tab:CreateInput(opt)
				return ensureDefaultSection():CreateInput(opt)
			end

			function Tab:CreateSlider(opt)
				return ensureDefaultSection():CreateSlider(opt)
			end

			function Tab:CreateCheckbox(opt)
				return ensureDefaultSection():CreateCheckbox(opt)
			end

			function Tab:CreateDropdown(opt)
				return ensureDefaultSection():CreateDropdown(opt)
			end

			function Tab:CreateCustom(opt)
				return ensureDefaultSection():CreateCustom(opt)
			end

			function Tab:CreateDivider(opt)
				return ensureDefaultSection():CreateDivider(opt)
			end

			function Tab:CreateHeader(opt)
				return ensureDefaultSection():CreateHeader(opt)
			end

			function Tab:CreateParagraph(opt)
				return ensureDefaultSection():CreateParagraph(opt)
			end

			function Tab:CreateMultiDropdown(opt)
				return ensureDefaultSection():CreateMultiDropdown(opt)
			end

			function Tab:CreateList(opt)
				return ensureDefaultSection():CreateList(opt)
			end

			return Tab
		end

		local function ensureHomeCustomSection()
			if homeCustomApi then
				return homeCustomApi
			end
			local wrapper = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = -1,
				Active = false,
				Visible = false,
			}, ui.HomeScrolling) :: Frame

			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, 4),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}, wrapper)

			local card = create("Frame", {
				Size = UDim2.fromOffset(Theme.CardWidth, 0),
				BackgroundColor3 = Theme.Card,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Visible = false,
				Active = false,
			}, wrapper) :: Frame
			addCorner(card, Theme.CornerCard)

			local sectionObj = {
				Wrapper = wrapper,
				Header = nil,
				Card = card,
				Items = {},
				Lines = {},
				RefreshLayout = function() end,
			}

			sectionObj.RefreshLayout = function()
				local visibleItems = {}
				for _, item in ipairs(sectionObj.Items) do
					if item.Row.Visible then
						table.insert(visibleItems, item)
					end
				end

				local count = #visibleItems
				if count == 0 then
					card.Visible = false
					wrapper.Visible = false
					card.Size = UDim2.fromOffset(Theme.CardWidth, 0)
					for _, line in ipairs(sectionObj.Lines) do
						line.Visible = false
					end
					return
				end

				wrapper.Visible = true
				card.Visible = true

				while #sectionObj.Lines < (count - 1) do
					local line = create("Frame", {
						AnchorPoint = Vector2.new(0, 0),
						Size = UDim2.fromOffset(Theme.LineWidth, 1),
						Position = UDim2.fromOffset(10, 0),
						BackgroundColor3 = Theme.Line,
						BackgroundTransparency = 0,
						BorderSizePixel = 0,
						Visible = false,
						Active = false,
						ZIndex = 4,
					}, card) :: Frame
					table.insert(sectionObj.Lines, line)
				end

				local yOffset = 0
				for idx, item in ipairs(visibleItems) do
					local h = item.GetHeight()
					item.Row.Position = UDim2.fromOffset(0, yOffset)
					item.Row.Size = UDim2.fromOffset(Theme.CardWidth, h)
					if item.ApplyCorner then
						item.ApplyCorner(getCornerRole(idx, count))
					end
					yOffset = yOffset + h
					if idx < count then
						local line = sectionObj.Lines[idx]
						local nextItem = visibleItems[idx + 1]
						if item.Type == "Divider" or (nextItem and nextItem.Type == "Divider") then
							line.Visible = false
						else
							line.Visible = true
							line.Position = UDim2.fromOffset(10, yOffset)
						end
					end
				end

				for idx = count, #sectionObj.Lines do
					sectionObj.Lines[idx].Visible = false
				end

				card.Size = UDim2.fromOffset(Theme.CardWidth, yOffset)
			end

			homeCustomSection = sectionObj
			homeCustomApi = attachComponentsToContainer("Home", sectionObj)
			return homeCustomApi
		end

		function Window:CreateCustom(opt: { [string]: any })
			return ensureHomeCustomSection():CreateCustom(opt)
		end

		function Window:SetVisible(visible: boolean)
			if shortcutController then
				shortcutController:SetVisible(visible)
			end
		end

		function Window:SetHintVisible(_visible: boolean)
		end

		function Window:Navigate(name: string)
			if navigator then
				navigator:Navigate(name)
			end
		end

		function Window:Back()
			if navigator then
				navigator:Back()
			end
		end

		function Window:Forward()
			if navigator then
				navigator:Forward()
			end
		end

		function Window:Notify(config: { [string]: any } | string)
			return Library.Notify(config)
		end

		function Window:SetNotify(configOrHandler: any)
			return Library.SetNotify(configOrHandler)
		end

		local cleanupCurrentWindow: any = nil

		function Window:Destroy()
			if destroyed then
				return
			end
			destroyed = true
			for _, registry in ipairs(Cleanup.GetRegistries()) do
				if Environment.SafeTableGet(registry, Cleanup.ENV_CLEANUP_KEY) == cleanupCurrentWindow then
					Environment.SafeTableSet(registry, Cleanup.ENV_CLEANUP_KEY, nil)
				end
			end
			stopDrag()
			closeActiveDropdown()
			for _, destroyFn in ipairs(dropdownDestroyers) do
				destroyFn()
			end
			clearArray(dropdownDestroyers)
			for _, tw in ipairs(tweens) do
				pcall(function()
					tw:Cancel()
				end)
			end
			clearArray(tweens)
			for _, conn in ipairs(connections) do
				if conn.Connected then
					conn:Disconnect()
				end
			end
			clearArray(connections)
			clearDict(rowCorners)
			if shortcutController then
				shortcutController:Destroy()
			end
			if navigator then
				navigator:Destroy()
			end
			if ui.ScreenGui then
				pcall(function()
					ui.ScreenGui:Destroy()
				end)
			end
		end

		cleanupCurrentWindow = function()
			Window:Destroy()
		end

		for _, activeRegistry in ipairs(Cleanup.GetRegistries()) do
			Environment.SafeTableSet(activeRegistry, Cleanup.ENV_CLEANUP_KEY, cleanupCurrentWindow)
		end

		return Window
	end

	function Library.CreateWindow(selfOrConfig: any, maybeConfig: { [string]: any }?)
		return Library.new(selfOrConfig, maybeConfig)
	end

	local function launchDefaultUI()
		if hasExternalWindow then
			return
		end
		local win = Library.new({
			Title = Theme.DefaultTitle,
		})
		if not win then
			return
		end

		local docTab = win:CreateTab("Document", Icons.Get("component"))
		if docTab then
			local overviewSection = docTab:CreateSection("Overview")
			overviewSection:CreateHeader({
				Name = "Overview Header",
				Text = "Nocturn UI Elements",
				Visible = true,
			})
			overviewSection:CreateParagraph({
				Name = "Overview Info",
				Title = "Component Documentation",
				Text = "Complete showcase of Nocturn UI elements organized cleanly inside one Document tab.",
				TextWrapped = true,
				Visible = true,
			})
			overviewSection:CreateDivider({
				Name = "Overview Divider",
				Visible = true,
			})
			overviewSection:CreateCustom({
				Name = "Custom Row",
				Height = 46,
				Visible = true,
				Children = {
					{
						Type = "Icon",
						Icon = "globe",
						Position = UDim2.fromOffset(14, 16),
						Size = UDim2.fromOffset(14, 14),
						ImageColor3 = Theme.TextDim,
						Transparency = 0.1,
					},
					{
						Type = "TextLabel",
						Text = "Custom Container",
						Position = UDim2.fromOffset(36, 8),
						Size = UDim2.fromOffset(260, 14),
						Font = "Medium",
						TextSize = 12,
						TextColor3 = Theme.Text,
					},
					{
						Type = "TextLabel",
						Text = "Built with Children and Build(container)",
						Position = UDim2.fromOffset(36, 23),
						Size = UDim2.fromOffset(290, 14),
						Font = "Regular",
						TextSize = 10,
						TextColor3 = Theme.TextDim,
						Transparency = 0.45,
					},
				},
				Build = function(container)
					local verLabel = Instance.new("TextLabel")
					verLabel.AnchorPoint = Vector2.new(1, 0.5)
					verLabel.Position = UDim2.new(1, -14, 0.5, 0)
					verLabel.Size = UDim2.fromOffset(64, 14)
					verLabel.BackgroundTransparency = 1
					verLabel.BorderSizePixel = 0
					verLabel.Text = "v0.1 Beta"
					verLabel.Font = Theme.FontMedium
					verLabel.TextSize = 10
					verLabel.TextColor3 = Theme.TextDim
					verLabel.TextTransparency = 0.45
					verLabel.TextXAlignment = Enum.TextXAlignment.Right
					verLabel.ZIndex = 3
					verLabel.Parent = container
				end,
			})

			local controlSection = docTab:CreateSection("Interactive Controls")
			controlSection:CreateToggle({
				Name = "Toggle (Default Off)",
				Description = "Enable or disable boolean state",
				Default = false,
				Visible = true,
				Callback = function() end,
			})
			controlSection:CreateToggle({
				Name = "Toggle (Default On)",
				Description = "Pre-enabled toggle example",
				Default = true,
				Visible = true,
				Callback = function() end,
			})
			controlSection:CreateCheckbox({
				Name = "Circular Checkbox",
				Description = "Toggle circular selection state",
				Default = true,
				Visible = true,
				Callback = function() end,
			})
			controlSection:CreateSlider({
				Name = "Integer Slider",
				Description = "Adjust whole number value (0 - 100)",
				Min = 0,
				Max = 100,
				Default = 50,
				Increment = 1,
				Visible = true,
				Callback = function() end,
			})
			controlSection:CreateSlider({
				Name = "Decimal Slider",
				Description = "Adjust precision multiplier (0.5 - 5.0)",
				Min = 0.5,
				Max = 5.0,
				Default = 1.5,
				Increment = 0.25,
				Visible = true,
				Callback = function() end,
			})
			controlSection:CreateInput({
				Name = "Input Box",
				Description = "Enter custom text value",
				Placeholder = "Type value...",
				Default = "",
				Visible = true,
				Callback = function() end,
			})
			controlSection:CreateButton({
				Name = "Button",
				Description = "Run immediate action once",
				Visible = true,
				Callback = function() end,
			})

			local selectionSection = docTab:CreateSection("Selection & Lists")
			selectionSection:CreateDropdown({
				Name = "Dropdown (Single Select)",
				Description = "Select 1 option with internal search",
				Options = { "Standard", "Fast", "Stealth", "Turbo", "Balanced" },
				Default = "Standard",
				Visible = true,
				Callback = function() end,
			})
			selectionSection:CreateMultiDropdown({
				Name = "Multi Dropdown (Multi Select)",
				Description = "Select multiple options with search",
				Options = { "Player", "Visual", "Combat", "Utility", "World" },
				Default = { "Player", "Visual" },
				Visible = true,
				Callback = function() end,
			})
			selectionSection:CreateList({
				Name = "Searchable List",
				Items = { "Alpha", "Beta", "Gamma", "Delta", "Epsilon" },
				Default = "Alpha",
				Searchable = true,
				Height = 136,
				Visible = true,
				Callback = function() end,
			})

			local notifySection = docTab:CreateSection("Notifications")
			notifySection:CreateButton({
				Name = "Notify (Info)",
				Description = "Trigger Info toast via Window:Notify",
				Visible = true,
				Callback = function()
					win:Notify({
						Title = "Nocturn Info",
						Desc = "Connected SetNotify & Notify notification",
						Type = "Info",
						Duration = 4,
					})
				end,
			})
			notifySection:CreateButton({
				Name = "Notify (Success)",
				Description = "Trigger Success toast via Library:Notify",
				Visible = true,
				Callback = function()
					Library:Notify({
						Title = "Success",
						Desc = "Operation completed cleanly",
						Type = "Success",
						Duration = 4,
					})
				end,
			})

			local systemSection = docTab:CreateSection("System")
			systemSection:CreateButton({
				Name = "Destroy Gui",
				Description = "Close and remove Nocturn UI completely",
				Visible = true,
				Callback = function()
					win:Destroy()
				end,
			})
		end
	end

	function Library._scheduleDefaultUI()
		if task and type(task.defer) == "function" then
			task.defer(function()
				pcall(launchDefaultUI)
			end)
		else
			pcall(launchDefaultUI)
		end
	end

	Context.Library = Library
	return Library
end
