-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/security_camera/cl_init.lua
plib.IncludeSH 'shared.lua'
 
function ENT:Draw()
	self:DrawModel()
	if self:GetStatus() then return end 
	if (self.cooldown == nil)  or (self.cooldown + 1 < CurTime()) then 
		self.cooldown = CurTime() 
		
		local vPoint = self:GetPos()
		local effect = EffectData()
		effect:SetStart(vPoint)
		effect:SetOrigin(vPoint)
		effect:SetEntity(self)
		effect:SetScale(2)
		util.Effect("cball_bounce", effect)
		self:EmitSound("buttons/combine_button7.wav", 100, 100)
		
	end 

end



