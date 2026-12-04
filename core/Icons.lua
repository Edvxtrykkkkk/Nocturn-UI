-- Nocturn UI | Core Icons Module
return function(Context: { [string]: any })
	local Icon = {
		open = "rbxassetid://100744567525223",
		logo = "rbxassetid://122926744824622",
		arrowLeft = "rbxassetid://92473583511724",
		arrowRight = "rbxassetid://73780377692148",
		arrowUp = "rbxassetid://117796781690923",
		arrowDown = "rbxassetid://136612013728069",
		close = "rbxassetid://110786993356448",
		minimal = "rbxassetid://118026365011536",
		maximize = "rbxassetid://134243273101015",
		search = "rbxassetid://121018724060431",
		checklist = "rbxassetid://93898873302694",
		code = "rbxassetid://76469526004628",
		clear = "rbxassetid://115818216820315",
		copy = "rbxassetid://78979572434545",
		click = "rbxassetid://107150227368485",
		check = "rbxassetid://93898873302694",
		minus = "rbxassetid://118026365011536",
		power = "rbxassetid://96479131758775",
		chevronUp = "rbxassetid://122444883127455",
		chevronDown = "rbxassetid://134243273101015",
		chevronLeft = "rbxassetid://73780377692148",
		chevronRight = "rbxassetid://92473583511724",
		x = "rbxassetid://110786993356448",
		globe = "rbxassetid://114238209622913",
		userRoundPen = "rbxassetid://108155244324878",
		ellipsisVertical = "rbxassetid://117978708573781",
		component = "rbxassetid://110027788875080",
		discord = "rbxassetid://109798031608756",
		decrease = "rbxassetid://139953983876976",
		increase = "rbxassetid://132169295529879",
	}

	local function resolveIcon(value: any): string
		if type(value) == "string" then
			if string.sub(value, 1, 13) == "rbxassetid://" then
				return value
			end
			local mapped = (Icon :: any)[value]
			if type(mapped) == "string" and mapped ~= "" then
				return mapped
			end
		end
		return Icon.component
	end

	local Icons = setmetatable({
		Get = resolveIcon,
		Resolve = resolveIcon,
		Table = Icon,
	}, {
		__index = Icon,
	})

	Context.Icons = Icons
	return Icons
end
