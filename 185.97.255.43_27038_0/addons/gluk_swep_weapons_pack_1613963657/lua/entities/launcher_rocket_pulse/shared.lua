-- oink.industries
-- lua source: addons/gluk_swep_weapons_pack_1613963657/lua/entities/launcher_rocket_pulse/shared.lua
ENT.Type = "anim"

ENT.PrintName		= "Commander Shell"
ENT.Author			= ""
ENT.Contact			= ""

function ENT:OnRemove()
end

function ENT:PhysicsUpdate()
end

function ENT:PhysicsCollide(data,phys)
	if data.Speed > 50 then
		self.Entity:EmitSound(Sound("SmokeGrenade.Bounce"))
	end
	
	local impulse = -data.Speed * data.HitNormal * .4 + (data.OurOldVelocity * -.6)
	phys:ApplyForceCenter(impulse)
end

