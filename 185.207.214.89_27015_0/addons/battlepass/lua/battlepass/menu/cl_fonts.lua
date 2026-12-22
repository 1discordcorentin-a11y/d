-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/menu/cl_fonts.lua
local fonts = {
	["BATTLEPASS_Category"] = {
		font = "VK Sans Display DemiBold",
		size = 24,
		weight = 400
	},
	["BATTLEPASS_Category_Label"] = {
		font = "VK Sans Display",
		size = 21,
		weight = 700
	},
	["BATTLEPASS_Level"] = {
		font = "VK Sans Display",
		size = 30,
		weight = 700
	},
	["BATTLEPASS_NextSeason"] = {
		font = "VK Sans Display DemiBold",
		size = 22,
		weight = 700
	},
	["BATTLEPASS_Card_Buy"] = {
		font = "VK Sans Display DemiBold",
		size = 24,
		weight = 700
	},
	["BATTLEPASS_Card_Goal"] = {
		font = "VK Sans Display DemiBold",
		size = 21,
		weight = 700
	},
	["BATTLEPASS_Card_Description"] = {
		font = "VK Sans Display",
		size = 20,
		weight = 700
	},
	["BATTLEPASS_Card_Level"] = {
		font = "VK Sans Display DemiBold",
		size = 28,
		weight = 700
	},
	["BATTLEPASS_Card_Pass"] = {
		font = "VK Sans Display",
		size = 34,
		weight = 700
	},
	["BATTLEPASS_Card_Title"] = {
		font = "VK Sans Display DemiBold",
		size = 23,
		weight = 700
	},
	["BATTLEPASS_HUD_Title"] = {
		font = "VK Sans Display",
		size = 24,
		weight = 700
	},
	["BATTLEPASS_HUD_Title_Shadow"] = {
		font = "VK Sans Display",
		size = 24,
		blursize = 3,
		weight = 700
	},
	["BATTLEPASS_HUD_Quest"] = {
		font = "VK Sans Display",
		size = 16,
		weight = 700
	},
	["BATTLEPASS_HUD_Quest_Shadow"] = {
		font = "VK Sans Display",
		size = 16,
		blursize = 3,
		weight = 700
	}
}

local function setupFonts()
	for fontName, fontData in pairs(fonts) do
		surface.CreateFont(fontName, {
			font = fontData.font,
			size = math.Round(BATTLEPASS.ScreenScale(fontData.size)),
			weight = fontData.weight,
			extended = true,
			antialias = true
		})
	end
end

setupFonts()
hook.Add("OnScreenSizeChanged", "BATTLEPASS_Scaling", setupFonts)
