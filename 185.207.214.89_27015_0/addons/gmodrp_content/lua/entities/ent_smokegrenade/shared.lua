-- oink.industries
-- lua source: addons/gmodrp_content/lua/entities/ent_smokegrenade/shared.lua

//ENT.Base = "base_entity"
ENT.Type = "anim"

ENT.PrintName		= "SMOKE GRENADE"
ENT.Author			= "WORSHIPPER"
ENT.Contact			= ""
ENT.Purpose			= ""
ENT.Instructions		= ""


/*---------------------------------------------------------
Remove
---------------------------------------------------------*/
function ENT:OnRemove()
end

/*---------------------------------------------------------
PhysicsUpdate
---------------------------------------------------------*/
function ENT:PhysicsUpdate()
end

/*---------------------------------------------------------
PhysicsCollide
---------------------------------------------------------*/
function ENT:PhysicsCollide(data,phys)
    if data.Speed > 150 then
        self.Entity:EmitSound(Sound("SmokeGrenade.Bounce"))
    end

    local impulse = -data.Speed * data.HitNormal * .2 + (data.OurOldVelocity * -.4)
    phys:ApplyForceCenter(impulse)
end

