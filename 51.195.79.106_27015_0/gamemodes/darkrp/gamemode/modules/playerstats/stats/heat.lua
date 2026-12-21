-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/playerstats/stats/heat.lua
AddCSLuaFile()

C.Name = "heat"
C.Base = "base_float"
C.PrintName = "Heat"
C.HUDLetter = "*"

C.debug_barcolor = Color(255,0,0)

C.heat_loss_speed = 5

C.b_replicate = true

if SERVER then
	function C:Initialize()
		self:Set( 100, true )
	end

	function C:Think()
		if self.player:NonRP() then return end

		self:Add( -self.heat_loss_speed )

		if self:Get() < 10 then
		end

		return CurTime() + 5
	end

	function C:OnChange( unclamped, clamped )
	
	end

else
	function C:IsVisible()
		return true
	end

	function C:GetText()
		local a = self:Get()

		return "Heat: " .. a
	end
end

