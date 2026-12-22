-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_40mm_energy.lua
AddCSLuaFile()

if CLIENT then
    killicon.Add( "arc9_cod2019_proj_40mm_energy", "VGUI/killicons/cod2019_nade_he", Color(251, 85, 25, 255))
end

ENT.Base                     = "arc9_cod2019_proj_40mm_hel"
ENT.PrintName                = "40 mm IEM"
ENT.Spawnable                = false
ENT.Model                    = "models/weapons/cod2019/m32_nade.mdl"

ENT.SafetyFuse = 0.01
ENT.FlareColor = Color(55, 100, 255)
ENT.Radius = 183

local BASE_DAMAGE, BASE_FORCE = 107, 8100
local MGL_DAMAGE, MGL_PUSH = 0.75, 0.5
local SHAKE, SHAKE_RADIUS = 25, 4

function ENT:Impact(data, collider)
    if self.SpawnTime + self.SafetyFuse > CurTime() and !self.NPCDamage then
        local ang = data.OurOldVelocity:Angle()
        local fx = EffectData()
        fx:SetOrigin(data.HitPos)
        fx:SetNormal(-ang:Forward())
        fx:SetAngles(-ang)
        util.Effect("ManhackSparks", fx)

        self:EmitSound("weapons/rpg/shotdown.wav", 80)

        for i = 1, 1 do
            local prop = ents.Create("prop_physics")
            prop:SetPos(self:GetPos())
            prop:SetAngles(self:GetAngles())
            prop:SetModel("models/weapons/cod2019/m32_nade.mdl")
            if PPLimbo then PPLimbo.TagSource(prop, self) end
            prop:Spawn()
            prop:GetPhysicsObject():AddGameFlag(FVPHYSICS_NO_IMPACT_DMG)
            prop:GetPhysicsObject():SetVelocityInstantaneous(data.OurNewVelocity * 0.5 + VectorRand() * 75)
            prop:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

            SafeRemoveEntityDelayed(prop, 3)
        end

        self:Remove()
        return true
    end
end

function ENT:ReleaseEMP()
    if CLIENT or self.PPDischarged then return end
    self.PPDischarged = true
    PPGM.EMP.Pulse(self)
end

local function blast(grenade, damage, origin, mgl)
	local emp = PPGM.EMP
	local velocities = {}
	local factor = mgl and MGL_DAMAGE or 1
	local push = mgl and MGL_PUSH or 1
	-- BlastDamageInfo multiplie la force VPhysics par les dégâts. Sur WALK et STEP,
	-- seule la variation de vitesse provoquée par le souffle doit être corrigée.
	damage:SetDamage(BASE_DAMAGE * factor)
	damage:SetDamageForce(grenade:GetForward() * (BASE_FORCE * push / factor))
	hook.Add("EntityTakeDamage", grenade, function(source, target, info)
		if info:GetInflictor() ~= source then return end
		if emp.Protected(target) or PPLimbo and PPLimbo.IsSeparated(source, target) then
			info:SetDamage(0)
			info:SetDamageForce(vector_origin)

			return true
		end
		if not mgl then return end
		local mode = target:GetMoveType()
		if mode == MOVETYPE_WALK or mode == MOVETYPE_STEP then velocities[target] = target:GetVelocity() end
	end)
	local ok, err = pcall(util.BlastDamageInfo, damage, origin, grenade.Radius)
	hook.Remove("EntityTakeDamage", grenade)
	if not ok then ErrorNoHalt("[PP IEM] " .. tostring(err) .. "\n") end

	for target, previous in pairs(velocities) do
		if IsValid(target) and target:Health() > 0 then
			local change = target:GetVelocity() - previous
			target:SetLocalVelocity(previous + change * (push / factor))
		end
	end
end

local function shake(grenade, origin, mgl)
	local recipients = RecipientFilter()
	local radius = grenade.Radius * SHAKE_RADIUS
	for _, ply in player.Iterator() do
		if ply:GetPos():DistToSqr(origin) > radius * radius or PPGM.EMP.Protected(ply) then continue end
		if PPLimbo and PPLimbo.IsSeparated(grenade, ply) then continue end
		recipients:AddPlayer(ply)
	end
	util.ScreenShake(origin, SHAKE * (mgl and MGL_PUSH or 1), 4, 0.75, radius, false, recipients)
end

function ENT:Detonate()
    if CLIENT or self.PPDetonated then return end
    self.PPDetonated = true
    local attacker = IsValid(self.Attacker) and self.Attacker or self:GetOwner()
    if not IsValid(attacker) then attacker = self end
    local origin = self:GetPos()
    self:ReleaseEMP()
    local dir = self:GetForward()
    local src = self:GetPos() - dir * 64

    local dmg = DamageInfo()
    dmg:SetAttacker(attacker)
    dmg:SetDamageType(DMG_DISSOLVE + DMG_AIRBOAT + DMG_SNIPER)
    dmg:SetInflictor(self)
    dmg:SetDamagePosition(src)
	local mgl = self.ShootEntData and self.ShootEntData.PPMGL == true
	blast(self, dmg, origin, mgl)

    local fx = EffectData()
    fx:SetOrigin(self:GetPos())

    if self:WaterLevel() > 0 then
        util.Effect("WaterSurfaceExplosion", fx)
    else
        ParticleEffect("Generic_explo_emp", self:GetPos(), Angle(-90, 0, 0))
    end

    util.Decal("Scorch", self:WorldSpaceCenter(), self:WorldSpaceCenter() + self:GetUp() * -100, {self})
	self:EmitSound("^weapons/cod2019/shared/emp_expl.ogg",75, 100, 1, CHAN_AUTO)
	shake(self, origin, mgl)
	
    self:Remove()
end

function ENT:OnRemove()
	if (self:WaterLevel() <= 0) then
     if CLIENT then
		local dlight = DynamicLight(self:EntIndex())
		if (dlight) then
			dlight.pos = self:GetPos()
			dlight.r = 0
			dlight.g = 75
			dlight.b = 255
			dlight.brightness = 5
			dlight.Decay = 2000
			dlight.Size = 512
			dlight.DieTime = CurTime() + 4
		end
	 end
	end
	self:StopParticles()
end

