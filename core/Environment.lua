-- Nocturn UI | Core Environment Module
return function(Context: { [string]: any })
	local function getServiceSafe(serviceName: string): any
		local ok, svc = pcall(game.GetService, game, serviceName)
		if ok and typeof(svc) == "Instance" then
			return svc
		end
		return nil
	end

	Context.TweenService = Context.TweenService or getServiceSafe("TweenService")
	Context.UserInputService = Context.UserInputService or getServiceSafe("UserInputService")
	Context.GuiService = Context.GuiService or getServiceSafe("GuiService")
	Context.TextService = Context.TextService or getServiceSafe("TextService")
	Context.Players = Context.Players or getServiceSafe("Players")

	local function getGenv(): { [any]: any }?
		local ok, fn = pcall(function()
			return (getgenv :: any)
		end)
		if ok and type(fn) == "function" then
			local okRes, envTbl = pcall(fn)
			if okRes and type(envTbl) == "table" then
				return envTbl
			end
		end
		return nil
	end

	local executorEnv: { [any]: any }? = nil
	do
		local ok, envTbl = pcall(function()
			if type(getfenv) == "function" then
				return getfenv(0)
			end
			return nil
		end)
		if ok and type(envTbl) == "table" then
			executorEnv = envTbl
		end
	end

	local function getHiddenGui(): (boolean, Instance?)
		local okGethui, gethuiFn = pcall(function()
			return (gethui :: any)
		end)
		if okGethui and type(gethuiFn) == "function" then
			local okRes, gui = pcall(gethuiFn)
			if okRes and typeof(gui) == "Instance" then
				return true, gui
			end
		end

		local okHidden, hiddenFn = pcall(function()
			return (get_hidden_gui :: any)
		end)
		if okHidden and type(hiddenFn) == "function" then
			local okRes, gui = pcall(hiddenFn)
			if okRes and typeof(gui) == "Instance" then
				return true, gui
			end
		end

		return false, nil
	end

	local function getCoreGui(): (boolean, Instance?)
		local coreGui = getServiceSafe("CoreGui")
		if typeof(coreGui) == "Instance" then
			return true, coreGui
		end
		return false, nil
	end

	local function getLocalPlayerGui(): Instance?
		local players = Context.Players or getServiceSafe("Players")
		if typeof(players) == "Instance" then
			local localPlayer = (players :: Players).LocalPlayer
			if localPlayer then
				local playerGui = localPlayer:FindFirstChildOfClass("PlayerGui")
				if playerGui then
					return playerGui
				end
				local okWait, waited = pcall(function()
					return localPlayer:WaitForChild("PlayerGui", 2)
				end)
				if okWait and typeof(waited) == "Instance" then
					return waited
				end
			end
		end
		return nil
	end

	local function resolveHost(): Instance?
		local okHidden, hiddenGui = getHiddenGui()
		if okHidden and typeof(hiddenGui) == "Instance" then
			return hiddenGui
		end
		local okCore, coreGui = getCoreGui()
		if okCore and typeof(coreGui) == "Instance" then
			return coreGui
		end
		return getLocalPlayerGui()
	end

	local function safeTableGet(tableValue: any, key: any): any
		if type(tableValue) ~= "table" then
			return nil
		end
		local ok, val = pcall(function()
			return tableValue[key]
		end)
		if ok then
			return val
		end
		return nil
	end

	local function safeTableSet(tableValue: any, key: any, value: any): boolean
		if type(tableValue) ~= "table" then
			return false
		end
		local ok = pcall(function()
			tableValue[key] = value
		end)
		return ok
	end

	local Environment = {
		Host = resolveHost(),
		ExecutorEnv = executorEnv,
		ResolveHost = resolveHost,
		ResolvePlayerGui = getLocalPlayerGui,
		GetGenv = getGenv,
		GetHiddenGui = getHiddenGui,
		GetCoreGui = getCoreGui,
		GetLocalPlayerGui = getLocalPlayerGui,
		SafeTableGet = safeTableGet,
		SafeTableSet = safeTableSet,
	}

	Context.Environment = Environment
	return Environment
end
