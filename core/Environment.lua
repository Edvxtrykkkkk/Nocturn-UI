-- Nocturn UI | Core Environment Module
return function(Context: { [string]: any })
	local Players = Context.Players or game:GetService("Players")
	local UserInputService = Context.UserInputService or game:GetService("UserInputService")
	local TweenService = Context.TweenService or game:GetService("TweenService")
	local GuiService = Context.GuiService or game:GetService("GuiService")

	Context.Players = Players
	Context.UserInputService = UserInputService
	Context.TweenService = TweenService
	Context.GuiService = GuiService

	local okEnv, envResult = pcall(getfenv)
	local executorEnv: any = {}
	if okEnv and type(envResult) == "table" then
		executorEnv = envResult
	end
	Context.executorEnv = executorEnv

	local function safeTableGet(tbl: any, key: string): any
		if type(tbl) ~= "table" then
			return nil
		end
		local ok, val = pcall(function()
			return tbl[key]
		end)
		if ok then
			return val
		end
		local okRaw, rawVal = pcall(rawget, tbl, key)
		if okRaw then
			return rawVal
		end
		return nil
	end

	local function safeTableSet(tbl: any, key: string, val: any)
		if type(tbl) ~= "table" then
			return
		end
		local ok = pcall(function()
			tbl[key] = val
		end)
		if not ok then
			pcall(rawset, tbl, key, val)
		end
	end

	local function getGenv(): any
		local getgenvFn = safeTableGet(executorEnv, "getgenv")
		if type(getgenvFn) == "function" then
			local okGenv, genv = pcall(getgenvFn)
			if okGenv and type(genv) == "table" then
				return genv
			end
		end
		return nil
	end

	local function getExecutorFunction(fnName: string): any
		local direct = safeTableGet(executorEnv, fnName)
		if type(direct) == "function" then
			return direct
		end
		local genv = getGenv()
		if type(genv) == "table" then
			local fn = safeTableGet(genv, fnName)
			if type(fn) == "function" then
				return fn
			end
		end
		return nil
	end

	local function getHiddenGui(): (boolean, any)
		local getHiddenUi = getExecutorFunction("gethui") or getExecutorFunction("get_hidden_gui")
		if type(getHiddenUi) == "function" then
			return pcall(getHiddenUi)
		end
		return false, nil
	end

	local function getCoreGui(): (boolean, any)
		return pcall(function()
			return game:GetService("CoreGui")
		end)
	end

	local function getLocalPlayerGui(): Instance?
		local okLp, lp = pcall(function()
			return Players.LocalPlayer
		end)
		if okLp and lp then
			local okPg, pg = pcall(function()
				return lp:FindFirstChildOfClass("PlayerGui")
			end)
			if okPg and typeof(pg) == "Instance" then
				return pg
			end
		end
		return nil
	end

	local function canParentGui(container: Instance?): boolean
		if typeof(container) ~= "Instance" then
			return false
		end
		local okLayer, isLayer = pcall(function()
			return container:IsA("LayerCollector")
		end)
		if okLayer and isLayer then
			return false
		end
		local okNew, probe = pcall(Instance.new, "ScreenGui")
		if not okNew or typeof(probe) ~= "Instance" then
			return false
		end
		local okParent = pcall(function()
			probe.Parent = container
		end)
		pcall(function()
			probe:Destroy()
		end)
		return okParent
	end

	local function resolvePlayerGui(): Instance?
		local okPlayer, playerGui = pcall(function()
			local player = Players.LocalPlayer
			if not player then
				Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
				player = Players.LocalPlayer
			end
			if not player then
				return nil
			end
			return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
		end)
		if okPlayer and typeof(playerGui) == "Instance" then
			return playerGui
		end
		if not okPlayer then
			warn("[Nocturn] Failed to resolve PlayerGui: " .. tostring(playerGui))
		end
		return nil
	end

	local function resolveHost(): Instance?
		if not game:IsLoaded() then
			pcall(function()
				game.Loaded:Wait()
			end)
		end

		local getHiddenUi = getExecutorFunction("gethui") or getExecutorFunction("get_hidden_gui")
		if type(getHiddenUi) == "function" then
			local ok, hidden = pcall(getHiddenUi)
			if ok and typeof(hidden) == "Instance" and canParentGui(hidden) then
				return hidden
			elseif not ok then
				warn("[Nocturn] Failed to resolve hidden GUI: " .. tostring(hidden))
			end
		end

		local okCore, coreGui = getCoreGui()
		if okCore and typeof(coreGui) == "Instance" and canParentGui(coreGui) then
			return coreGui
		elseif not okCore then
			warn("[Nocturn] Failed to resolve CoreGui: " .. tostring(coreGui))
		end

		local playerGui = resolvePlayerGui()
		if playerGui then
			return playerGui
		end

		warn("[Nocturn] Failed to resolve any GUI host")
		return nil
	end

	local host = resolveHost()

	local Environment = {
		ExecutorEnv = executorEnv,
		Host = host,
		SafeTableGet = safeTableGet,
		SafeTableSet = safeTableSet,
		GetGenv = getGenv,
		GetExecutorFunction = getExecutorFunction,
		GetHiddenGui = getHiddenGui,
		GetCoreGui = getCoreGui,
		GetLocalPlayerGui = getLocalPlayerGui,
		CanParentGui = canParentGui,
		ResolvePlayerGui = resolvePlayerGui,
		ResolveHost = resolveHost,
		DestroyExistingInstances = function(primaryHost: Instance?)
			if Context.Cleanup and type(Context.Cleanup.DestroyExistingInstances) == "function" then
				Context.Cleanup.DestroyExistingInstances(primaryHost)
			end
		end,
	}

	Context.Environment = Environment
	return Environment
end
