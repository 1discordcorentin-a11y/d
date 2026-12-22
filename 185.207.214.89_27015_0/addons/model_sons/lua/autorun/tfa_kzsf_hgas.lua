-- oink.industries
-- lua source: addons/model_sons/lua/autorun/tfa_kzsf_hgas.lua
if SERVER then AddCSLuaFile() end

player_manager.AddValidModel("TFA-KZ-SF-Helghast-Assault", "models/player/tfa_kz_helghast_assault_fix.mdl")
player_manager.AddValidHands("TFA-KZ-SF-Helghast-Assault","models/weapons/c_arms_tfa_kz_helghast_assault_fix.mdl",0,"0000")

hook.Add("PlayerSpawn","Manage_Hands_BGT_TFAKZSFHELGHASTASSAULT", function(ply)
	timer.Simple(0, function()
		if not IsValid(ply) then return end
		local hands = ply:GetHands()
		if not IsValid(hands) then return end
		local pm = player_manager.TranslateToPlayerModelName( ply:GetModel() )
		if BGT and BGT[pm] then
			local t = BGT[pm]
			for k,v in pairs(t) do
				local bg = ply:GetBodygroup( k )
				hands:SetBodygroup( v.key, v[bg or 0] or 0)
			end
		end
	end)
end)
