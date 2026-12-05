-- Nocturn UI | Core Environment Module
return function(Context)
	local function resolveHost()
		local okCore, coreGui = pcall(game.GetService, game, "CoreGui")
		if okCore and typeof(coreGui) == "Instance" then
			return coreGui
		end
		local okPlayers, players = pcall(game.GetService, game, "Players")
		if okPlayers and players and players.LocalPlayer then
			local playerGui = players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if playerGui then
				return playerGui
			end
		end
		return nil
	end

	local Environment = {
		Host = resolveHost(),
		ResolveHost = resolveHost,
		SafeTableGet = function(tableValue, key)
			if type(tableValue) ~= "table" then return nil end
			return tableValue[key]
		end,
		SafeTableSet = function(tableValue, key, value)
			if type(tableValue) ~= "table" then return false end
			tableValue[key] = value
			return true
		end,
	}
	Context.Environment = Environment
	return Environment
end
