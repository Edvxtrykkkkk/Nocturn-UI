-- Nocturn UI | Core Utilities Module
return function(Context: { [string]: any })
	local Services = Context.Services
	local Environment = Context.Environment
	local Theme = Context.Theme

	local TweenService = Services.TweenService or Environment.GetService("TweenService")

	local function resolveFont(primary: string, fallback: Enum.Font): Enum.Font
		local ok, fontEnum = pcall(function()
			return (Enum.Font :: any)[primary]
		end)
		if ok and typeof(fontEnum) == "EnumItem" then
			return fontEnum :: Enum.Font
		end
		return fallback
	end

	local function generateName(): string
		local chars = {}
		local len = #Theme.Charset
		for i = 1, Theme.NameLength do
			local idx = math.random(1, len)
			chars[i] = string.sub(Theme.Charset, idx, idx)
		end
		return Theme.NamePrefix .. table.concat(chars)
	end

	local function safeCall(fn: any, ...: any): (boolean, ...any)
		if type(fn) ~= "function" then
			return false
		end
		local results = { pcall(fn, ...) }
		if not results[1] then
			warn("[Nocturn] Callback error: " .. tostring(results[2]))
			return false
		end
		return table.unpack(results)
	end

	local function create(className: string, props: { [string]: any }?, parent: Instance?): Instance?
		local okNew, instance = pcall(Instance.new, className)
		if not okNew or typeof(instance) ~= "Instance" then
			warn("[Nocturn] Failed to create '" .. tostring(className) .. "': " .. tostring(instance))
			return nil
		end

		local instAny: any = instance
		local okName, errName = pcall(function()
			instAny.Name = generateName()
		end)
		if not okName then
			warn("[Nocturn] Failed to set Name on '" .. className .. "': " .. tostring(errName))
		end

		local targetParent = parent
		if type(props) == "table" then
			for key, value in pairs(props) do
				if key == "Parent" then
					if targetParent == nil then
						targetParent = value
					end
				else
					local okProp, errProp = pcall(function()
						instAny[key] = value
					end)
					if not okProp then
						warn("[Nocturn] Failed to set '" .. tostring(key) .. "' on '" .. className .. "': " .. tostring(errProp))
					end
				end
			end
		end

		if targetParent ~= nil then
			local okParent, errParent = pcall(function()
				instAny.Parent = targetParent
			end)
			if not okParent then
				warn("[Nocturn] Failed to set Parent on '" .. className .. "': " .. tostring(errParent))
				pcall(function()
					instance:Destroy()
				end)
				return nil
			end
		end

		return instance
	end

	local function addCorner(parent: Instance?, radius: number): Instance?
		if not parent then
			return nil
		end
		local u = UDim.new(0, radius)
		local corner = create("UICorner", {
			CornerRadius = u,
		}, parent)
		if corner then
			local cornerAny: any = corner
			pcall(function()
				cornerAny.TopLeftRadius = u
				cornerAny.TopRightRadius = u
				cornerAny.BottomLeftRadius = u
				cornerAny.BottomRightRadius = u
			end)
		end
		return corner
	end

	local function addTrackCorner(parent: Instance?, topRadius: number): Instance?
		if not parent then
			return nil
		end
		local corner = create("UICorner", {
			CornerRadius = UDim.new(0, 0),
		}, parent)
		if corner then
			local cornerAny: any = corner
			pcall(function()
				cornerAny.TopLeftRadius = UDim.new(0, topRadius)
				cornerAny.TopRightRadius = UDim.new(0, topRadius)
				cornerAny.BottomLeftRadius = UDim.new(0, 0)
				cornerAny.BottomRightRadius = UDim.new(0, 0)
			end)
		end
		return corner
	end

	local function addBottomCorner(parent: Instance?, bottomRadius: number): Instance?
		if not parent then
			return nil
		end
		local corner = create("UICorner", {
			CornerRadius = UDim.new(0, bottomRadius),
		}, parent)
		if corner then
			local cornerAny: any = corner
			pcall(function()
				cornerAny.TopLeftRadius = UDim.new(0, 0)
				cornerAny.TopRightRadius = UDim.new(0, 0)
				cornerAny.BottomLeftRadius = UDim.new(0, bottomRadius)
				cornerAny.BottomRightRadius = UDim.new(0, bottomRadius)
			end)
		end
		return corner
	end

	local function addStroke(parent: Instance?, strokeColor: Color3?): Instance?
		if not parent then
			return nil
		end
		return create("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Color = strokeColor or Theme.Stroke,
			Enabled = true,
			LineJoinMode = Enum.LineJoinMode.Round,
			Thickness = Theme.StrokeThickness,
			Transparency = 0,
		}, parent)
	end

	local function addShadow(parent: Instance?): Instance?
		if not parent then
			return nil
		end
		local okNew, shadow = pcall(Instance.new, "UIShadow")
		if not okNew or typeof(shadow) ~= "Instance" then
			return nil
		end
		local shadowAny: any = shadow
		pcall(function()
			shadowAny.Name = generateName()
			shadowAny.ZIndex = -1
			shadowAny.BlurRadius = UDim.new(0, Theme.ShadowBlur)
			shadowAny.Color = Theme.Background
			shadowAny.Enabled = true
			shadowAny.Offset = Theme.ShadowOffset
			shadowAny.Spread = UDim2.fromScale(0, 0)
			shadowAny.Transparency = Theme.ShadowTransparency
			shadowAny.Parent = parent
		end)
		return shadow
	end

	local function playTween(
		instance: Instance?,
		duration: number,
		props: { [string]: any },
		tweenRegistry: { Tween }?
	): Tween?
		if not instance or not TweenService then
			return nil
		end
		local info = TweenInfo.new(duration, Theme.EasingStyle, Theme.EasingDirection)
		local ok, tw = pcall(function()
			return TweenService:Create(instance, info, props)
		end)
		if not ok or not tw then
			warn("[Nocturn] Tween creation failed: " .. tostring(tw))
			return nil
		end
		if tweenRegistry then
			table.insert(tweenRegistry, tw)
		end
		pcall(function()
			tw:Play()
		end)
		return tw
	end

	local function formatNumber(value: number, increment: number): string
		if increment >= 1 and math.floor(increment) == increment then
			return tostring(math.round(value))
		end
		local incStr = tostring(increment)
		local dotPos = string.find(incStr, ".", 1, true)
		local decimals = 0
		if dotPos then
			decimals = #incStr - dotPos
		end
		return string.format("%." .. tostring(decimals) .. "f", value)
	end

	local function snapNumber(raw: number, minVal: number, maxVal: number, inc: number): number
		local steps = math.round((raw - minVal) / inc)
		local snapped = math.clamp(minVal + steps * inc, minVal, maxVal)
		return tonumber(formatNumber(snapped, inc)) or snapped
	end

	local function clearArray(arr: { any })
		for i = #arr, 1, -1 do
			arr[i] = nil
		end
	end

	local function clearDict(dict: { [any]: any })
		for k in pairs(dict) do
			dict[k] = nil
		end
	end

	local Utilities = {
		ResolveFont = resolveFont,
		GenerateName = generateName,
		SafeCall = safeCall,
		Create = create,
		AddCorner = addCorner,
		AddTrackCorner = addTrackCorner,
		AddBottomCorner = addBottomCorner,
		AddStroke = addStroke,
		AddShadow = addShadow,
		PlayTween = playTween,
		FormatNumber = formatNumber,
		SnapNumber = snapNumber,
		ClearArray = clearArray,
		ClearDict = clearDict,
	}

	Context.Utilities = Utilities
	return Utilities
end
