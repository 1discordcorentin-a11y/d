-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_robwepmar/cl_init.lua
include("shared.lua")

SWEP.PrintName  = "Ограбить"
SWEP.Instructions   = "Нажми ЛКМ и ты ограбишь человека!"
SWEP.Category = "RP"


	
	function SWEP:DrawHUD()
		if ( self:GetNWBool( "startgrabej" ) ) then
		local w, h = 300, 20
		local centerx, centery = ScrW() / 2, ScrH() / 2
		local x, y = centerx - w / 2, centery - h / 2
		rp.ui.DrawProgress(x, y, w, h, ( self:GetNWBool( "time" ) - CurTime() ) / 20 )
		end
	end

