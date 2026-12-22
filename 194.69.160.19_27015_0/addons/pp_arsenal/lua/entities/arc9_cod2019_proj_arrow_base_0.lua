-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_proj_arrow_base.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Base de carreau d'arbalète"

ENT.ImpactDamage = 145
ENT.Model = "models/weapons/cod2019/mags/w_eq_crossbow_bolt.mdl"

ENT.CollisionGroup = COLLISION_GROUP_PROJECTILE
ENT.CanPickup = true
ENT.GunshipWorkaround = true
ENT.ImpactScorch = false
ENT.ExplodeOnImpact = false

if CLIENT then
    killicon.Add( "arc9_cod2019_proj_crossbow_default", "hud/killicons/default", Color( 255, 255, 255, 255 ) )
end

if SERVER then
    AddCSLuaFile()

    function ENT:Initialize()
        self:SetModel(self.Model)
        self:SetNoDraw(false)
        self:SetSolid(SOLID_VPHYSICS)
        --self:PhysicsInitBox(Vector(-4, -1, -1), Vector(4, 1, 1))
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:AddEFlags(EFL_NO_DAMAGE_FORCES)
        self:AddEFlags(EFL_DONTWALKON)
        self:AddEFlags(EFL_DONTBLOCKLOS)
        self:AddEFlags(EFL_NO_PHYSCANNON_INTERACTION)
        self:DrawShadow(false)
        local phys = self:GetPhysicsObject()

        if (phys:IsValid()) then
            phys:Wake()
            phys:EnableGravity(true)
            phys:SetBuoyancyRatio(1)
            phys:SetDragCoefficient(2)
            phys:SetMass(2)
            if IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() then
                -- Le choc physique s’ajoutait à l’impact balistique, même sur les carreaux de soin.
                phys:AddGameFlag(FVPHYSICS_NO_IMPACT_DMG)
                self.PPLaunchPosition = self:GetPos()
            end
        end

        util.SpriteTrail(self, 0, Color(155, 155, 155), false, 3, 1, 0.1, 2, "trails/smoke.vmt")
        SafeRemoveEntityDelayed(self, 60)
		self:OnInitialize()
    end

    function ENT:Think()
        if self.Stuck then
            if self:GetSolid() == SOLID_VPHYSICS then
                return
            elseif not self.AttachToWorld and (not IsValid(self:GetParent())) or (IsValid(self:GetParent()) and self:GetParent():GetSolid() ~= SOLID_VPHYSICS and (self:GetParent():Health() <= 0)) then
                timer.Simple(0, function()
                    if not IsValid(self) then return end
                    self:SetParent()
                    self:PhysicsInit(SOLID_VPHYSICS)
                    self:SetCollisionGroup(COLLISION_GROUP_PROJECTILE)
                    self:PhysWake()
                    self:SetTrigger(true)
                    self:UseTriggerBounds(true, 16)
                end)
            end
        end
		
        if self.GunshipWorkaround then
            local contact = ARC9.ProjectileAirContact(self, true)
            if contact then
                self:SetPos(contact)
                self:Detonate()
                if IsValid(self) then self:Explode() end
            end
        end
    end

    function ENT:StartTouch(ent)
        if PPLimbo and PPLimbo.IsSeparated(self, ent) then return end
        if self.Stuck and self.CanPickup and ent:IsPlayer() then
            ent:GiveAmmo(1, "xbowbolt")
			self:EmitSound("shared/iw8_mp_scavenger_pack_pickup.wav", 120, 100, 1, CHAN_AUTO)
            timer.Simple(0, function()
			if (!IsValid(self)) then return end
			self:Remove() end) 
        end
    end

    function ENT:Use(ply)
        if PPLimbo and PPLimbo.IsSeparated(self, ply) then return end
        if self.Stuck and self.CanPickup then
            ply:GiveAmmo(1, "xbowbolt")
			self:EmitSound("shared/iw8_mp_scavenger_pack_pickup.wav", 120, 100, 1, CHAN_AUTO)
            timer.Simple(0, function()
			if (!IsValid(self)) then return end
			self:Remove() end) 
        end
    end

    local vehicleTarget = include("pp/arsenal/modules/bombs/sv_vehicle_contact.lua").Hull

    function ENT:PhysicsCollide(data, physobj)
        if PPLimbo and IsValid(data.HitEntity) and not data.HitEntity:IsWorld() and PPLimbo.IsSeparated(self, data.HitEntity) then return end
        if self.Stuck then return end
        self.Stuck = true
        local tgt = data.HitEntity
        local dmginfo = DamageInfo()
        if vehicleTarget(tgt) then
            -- La pointe doit d'abord entamer le bouclier. Un carreau ordinaire
            -- reste très inférieur aux projectiles explosifs face au blindage.
            self.PPVehicleBolt = true
            dmginfo:SetDamageType(DMG_BULLET)
            dmginfo:SetDamage(self.VehicleImpact or self.ImpactDamage * 0.3)
            dmginfo:SetDamagePosition(data.HitPos)
            dmginfo:SetDamageForce(data.OurOldVelocity:GetNormalized() * 1750)
        else
            dmginfo:SetDamageType(DMG_NEVERGIB)
            dmginfo:SetDamage(self.ImpactDamage)
        end
        dmginfo:SetAttacker(IsValid(self:GetOwner()) and self:GetOwner() or self)
        dmginfo:SetInflictor(self)
        local playerBolt = self.PPLaunchPosition and tgt:IsPlayer()
        if playerBolt and self:GetClass() == "arc9_cod2019_proj_arrow_base" then
            -- Le contact VPhysics ne donne pas la zone anatomique. Une trace courte sur
            -- la cible permet à la règle de tête et au kevlar de s’appliquer une seule fois.
            local dir = data.OurOldVelocity:GetNormalized()
            local at = data.HitPos
            local trace = util.TraceLine({
                start = at - dir * 32, endpos = at + dir * 64, mask = MASK_SHOT, ignoreworld = true,
                filter = function(ent) return ent == tgt end,
            })
            local distance = self.PPLaunchPosition:Distance(at) * ARC9.HUToM
            dmginfo:SetDamageType(bit.bor(DMG_BULLET, DMG_NEVERGIB))
            dmginfo:SetDamagePosition(at)
            dmginfo:SetDamageForce(dir * 1750)
            dmginfo:SetDamage(Lerp(math.Clamp(distance / 125, 0, 1), 116, 94))
            if trace.Entity == tgt then
                tgt:DispatchTraceAttack(dmginfo, trace, dir)
            else
                tgt:TakeDamageInfo(dmginfo)
            end
        else
            tgt:TakeDamageInfo(dmginfo)
        end
        local angles = self:GetAngles()
        local hitEntity = data.HitEntity -- Get the entity that was hit (can be nil if it hit the world)

        if tgt:IsWorld() or (IsValid(tgt) and tgt:GetPhysicsObject():IsValid()) then
            timer.Simple(0, function()
                if not IsValid(self) or not IsValid(self:GetPhysicsObject()) then return end
                self:SetAngles(angles)
                self:SetPos(data.HitPos)
                self:GetPhysicsObject():Sleep()
				
                self:SetTrigger(true)
                self:UseTriggerBounds(true, 16)

                if tgt:IsWorld() or IsValid(tgt) then
				if !self:IsValid() then return end
                    self:SetSolid(SOLID_NONE)
                    self:SetMoveType(MOVETYPE_NONE)
                    self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

                    local f = {self}
                    table.Add(f, tgt:GetChildren())

                    local tr = util.TraceLine({
                        start = data.HitPos - data.OurOldVelocity * 0.5,
                        endpos = data.HitPos + data.OurOldVelocity,
                        filter = f,
                        mask = MASK_SHOT
                    })

                    local bone = tr.Entity:TranslatePhysBoneToBone(tr.PhysicsBone) or tr.Entity:GetHitBoxBone(tr.HitBox, tr.Entity:GetHitboxSet())
                    local matrix = tgt:GetBoneMatrix(bone or 0)
                    if tr.Entity == tgt and bone and matrix then
                        local pos = matrix:GetTranslation()
                        local ang = matrix:GetAngles()
                        self:FollowBone(tgt, bone)
                        local n_pos, n_ang = WorldToLocal(tr.HitPos, tr.Normal:Angle(), pos, ang)
                        self:SetLocalPos(n_pos)
                        self:SetLocalAngles(n_ang)
                        debugoverlay.Cross(pos, 8, 5, Color(255, 0, 255), true)
                    elseif not tgt:IsWorld() then
                        self:SetParent(tgt)
                        self:GetParent():DontDeleteOnRemove(self)
                    else
                        self.AttachToWorld = true
                    end
                end
            end)
        end
		
		if self.ImpactScorch then
		util.Decal("Scorch", data.HitPos + data.HitNormal, data.HitPos - data.HitNormal)
		end
		
        if playerBolt then
            -- Le contact VPhysics a déjà identifié la cible. Un second FireBullets
            -- ajouterait un impact et pourrait traverser un carreau de soin.
            sound.Play("weapons/cod2019/shared/bullet_small_crossbow_bolt_swt_01.ogg", data.HitPos)
            sound.Play("weapons/cod2019/shared/blt_imp_flesh_plr_04.ogg", data.HitPos + data.HitNormal * 5)
            if self.ExplodeOnImpact then self:Detonate() end
        elseif self:Impact(tr1, data, bHull) then
            return
        end
        if self:OnHit(data, collider) then
            return
        end
    end
end

function ENT:Impact(tr1, data, bHull)
    local ang = data.OurOldVelocity:Angle()
	self:FireBullets({
		Attacker = self:GetOwner(),
		Num = 1,
		Tracer = 0,
        Dir = ang:Forward(),
        Src = data.HitPos - ang:Forward(),
		HullSize = bHull && self.Maxs:Length() * 2 || 1,
		IgnoreEntity = self,
		Callback = function(attacker, tr, dmgInfo)
            -- Le rayon secondaire sert au son et à la mise à feu. Éviter
            -- un second impact sur une coque déjà touchée par ce carreau.
            if self.PPVehicleBolt then dmgInfo:SetDamage(0) end
			dmgInfo:SetInflictor(PPLimbo and next(PPLimbo.Members) and self or IsValid(self.Weapon) && self.Weapon || self)
			dmgInfo:SetDamageType(DMG_SNIPER + DMG_SLASH)

			if (tr.HitSky) then
				self:Remove()
			else
            if self.ExplodeOnImpact then
                self:Detonate()
            end
				sound.Play("weapons/cod2019/shared/bullet_small_crossbow_bolt_swt_01.ogg", tr.HitPos)
			end
			
			if (tr.Entity:IsPlayer() || tr.Entity:IsNPC() || tr.Entity:IsNextBot() || tr.Entity:IsRagdoll()) then
				sound.Play("weapons/cod2019/shared/blt_imp_flesh_plr_04.ogg", tr.HitPos + tr.HitNormal * 5)
				return
			end
		end
	})
end

function ENT:OnHit()
end

function ENT:OnInitialize()
end

function ENT:Detonate()
end

function ENT:Explode()
end

function ENT:Draw()
    self:DrawModel()
end
