-- oink.industries
-- lua source: addons/pp_equipment/lua/mvp/packages/perfecthands/sh_package.lua
local project = include("darkrp/gamemode/core/bootstrap.lua")
project.RequirePhase("library")
local library = project.Library
if library.Hands then return library.Hands end

local root = "mvp/packages/perfecthands/"
local hands = {Languages = {}, Text = color_white}
library.Hands = hands
hands.Config = library.Load(root, "configs/perfecthands.lua", "sh_")
library.RegisterOptions("hands", hands.Config)
for _, language in ipairs({"fr", "en", "de", "ru"}) do
	hands.Languages[language] = library.Load(root, "languages/" .. language .. ".lua", "sh_")
end

function hands.Get(key, fallback)
	local value = hands.Config[key]
	if value == nil then return fallback end

	return value
end

local function phrase(key)
	if key == "general.no_permission" then return "Action non autorisée" end
	local language = hands.Languages.fr

	return language[key] or hands.Languages.en[key]
end

function hands.Lang(key, ...)
	local value = phrase(key) or key
	if select("#", ...) == 0 then return value end

	return string.format(value, ...)
end

function hands.LangFallback(key, fallback)
	return phrase(key) or fallback
end

function hands.NotifyFail(title, reason, _, ply)
	library.Notify(ply, title .. " · " .. reason, "error")
end

if CLIENT then
	function hands.Scale(value)
		return value * ScrH() / 1080
	end

	function hands.Font(size, weight)
		return PP.UI.Font(size, weight)
	end

	local cache, count = {}, 0
	local function measure(text, font)
		local line = cache[text]
		if line and line.font == font then return line end
		if count >= 32 then cache, count = {}, 0 end
		line = {font = font, width = 0, height = 0}
		surface.SetFont(font)
		local function add(label, button)
			local width, height = surface.GetTextSize(label)
			local padding = button and math.ceil(height * 0.22) or 0
			line[#line + 1] = {label, width + padding * 2, padding}
			line.width = line.width + width + padding * 2
			line.height = math.max(height, line.height)
		end

		local cursor = 1
		for start, label, finish in text:gmatch("(){{btn:(.-)}}()") do
			add(text:sub(cursor, start - 1))
			add(label, true)
			cursor = finish
		end
		add(text:sub(cursor))
		cache[text], count = line, count + 1

		return line
	end

	function hands.DrawTextWithButtons(text, font, x, y, color, ax, ay)
		local line = measure(text, font)
		if ax == TEXT_ALIGN_CENTER then x = x - line.width / 2 end
		if ay == TEXT_ALIGN_CENTER then y = y - line.height / 2 end
		for _, part in ipairs(line) do
			local padding = part[3]
			if padding > 0 then draw.RoundedBox(4, x, y, part[2], line.height, PP.UI.Color("surface", color.a)) end
			draw.SimpleText(part[1], font, x + padding, y, color)
			x = x + part[2]
		end

		return line.width, line.height
	end
end

library.Load(root, "animations/sh_animations.lua", "sh_")
library.Load(root, "sh_animations_list.lua")
library.Load(root, "sh_themes.lua")
library.Load(root, "animations/sv_animations.lua", "sv_")
library.Load(root, "animations/cl_animations.lua", "cl_")
library.Load(root, "cl_credits.lua")
hook.Run("mvp.phands.RegisterThemes")

return hands

