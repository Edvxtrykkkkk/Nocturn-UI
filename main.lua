--[[
    Nocturn UI
    Copyright (c) 2026 Nocturn
    Licensed under the MIT License
    https://github.com/Edvxtrykkkkk/Nocturn-UI
]]
local BASE_URL = "https://raw.githubusercontent.com/Edvxtrykkkkk/Nocturn-UI/main/"

local MODULES = {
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

local function getServiceSafe(serviceName: string): any
	local ok, svc = pcall(game.GetService, game, serviceName)
	if ok then
		return svc
	end
	return nil
end

local Context: { [string]: any } = {
	TweenService = getServiceSafe("TweenService"),
	UserInputService = getServiceSafe("UserInputService"),
	GuiService = getServiceSafe("GuiService"),
	TextService = getServiceSafe("TextService"),
	Players = getServiceSafe("Players"),
}

for _, path in ipairs(MODULES) do
	local okHttp, source = pcall(function()
		return game:HttpGet(BASE_URL .. path .. ".lua")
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
