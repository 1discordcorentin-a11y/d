-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/tracker/cl_init.lua
include('shared.lua')

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
	self:SetHoldType("pistol")
end

function SWEP:DrawWorldModel()

end

function SWEP:ShouldDrawViewModel()
	return false
end

local ply

function SWEP:DrawHUD()
	if IsValid(ply) && ply:Team() != TEAM_ADMIN && ply:Team() != TEAM_MOD then
		if !LocalPlayer():Alive() || !ply:Alive() then
			ply = nil
			return
		end
		Cloud.DrawESP(ply, true, false, true)
	end
	if !GetConVar("cg_crosshair"):GetBool() then
		local scrw, scrh = ScrW() / 2, ScrH() / 2
		surface.SetDrawColor(255, 0, 0, 255)
		surface.DrawRect(scrw, scrh - 5, 2, 12)
		surface.DrawRect(scrw - 5, scrh, 12, 2)
	end
end

net.Receive("Tracker.New", function()
	if net.ReadBit() == 0 then
		ply = nil
	else
		ply = net.ReadPlayer()
	end
end)

function SWEP:Reload()
	ply = nil
end
