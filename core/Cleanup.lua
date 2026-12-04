-- Nocturn UI | Core Cleanup Module
return function(Context: { [string]: any })
	local Environment = Context.Environment

	local INSTANCE_ATTR = "__nocturn_instance"
	local ENV_CLEANUP_KEY = "__nocturn_cleanup"

	local function getRegistries(): { any }
		local list: { any } = {}
		local seen: { [any]: boolean } = {}
		local function push(tbl: any)
			if type(tbl) == "table" and not seen[tbl] then
				seen[tbl] = true
				table.insert(list, tbl)
			end
		end

		local genvTbl = Environment.GetGenv()
		if type(genvTbl) == "table" then
			push(genvTbl)
		end
		push(Environment.ExecutorEnv)
		local okShared, sharedTbl = pcall(function()
			return shared
		end)
		if okShared then
			push(sharedTbl)
		end
		local okG, gTbl = pcall(function()
			return _G
		end)
		if okG then
			push(gTbl)
		end
		return list
	end

	local function destroyExistingInstances(primaryHost: Instance?)
		for _, registry in ipairs(getRegistries()) do
			local prevCleanup = Environment.SafeTableGet(registry, ENV_CLEANUP_KEY)
			if type(prevCleanup) == "function" then
				Environment.SafeTableSet(registry, ENV_CLEANUP_KEY, nil)
				pcall(prevCleanup)
			end
		end

		local candidateHosts: { Instance } = {}
		local seenHosts: { [Instance]: boolean } = {}
		local function addHost(inst: Instance?)
			if typeof(inst) == "Instance" and not seenHosts[inst] then
				seenHosts[inst] = true
				table.insert(candidateHosts, inst)
			end
		end

		addHost(primaryHost)
		local okHidden, hidden = Environment.GetHiddenGui()
		if okHidden and typeof(hidden) == "Instance" then
			addHost(hidden)
		end
		local okCore, coreGui = Environment.GetCoreGui()
		if okCore and typeof(coreGui) == "Instance" then
			addHost(coreGui)
		end
		local playerGui = Environment.GetLocalPlayerGui()
		if typeof(playerGui) == "Instance" then
			addHost(playerGui)
		end

		for _, container in ipairs(candidateHosts) do
			local okChildren, children = pcall(function()
				return container:GetChildren()
			end)
			if okChildren and type(children) == "table" then
				for _, child in ipairs(children) do
					if typeof(child) == "Instance" then
						local okAttr, isOurs = pcall(function()
							return child:GetAttribute(INSTANCE_ATTR) == true
						end)
						if okAttr and isOurs then
							pcall(function()
								child:Destroy()
							end)
						end
					end
				end
			end
		end
	end

	local Cleanup = {
		INSTANCE_ATTR = INSTANCE_ATTR,
		ENV_CLEANUP_KEY = ENV_CLEANUP_KEY,
		GetRegistries = getRegistries,
		DestroyExistingInstances = destroyExistingInstances,
	}

	Context.Cleanup = Cleanup
	return Cleanup
end
