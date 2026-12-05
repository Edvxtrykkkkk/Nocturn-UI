-- Nocturn UI | Core Theme Module
return function(Context: { [string]: any })
	local fontRegular: Enum.Font = Enum.Font.Gotham
	do
		local ok, fontEnum = pcall(function()
			return (Enum.Font :: any)["BuilderSans"]
		end)
		if ok and typeof(fontEnum) == "EnumItem" then
			fontRegular = fontEnum :: Enum.Font
		end
	end

	local fontMedium: Enum.Font = Enum.Font.GothamMedium
	do
		local ok, fontEnum = pcall(function()
			return (Enum.Font :: any)["BuilderSansMedium"]
		end)
		if ok and typeof(fontEnum) == "EnumItem" then
			fontMedium = fontEnum :: Enum.Font
		end
	end

	local Theme = {
		Background = Color3.fromRGB(0, 0, 0),
		Track = Color3.fromRGB(24, 24, 24),
		SearchBox = Color3.fromRGB(24, 24, 24),
		ControlBg = Color3.fromRGB(24, 24, 24),
		RowHover = Color3.fromRGB(19, 19, 21),
		InputFocusBg = Color3.fromRGB(30, 30, 32),
		Card = Color3.fromRGB(14, 14, 14),
		DropdownCard = Color3.fromRGB(16, 16, 18),
		DropdownCardStroke = Color3.fromRGB(32, 32, 36),
		Line = Color3.fromRGB(18, 18, 18),
		Stroke = Color3.fromRGB(17, 17, 18),
		StrokeFocus = Color3.fromRGB(58, 58, 64),
		Text = Color3.fromRGB(255, 255, 255),
		TextDim = Color3.fromRGB(212, 212, 212),
		Placeholder = Color3.fromRGB(65, 65, 65),
		Handle = Color3.fromRGB(84, 84, 84),
		HintHeading = Color3.fromRGB(165, 165, 170),
		Accent = Color3.fromRGB(255, 255, 255),
		CheckboxColor = Color3.fromRGB(195, 195, 200),
		ToggleOffTrack = Color3.fromRGB(28, 28, 30),
		ToggleActiveTrack = Color3.fromRGB(84, 84, 84),
		SliderTrackBg = Color3.fromRGB(20, 20, 22),
		SliderFill = Color3.fromRGB(68, 68, 72),
		SliderFillActive = Color3.fromRGB(115, 115, 122),
		SliderTick = Color3.fromRGB(38, 38, 42),
		SliderKnobBg = Color3.fromRGB(16, 16, 18),
		PageBg = Color3.fromRGB(45, 45, 48),
		ScrollBg = Color3.fromRGB(35, 35, 35),
		FontRegular = fontRegular,
		FontMedium = fontMedium,
		TitleSize = 14,
		TextSize = 12,
		DescSize = 10,
		InputSize = 11,
		SearchSize = 12,
		WindowWidth = 440,
		WindowHeight = 320,
		TrackHeight = 16,
		PageHeight = 304,
		BottombarHeight = 52,
		CardWidth = 420,
		LineWidth = 400,
		RowHeight = 40,
		FeatureRowHeight = 42,
		FeatureDescRowHeight = 46,
		DropdownOptionHeight = 30,
		CornerWindow = 12,
		CornerTrack = 12,
		CornerDrag = 2,
		CornerSearch = 12,
		CornerBack = 12,
		CornerCard = 8,
		CornerControl = 5,
		CornerCheckbox = 5,
		StrokeThickness = 0.5,
		ShadowBlur = 12,
		ShadowTransparency = 0.5,
		ShadowOffset = UDim2.fromOffset(0, 4),
		NavHomeDuration = 0.25,
		NavTabDuration = 0.15,
		ControlDuration = 0.15,
		WindowOpenDuration = 0.3,
		WindowCloseDuration = 0.25,
		EasingStyle = Enum.EasingStyle.Quint,
		EasingDirection = Enum.EasingDirection.Out,
		DefaultTitle = "Nocturn",
		NamePrefix = "_nocturn_",
		NameLength = 32,
		Charset = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_",
	}

	Context.Theme = Theme
	return Theme
end
