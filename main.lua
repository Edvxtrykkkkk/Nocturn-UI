--[[
	Nocturn UI
	Copyright (c) 2026 Nocturn
	Licensed under the MIT License
	https://github.com/Edvxtrykkkkk/Nocturn-UI
]]

local baseUrl = "https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/"

local modules = {
	"core/Environment",
	"core/Theme",
	"core/Icons",
	"core/Utilities",
	"core/Cleanup",
	"core/ShortcutController",
	"core/Notify",
	"ui/BaseUI",
	"ui/Navigator",
	"ui/Library",
	"components/Components",
}

local Context: { [string]: any } = {}

for _, path in ipairs(modules) do
	local okHttp, source = pcall(function()
		return game:HttpGet(baseUrl .. path .. ".lua")
	end)
	if not okHttp or type(source) ~= "string" then
		error("[Nocturn] Failed to fetch module '" .. path .. "': " .. tostring(source))
	end

	local chunk, loadErr = loadstring(source)
	if type(chunk) ~= "function" then
		error("[Nocturn] Failed to load module '" .. path .. "': " .. tostring(loadErr))
	end

	local module = chunk()
	if type(module) == "function" then
		module(Context)
	end
end

return Context.Library
