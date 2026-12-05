-- Nocturn UI | UI BaseUI Module
return function(Context: { [string]: any })
	local Environment = Context.Environment
	local Utilities = Context.Utilities
	local Cleanup = Context.Cleanup
	local Theme = Context.Theme
	local Icons = Context.Icons

	local create = Utilities.Create
	local addCorner = Utilities.AddCorner
	local addTrackCorner = Utilities.AddTrackCorner
	local addBottomCorner = Utilities.AddBottomCorner
	local addStroke = Utilities.AddStroke
	local addShadow = Utilities.AddShadow

	local function buildBaseUI(parentHost: Instance?, titleText: string)
		local targetHost = parentHost
		if not targetHost then
			targetHost = Environment.ResolveHost()
		end
		local screenGui = create("ScreenGui", {
			DisplayOrder = 999,
			Enabled = true,
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		}, targetHost) :: ScreenGui

		if not screenGui or not screenGui.Parent then
			local fallbackGui = Environment.ResolvePlayerGui()
			if fallbackGui then
				if screenGui then
					local okAttach = pcall(function()
						screenGui.Parent = fallbackGui
					end)
					if not okAttach or not screenGui.Parent then
						pcall(function()
							screenGui:Destroy()
						end)
						screenGui = create("ScreenGui", {
							DisplayOrder = 999,
							Enabled = true,
							IgnoreGuiInset = true,
							ResetOnSpawn = false,
							ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
						}, fallbackGui) :: ScreenGui
					end
				else
					screenGui = create("ScreenGui", {
						DisplayOrder = 999,
						Enabled = true,
						IgnoreGuiInset = true,
						ResetOnSpawn = false,
						ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
					}, fallbackGui) :: ScreenGui
				end
			end
		end

		if screenGui then
			pcall(function()
				screenGui:SetAttribute(Cleanup.INSTANCE_ATTR, true)
			end)
		end

		local mainFrame = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(Theme.WindowWidth, Theme.WindowHeight),
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = 0,
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			Active = true,
			ZIndex = 1,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, screenGui) :: Frame
		addCorner(mainFrame, Theme.CornerWindow)
		addShadow(mainFrame)

		local track = create("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(Theme.WindowWidth, Theme.TrackHeight),
			Position = UDim2.fromScale(0, 0),
			Rotation = 0,
			BackgroundColor3 = Theme.Track,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = true,
			Active = true,
			ZIndex = 2,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, mainFrame) :: Frame
		addTrackCorner(track, Theme.CornerTrack)

		local dragHandle = create("ImageButton", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(45, 4),
			Position = UDim2.fromScale(0.5, 0.5),
			Rotation = 0,
			BackgroundColor3 = Theme.Handle,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Visible = true,
			Active = true,
			ZIndex = 2,
			LayoutOrder = 0,
			AutoButtonColor = false,
			Image = "",
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Stretch,
			BorderColor3 = Theme.Background,
		}, track) :: ImageButton
		addCorner(dragHandle, Theme.CornerDrag)

		local bottombar = create("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Size = UDim2.fromOffset(Theme.WindowWidth, Theme.BottombarHeight),
			Position = UDim2.fromScale(0, 1),
			Rotation = 0,
			BackgroundColor3 = Theme.Background,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Visible = true,
			Active = false,
			ZIndex = 3,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, mainFrame) :: Frame
		addBottomCorner(bottombar, Theme.CornerWindow)

		create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Theme.Background),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.42, 0.35),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}, bottombar)

		local searchBox = create("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(260, 24),
			Position = UDim2.new(0.5, 0, 1, -10),
			Rotation = 0,
			BackgroundColor3 = Theme.SearchBox,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = false,
			Visible = true,
			Active = false,
			ZIndex = 2,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, bottombar) :: Frame
		local searchStroke = addStroke(searchBox) :: UIStroke?
		addCorner(searchBox, Theme.CornerSearch)
		addShadow(searchBox)

		local inputSearch = create("TextBox", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(228, 24),
			Position = UDim2.fromOffset(24, 0),
			Rotation = 0,
			BackgroundColor3 = Theme.Text,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = true,
			Active = true,
			ZIndex = 2,
			LayoutOrder = 0,
			Text = "",
			TextColor3 = Theme.TextDim,
			TextSize = Theme.SearchSize,
			TextScaled = false,
			TextWrapped = false,
			TextTransparency = 0,
			Font = Theme.FontMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			RichText = false,
			PlaceholderText = "Enter search....",
			PlaceholderColor3 = Theme.Placeholder,
			TextEditable = true,
			ClearTextOnFocus = false,
			MultiLine = false,
			ClipsDescendants = true,
			BorderColor3 = Theme.Background,
		}, searchBox) :: TextBox

		create("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(14, 14),
			Position = UDim2.new(0, 5, 0.5, 0),
			Rotation = 0,
			BackgroundColor3 = Theme.Text,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = true,
			Active = false,
			ZIndex = 2,
			LayoutOrder = 0,
			Image = Icons.Get("search"),
			ImageTransparency = 0.5,
			ScaleType = Enum.ScaleType.Fit,
			BorderColor3 = Theme.Background,
		}, searchBox)

		local homeFrame = create("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(Theme.WindowWidth, Theme.PageHeight),
			Position = UDim2.fromOffset(0, Theme.TrackHeight),
			Rotation = 0,
			BackgroundColor3 = Theme.PageBg,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = true,
			Active = false,
			ZIndex = 1,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, mainFrame) :: Frame

		local titleLabel = create("TextLabel", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(84, 14),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromOffset(12, 10),
			Rotation = 0,
			BackgroundColor3 = Theme.Text,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = true,
			Active = false,
			ZIndex = 1,
			LayoutOrder = 0,
			Text = titleText,
			TextColor3 = Theme.Text,
			TextSize = Theme.TitleSize,
			TextScaled = false,
			TextWrapped = false,
			TextTransparency = 0,
			Font = Theme.FontRegular,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			RichText = false,
			BorderColor3 = Theme.Background,
		}, homeFrame) :: TextLabel

		local homeScrolling = create("ScrollingFrame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(Theme.WindowWidth, 266),
			Position = UDim2.fromOffset(0, 38),
			Rotation = 0,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 0,
			BackgroundColor3 = Theme.ScrollBg,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = true,
			Active = true,
			ZIndex = 1,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, homeFrame) :: ScrollingFrame

		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}, homeScrolling)

		create("UIPadding", {
			PaddingBottom = UDim.new(0, 50),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 0),
		}, homeScrolling)

		local homeCard = create("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(Theme.CardWidth, 0),
			Position = UDim2.fromOffset(10, 0),
			Rotation = 0,
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			Active = false,
			ZIndex = 1,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, homeScrolling) :: Frame
		addCorner(homeCard, Theme.CornerCard)

		local contentFrame = create("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(Theme.WindowWidth, Theme.PageHeight),
			Position = UDim2.fromOffset(0, Theme.TrackHeight),
			Rotation = 0,
			BackgroundColor3 = Theme.PageBg,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			Active = false,
			ZIndex = 1,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, mainFrame) :: Frame

		local namePage = create("TextLabel", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(84, 24),
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromOffset(42, 10),
			Rotation = 0,
			BackgroundColor3 = Theme.Text,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = true,
			Active = false,
			ZIndex = 1,
			LayoutOrder = 0,
			Text = "",
			TextColor3 = Theme.Text,
			TextSize = Theme.TitleSize,
			TextScaled = false,
			TextWrapped = false,
			TextTransparency = 0,
			Font = Theme.FontRegular,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			RichText = false,
			BorderColor3 = Theme.Background,
		}, contentFrame) :: TextLabel

		local backBtn = create("TextButton", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(24, 24),
			Position = UDim2.fromOffset(10, 10),
			Rotation = 0,
			BackgroundColor3 = Theme.Card,
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Visible = false,
			Active = true,
			ZIndex = 1,
			LayoutOrder = 0,
			Text = "",
			TextColor3 = Theme.Text,
			TextSize = Theme.TextSize,
			TextScaled = false,
			TextWrapped = false,
			TextTransparency = 0,
			Font = Theme.FontMedium,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			RichText = false,
			AutoButtonColor = false,
			BorderColor3 = Theme.Background,
		}, contentFrame) :: TextButton
		addCorner(backBtn, Theme.CornerBack)

		create("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.new(0.5, -1, 0.5, 0),
			Rotation = 0,
			BackgroundColor3 = Theme.Text,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Visible = true,
			Active = false,
			ZIndex = 2,
			LayoutOrder = 0,
			Image = Icons.Get("chevronLeft"),
			ImageTransparency = 0,
			ScaleType = Enum.ScaleType.Fit,
			BorderColor3 = Theme.Background,
		}, backBtn)

		local contentScrolling = create("ScrollingFrame", {
			AnchorPoint = Vector2.new(0, 0),
			Size = UDim2.fromOffset(Theme.WindowWidth, 260),
			Position = UDim2.fromOffset(0, 44),
			Rotation = 0,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollBarThickness = 0,
			BackgroundColor3 = Theme.ScrollBg,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = true,
			Active = true,
			ZIndex = 1,
			LayoutOrder = 0,
			BorderColor3 = Theme.Background,
		}, contentFrame) :: ScrollingFrame

		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 5),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
		}, contentScrolling)

		create("UIPadding", {
			PaddingBottom = UDim.new(0, 50),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 0),
		}, contentScrolling)

		return {
			ScreenGui = screenGui,
			MainFrame = mainFrame,
			Track = track,
			DragHandle = dragHandle,
			Bottombar = bottombar,
			SearchBox = searchBox,
			SearchStroke = searchStroke,
			InputSearch = inputSearch,
			HomeFrame = homeFrame,
			TitleLabel = titleLabel,
			HomeScrolling = homeScrolling,
			HomeCard = homeCard,
			ContentFrame = contentFrame,
			NamePage = namePage,
			BackBtn = backBtn,
			ContentScrolling = contentScrolling,
		}
	end

	local BaseUI = setmetatable({
		Build = buildBaseUI,
	}, {
		__call = function(_, parentHost: Instance?, titleText: string)
			return buildBaseUI(parentHost, titleText)
		end,
	})

	Context.BaseUI = BaseUI
	return BaseUI
end
