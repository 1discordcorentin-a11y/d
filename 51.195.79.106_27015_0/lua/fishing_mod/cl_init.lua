-- oink.industries
-- lua source: lua/fishing_mod/cl_init.lua
fishingmod = fishingmod or {}
include("sh_locale.lua")

fishingmod.formatMoney = fishingmod.adapter.formatMoney

function fishingmod.uiControl(preferred, stock)
	return vgui.GetControlTable(preferred) and preferred or stock
end

include("cl_networking.lua")
local function createHintFonts()
	local font = {font = "Roboto", size = math.max(14, yscale(16)), weight = 350, antialias = true, extended = true}
	surface.CreateFont("FishingMod.Hint", font)
	font.blursize = 3
	surface.CreateFont("FishingMod.Hint_shadow", font)
end
hook.Add("OnScreenSizeChanged", "FishingMod.HintFonts", createHintFonts)

-- Nx registers its panel bases in a later autorun file.
timer.Simple(0, function()
	createHintFonts()
	include("fishing_mod/cl_debug_menu.lua")
	include("fishing_mod/cl_stove_menu.lua")
	include("fishing_mod/cl_shop_menu.lua")
end)


fishingmod.CatchTable = {}

function fishingmod.AddCatch(data)
	data.value = data.value or 0
	fishingmod.CatchTable[data.friendly] = data
end

function fishingmod.RemoveCatch(name)
	fishingmod.CatchTable[name] = nil
end

for key, name in pairs(file.Find("fishing_mod/catch/*.lua", "LUA")) do
	include("fishing_mod/catch/" .. name)
end


-- hook.Add("InitPostEntity", "Init Fish Mod", function()
-- 	FMOldCalcVehicleThirdPersonView = FMOldCalcVehicleThirdPersonView or GAMEMODE.CalcVehicleThirdPersonView

-- 	function GAMEMODE:CalcVehicleThirdPersonView(vehicle, ply, position, angles, fov)
-- 		if ply:GetFishingRod() and IsValid(ply:GetNWEntity("weapon seat")) then
-- 			local view = {}
-- 			view.origin = ply:GetShootPos() +
-- 				(ply:EyeAngles():Right() * 50) +
-- 				(Angle(0,ply:EyeAngles().y,0):Forward() * -150) +
-- 				(Angle(0,0,ply:EyeAngles().z):Up() * 20)


-- 			view.angles = Angle(math.Clamp(ply:EyeAngles().p-30, -70, 15), ply:EyeAngles().y, 0)

-- 			return view
-- 		end
-- 		return FMOldCalcVehicleThirdPersonView(self, vehicle, ply, position, angles, fov)
-- 	end
-- end)

local function drawCatch(entity, y)
	if not IsValid(entity) then return end
	if entity:GetNWEntity("FMRedirect"):IsValid() then
		entity = entity:GetNWEntity("FMRedirect")
	end

	if entity:GetPos():DistToSqr(LocalPlayer():GetShootPos()) > 14400 then return end

	local data = entity:CatchData()
	if data then
		local text = fishingmod.getCatchText(data)
		local lines = string.Explode("\n", text)
		local gap = yscale(2)
		local x = ScrW() / 2
		local bind = input.LookupBinding("+reload") or "?"
		local keyCapTall = yscale(32)
		surface.GetKeyCapSize(bind, data.saleText, keyCapTall)
		local font = "KeyCapFontAnnotation_" .. keyCapTall

		if data.ownerid == LocalPlayer():AccountID() then
			local _, keyHeight = surface.DrawKeyCap(x, y, bind, .5, 0, data.saleText, color_white, keyCapTall)
			y = y + keyHeight + gap
		end

		for _, line in ipairs(lines) do
			local _, lineHeight = draw.BeautyText(line, font, font .. "_shadow", x, y, color_white, .5, 0)
			y = y + lineHeight + gap
		end

		return y
	end
end

hook.Add("DrawEntityStatus", "Fishingmod:Catch", function(entity)
	local y = fishingmod.adapter.catchDisplayY()
	if not y then return end
	local bottom = drawCatch(entity, y)
	if bottom then fishingmod.adapter.finishCatchDisplay(bottom) end
end)

hook.Add("HUDPaint", "Fishingmod:Catch", function()
	local pl = LocalPlayer()
	if not fishingmod.adapter.catchDisplayY() and IsValid(pl) and pl:Alive() then drawCatch(pl:GetEyeTrace().Entity, ScrH() * .54) end
end)

local function bindKey(key, name, callback)
	if xinput and xinput.bind then return xinput.bind(key, name, callback) end
	local down = false
	hook.Add("Think", name, function()
		local pressed = input.IsKeyDown(key)
		if pressed and not down and IsValid(LocalPlayer()) and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() and not IsValid(vgui.GetKeyboardFocus()) then callback() end
		down = pressed
	end)
end
bindKey(KEY_B, "FishingModMenu", function()
	if gui.IsGameUIVisible() or IsValid(vgui.GetKeyboardFocus()) then return end

	local pl = LocalPlayer()
	if not IsValid(pl) then return end

	local wep = pl:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "weapon_fishing_rod" then return end

	local menu = fishingmod.UpgradeMenu

	if not IsValid(menu) then
		if pl:FishingData() then fishingmod.UpgradeMenu = vgui.Create("Fishingmod:ShopMenu") end
		return true
	end

	if menu:IsVisible() then
		menu:Close()
	else
		menu:SetVisible(true)
		menu:MakePopup()
		menu:SetKeyboardInputEnabled(false)
	end

	return true
end)

bindKey(KEY_E, "FishingModDropBait", function()
	if LocalPlayer():GetFishingRod() then
		net.Start("Fishingmod:DropBait")
		net.SendToServer()
		--return true
	end
end)

bindKey(KEY_R, "FishingModDropCatch", function()
	if LocalPlayer():GetFishingRod() then
		net.Start("Fishingmod:DropCatch")
		net.SendToServer()
		--return true
	end
end)

hook.Add("ShouldDrawLocalPlayer", "Fishingmod:ShouldDrawLocalPlayer", function(ply)
	if ply and ply:GetFishingRod() then
		return true
	end
end)

hook.Add("CalcView", "Fishingmod:CalcView", function(ply,offset,angles,fov)
	if GetViewEntity() ~= ply then return end

	local fishingRod = ply:GetFishingRod()
	if fishingRod and not ply:InVehicle() then
		local view = {}
		view.origin		= offset
		view.angles		= angles
		view.fov		= fov

		local startview = ply:GetShootPos() +
			(ply:EyeAngles():Right() * 50) +
			(Angle(0, ply:EyeAngles().y, 0):Forward() * -150) +
			(Angle(0, 0, ply:EyeAngles().r):Up() * 20)

		-- Trace back from the original eye position, so we don't clip through walls/objects
		local fbobber = ( fishingRod.GetBobber != nil and IsValid(fishingRod:GetBobber()) ) and fishingRod:GetBobber()
		local fhook = ( fishingRod.GetHook != nil and IsValid(fishingRod:GetHook()) ) and fishingRod:GetHook()
		local WallOffset = 4

		local tr = util.TraceHull{
			start = view.origin,
			endpos = startview,
			filter = {ply, fishingRod, fbobber, fhook},
			mins = Vector(-WallOffset, -WallOffset, -WallOffset),
			maxs = Vector(WallOffset, WallOffset, WallOffset),
		}

		view.origin = tr.HitPos
		view.angles.p = math.Clamp(view.angles.p-30, -70, 15)

		return view
	end
end)

