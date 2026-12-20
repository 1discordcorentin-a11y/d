-- oink.industries
-- lua source: addons/addons_misc/lua/ztrashman/util/player/cl_player.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

if SERVER then return end

ztm = ztm or {}

local last_entcatch = -1
local near_players = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30dbbc77b6f52097810ad6a55580bc1ff0a4c1b9c12944e727195be9e05e8c37

local trash_icon_size = 100
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112

local wMod = ScrW() / 1920
local hMod = ScrH() / 1080

local function CanSeePlayer(target)
	local tr = util.TraceLine({
		start = LocalPlayer():EyePos(),
		endpos = target:EyePos(),
		filter = {LocalPlayer(), target}
	})
	return not tr.Hit
end

local function DrawPlayerTrash()
	if not IsValid(LocalPlayer()) or not LocalPlayer():Alive() or not IsValid(LocalPlayer():GetActiveWeapon()) or LocalPlayer():GetActiveWeapon():GetClass() ~= "ztm_trashcollector" then return end


	if CurTime() > last_entcatch then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 371555c605680fcdec023a8b416c9f85d091e03e36598cae7da24ffa4f511f0f

		near_players = {}

		for k, v in pairs(ents.FindInSphere(LocalPlayer():GetPos(),500)) do

			if IsValid(v) and v:IsPlayer() and v:Alive() and not v:IsCloaked() and not v.Camo and v:GetNWInt("ztm_trash",nil) ~= nil and v:GetNWInt("ztm_trash",0) > 0 then

				table.insert(near_players,v)
			end
		end

		last_entcatch = CurTime() + 1
	end

	if near_players and table.Count(near_players) > 0 then

		for k, v in pairs(near_players) do
			if IsValid(v) and v:Alive() and v ~= LocalPlayer() and not v:IsCloaked() and not v.Camo and CanSeePlayer(v) then

				local pos = v:GetPos() + Vector(0,0,30)
				pos = pos:ToScreen()

				surface.SetDrawColor(ztm.default_colors["grey01"])
				surface.SetMaterial(ztm.default_materials["ztm_trash_icon"])
				surface.DrawTexturedRect(pos.x - ((trash_icon_size * wMod) / 2), pos.y - ((trash_icon_size * hMod) / 2), trash_icon_size * wMod, trash_icon_size * hMod)

				draw.DrawText(v:GetNWInt("ztm_trash", 0) .. ztm.config.UoW, zclib.GetFont("ztm_playertrash_font02"), pos.x, pos.y + (-10 * hMod), ztm.default_colors["black02"], TEXT_ALIGN_CENTER)
				draw.DrawText(v:GetNWInt("ztm_trash", 0) .. ztm.config.UoW, zclib.GetFont("ztm_playertrash_font01"), pos.x, pos.y + (-10 * hMod), ztm.default_colors["white01"], TEXT_ALIGN_CENTER)
			end
		end
	end
end

zclib.Hook.Add("HUDPaint", "ztm_playertrash", function()
	if ztm.config.PlayerTrash.Enabled then
		DrawPlayerTrash()
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 30dbbc77b6f52097810ad6a55580bc1ff0a4c1b9c12944e727195be9e05e8c37
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 371555c605680fcdec023a8b416c9f85d091e03e36598cae7da24ffa4f511f0f

