-- oink.industries
-- lua source: lua/autorun/client/q3ptext.lua
local bfg = surface.GetTextureID("vgui/q3icons/iconw_bfg")
local chain = surface.GetTextureID("vgui/q3icons/iconw_chaingun")
local gren = surface.GetTextureID("vgui/q3icons/iconw_grenade")
local lg = surface.GetTextureID("vgui/q3icons/iconw_lightning")
local mach = surface.GetTextureID("vgui/q3icons/iconw_machinegun")
local plasma = surface.GetTextureID("vgui/q3icons/iconw_plasma")
local rail = surface.GetTextureID("vgui/q3icons/iconw_railgun")
local rock = surface.GetTextureID("vgui/q3icons/iconw_rocket")
local sg = surface.GetTextureID("vgui/q3icons/iconw_shotgun")
local nail = surface.GetTextureID("vgui/q3icons/iconw_nailgun")

local a_bfg = surface.GetTextureID("vgui/q3icons/icona_bfg")
local a_chain = surface.GetTextureID("vgui/q3icons/icona_chaingun")
local a_gren = surface.GetTextureID("vgui/q3icons/icona_grenade")
local a_lg = surface.GetTextureID("vgui/q3icons/icona_lightning")
local a_mach = surface.GetTextureID("vgui/q3icons/icona_machinegun")
local a_plasma = surface.GetTextureID("vgui/q3icons/icona_plasma")
local a_rail = surface.GetTextureID("vgui/q3icons/icona_railgun")
local a_rock = surface.GetTextureID("vgui/q3icons/icona_rocket")
local a_sg = surface.GetTextureID("vgui/q3icons/icona_shotgun")

local h_mega = surface.GetTextureID("vgui/q3icons/iconh_mega")
local h_50 = surface.GetTextureID("vgui/q3icons/iconh_red")
local h_25 = surface.GetTextureID("vgui/q3icons/iconh_yellow")
local h_5 = surface.GetTextureID("vgui/q3icons/iconh_green")

local r_red = surface.GetTextureID("vgui/q3icons/iconr_red")
local r_shard = surface.GetTextureID("vgui/q3icons/iconr_shard")
local r_green = surface.GetTextureID("vgui/q3icons/iconr_green")
local r_yel = surface.GetTextureID("vgui/q3icons/iconr_yellow")

local quad = surface.GetTextureID("q3hud/quad")
local envirosuit = surface.GetTextureID("q3hud/envirosuit")
local haste = surface.GetTextureID("q3hud/haste")
local regen = surface.GetTextureID("q3hud/regen")

local teleporter = surface.GetTextureID("q3hud/teleporter")

local iconTable = {
	["BFG10K"] = bfg,
	["Chaingun"] = chain,
	["Grenade Launcher"] = gren,
	["Lightning Gun"] = lg,
	["Machinegun"] = mach,
	["Plasma Gun"] = plasma,
	["Railgun"] = rail,
	["Rocket Launcher"] = rock,
	["Shotgun"] = sg,
	["Nailgun"] = nail,
	
	["Bfg Ammo"] = a_bfg,
	["Chaingun Belt"] = a_chain,
	["Grenades"] = a_gren,
	["Lightning"] = a_lg,
	["Bullets"] = a_mach,
	["Cells"] = a_plasma,
	["Slugs"] = a_rail,
	["Rockets"] = a_rock,
	["Shells"] = a_sg,
	
	["5 Health"] = h_5,
	["25 Health"] = h_25,
	["50 Health"] = h_50,
	["Mega Health"] = h_mega,
	
	["Armor"] = r_yel,
	["Heavy Armor"] = r_red,
	["Armor Shard"] = r_shard,
	["Green Armor"] = r_green,
	
	["Quad Damage"] = quad,
	["Battle Suit"] = envirosuit,
	["Haste"] = haste,
	["Regeneration"] = regen,
	
	["Personal Teleporter"] = teleporter
}

local pickupName = "Q3 Pickup Text"
local pickupIcon = 0
local pickupNameTime

net.Receive("Q3PickupText", function()
	pickupName = net.ReadString()
	pickupIcon = iconTable[pickupName] or 0
	pickupNameTime = RealTime() + 1.75
end)

local hud_style = GetConVar("q3_hud_style")
timer.Simple(0, function() -- in case it loads earlier than the gamemode
	if !hud_style then
		hud_style = GetConVar("q3_hud_style")
	end
end)

hook.Add("HUDPaint", "q3pickupdisp", function()
	if !pickupNameTime or pickupNameTime <= RealTime() then return end
	
	local x, y = 16, ScrH()/1.3
	local size = ScrH()/10
	local fadespeed = 10
	local alpha = math.min((pickupNameTime - RealTime()) * fadespeed, 1)	
	
	if hud_style then
		if hud_style:GetInt() == 0 then return
		elseif hud_style:GetInt() == 2 then
			x, y = 24, ScrH() / 1.35
			size = ScrH()/12
		end
	end

	if pickupIcon then
		surface.SetTexture(pickupIcon)
		surface.SetDrawColor(255, 255, 255, 255 * alpha)
		surface.DrawTexturedRect(x, y, size, size)
	end

	local textX, textY = x + size *1.15, y / 1.04 + size / 2
	local font = "q3pickupfont"
	draw.SimpleText(pickupName, font, textX + 1, textY + 1, Color(0, 0, 0, 200 * alpha), TEXT_ALIGN_LEFT)
	draw.SimpleText(pickupName, font, textX, textY, Color(255, 255, 255, 255 * alpha), TEXT_ALIGN_LEFT)
end)
