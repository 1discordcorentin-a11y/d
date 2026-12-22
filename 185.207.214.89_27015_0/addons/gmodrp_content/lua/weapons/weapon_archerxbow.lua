-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_archerxbow.lua
-- Archer Crossbow
-- By Anya O'Quinn / Slade Xanthas

AddCSLuaFile()

if SERVER then
--	resource.AddWorkshop("193987288")
end

SWEP.Base					= "weapon_base"

SWEP.PrintName				= "Archer Crossbow"
SWEP.Author					= "Anya O'Quinn"
SWEP.Category				= "Anya O'Quinn"
SWEP.Instructions			= "Hold left click to charge up your shot and fire different bolts.  Right click to throw a grapple bolt; hold your Jump key to reel yourself in and press your Reload key to release all of your grapples."

SWEP.Spawnable				= true
SWEP.AdminOnly				= false

SWEP.Slot					= 2
SWEP.SlotPos				= 3
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false

SWEP.ViewModel				= "models/weapons/c_crossbow.mdl"
SWEP.WorldModel				= "models/weapons/w_crossbow.mdl"
SWEP.ViewModelFOV			= 65
SWEP.ViewModelFlip			= false
SWEP.UseHands 				= true

SWEP.DrawAmmo				= false
SWEP.DrawCrosshair			= true

SWEP.HoldType				= "crossbow"

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "none"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

SWEP.Charge 				= 0
SWEP.LastThink				= CurTime()
SWEP.NextShot 				= CurTime()

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()

    if IsValid(self.Weapon) then
        self.Weapon:SendWeaponAnim(ACT_VM_DRAW)
    end

    if IsValid(self.Owner:GetViewModel()) then
        self.NextShot = CurTime() + self.Owner:GetViewModel():SequenceDuration()
    end

    self.Charge = 0
    return true

end

function SWEP:Holster()
    self.Charge = 0
    return true
end

function SWEP:Think()

    if self.LastThink < CurTime() and self.NextShot < CurTime() then

        if self.Owner:KeyDown(IN_ATTACK) then

            if self.Charge < 100 then
                self.Charge = self.Charge + 5
            end

        elseif self.Charge > 0 then

            self:CreateBolt("normal", self.Charge)
            self.NextShot = CurTime() + (0.35 + (self.Charge / 85))

            self.Charge = 0

            if not (game.SinglePlayer() and CLIENT) then
                self:EmitSound("weapons/crossbow/bolt_fly4.wav", 100, 100)
                self:EmitSound("weapons/crossbow/fire1.wav", 100, 100)
            end

            self.Owner:ViewPunch(Angle(math.Rand(-0.2,-0.1) * 10, math.Rand(-0.1,0.1) * 10, 0))

        end

        if self.Owner:KeyDown(IN_ATTACK2) then

            self:CreateBolt("grapple", 0)
            self.NextShot = CurTime() + 1
            self.Charge = 0

            if not (game.SinglePlayer() and CLIENT) then
                self:EmitSound("weapons/crossbow/bolt_fly4.wav", 100, 100)
                self:EmitSound("weapons/crossbow/fire1.wav", 100, 100)
            end

            self.Owner:ViewPunch(Angle(math.Rand(-0.2,-0.1) * 10, math.Rand(-0.1,0.1) * 10, 0))

        end

        self.LastThink = CurTime() + 0.05

    end

end

function SWEP:CreateBolt(aType, charge)

    if IsValid(self.Owner) and IsValid(self.Weapon) and SERVER then

        local ent = ents.Create("rj_bolt")
        if not ent then return end
        ent.Owner = self.Owner
        ent.Inflictor = self.Weapon
        ent:SetOwner(self.Owner)
        local eyeang = self.Owner:GetAimVector():Angle()
        local right = eyeang:Right()
        local up = eyeang:Up()
        ent:SetPos(self.Owner:GetShootPos() + right * 3 - up * 3)
        ent:SetAngles(self.Owner:GetAngles())
        ent:SetPhysicsAttacker(self.Owner)
        ent:Spawn()
        ent:SetAType(aType)
        ent:SetCharge(charge)

    end

end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:DrawHUD()
    local charge = self.Charge/100
    surface.SetDrawColor(0, 0, 0, 200)
    surface.DrawRect(ScrW() / 2 - 105, ScrH() / 1.5 - 7.5, 210, 30)
    surface.SetDrawColor(255, 255 - (255 * charge), 255 - (255 * charge), 255)
    surface.DrawRect(ScrW() / 2 - 100, ScrH() / 1.5, 200 * charge, 15)
end

local ENT = {}
ENT.Type = "anim"
ENT.Base = "base_anim"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 	0, "AOwner")
    self:NetworkVar("Entity",	1, "AHitEnt")
    self:NetworkVar("Bool", 	0, "Grappled")
    self:NetworkVar("Bool", 	1, "Hit")
    self:NetworkVar("String", 	0, "AType")
    self:NetworkVar("Int", 		0, "Charge")
    self:NetworkVar("Int", 		1, "AHitBone")
    self:NetworkVar("Vector", 	0, "AHitPos")
    self:NetworkVar("Angle", 	0, "AHitAng")
end

if CLIENT then

    ENT.Mat = Material("sprites/light_glow02_add")

    function ENT:Draw()

        if not self.CurAPos or not self.CurAAng then
            self.CurAPos = self:GetAHitPos() or self:GetPos()
            self.CurAAng = self:GetAHitAng() or self:GetAngles()
        end

        self:DrawModel()
        self:SetRenderBoundsWS(self:GetPos() + self:OBBMins() * 100, self:GetPos() + self:OBBMaxs() * 100)

        if self:GetAType() and self:GetAType() ~= "grapple" and not self:GetHit() then
            render.SetMaterial(self.Mat)
            render.DrawSprite(self:GetPos(), 3.2 * (self:GetCharge() / 100), 32 * (self:GetCharge() / 100), Color(255,100,0,255))
        end

        if IsValid(self:GetAOwner()) and self:GetAOwner():IsPlayer() and self:GetAOwner():Alive() and self:GetAType() and self:GetAType() == "grapple" and (not self:GetHit() or (self:GetHit() and self:GetGrappled()))  then
            render.SetMaterial(Material("cable/rope"))
            render.DrawBeam(self:GetPos(), self:GetAOwner():GetPos() + Vector(0,0,45), 2, 1, 32, Color(255,255,255,255))
        end

        local hitent = self:GetAHitEnt()
        local hitpos = self:GetAHitPos()
        local hitang = self:GetAHitAng()
        local hitbone = self:GetAHitBone()

        if IsValid(hitent) and hitpos and hitang and hitbone and self.CurAPos ~= hitpos and self.CurAAng ~= hitang then

            local bonepos,boneang = hitent:GetBonePosition(hitbone)

            if bonepos and boneang then
                local pos,ang = LocalToWorld(hitpos,hitang,bonepos,boneang)
                self.CurAPos = pos
                self.CurAAng = ang
                self:SetPos(pos)
                self:SetAngles(ang)
            end

        elseif hitpos and hitang and self.CurAPos ~= self:GetAHitPos() and self.CurAAng ~= self:GetAHitAng() then
            self.CurAPos = hitpos
            self.CurAAng = hitang
            self:SetPos(hitpos)
            self:SetAngles(hitang)
        end

    end

    function ENT:Initialize()
        local fx = EffectData()
        fx:SetEntity(self)
        if self:GetAType() and self:GetAType() ~= "grapple" then
            util.Effect("rj_bolttrail", fx, true, true)
        end
    end

end

if SERVER then

    function ENT:Initialize()

        self:SetModel("models/mixerman3d/other/arrow.mdl")
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetMaterial("models/gibs/woodgibs/woodgibs03")
        self:SetColor(Color(255,100,0,255))
        self:DrawShadow(false)

        if not IsValid(self.Owner) then return end

        if not self:GetAType() then
            self:SetAType("normal")
        end

        if not self:GetCharge() then
            self:SetCharge(0)
        end

        self.LastTrace = CurTime()

        if self:GetCharge() < 100 then
            self.BurnSound = CreateSound(self, "ambient/fire/fire_small_loop1.wav")
        else
            self.BurnSound = CreateSound(self, "ambient/fire/fire_med_loop1.wav")
        end

        self.BurnSound:Play()

        self.Vel = self.Owner:GetAimVector() * 5000

    end

    local b_trace 	= {}
    local b_tr 		= {}
    local offset 	= Angle(0,0,0)

    function ENT:Think()

        if IsValid(self.Owner) then
            self:SetAOwner(self.Owner)
        else
            self:SetAOwner(self)
        end

        if not self:GetHit() then

            self.Vel = self.Vel + Vector(0,0,-200) * (CurTime() - self.LastTrace)

            local vel = self.Vel * (CurTime() - self.LastTrace)

            b_trace.start = self:GetPos()
            b_trace.endpos = self:GetPos() + vel
            b_trace.filter = {self, self.Owner}
            b_trace.mask = MASK_SHOT_HULL
            b_trace.mins = self:OBBMins() / 8
            b_trace.maxs = self:OBBMaxs() / 8
            b_tr = util.TraceHull(b_trace)

            local ang = self.Vel:Angle()

            offset.p = offset.p
            offset.y = offset.y
            offset.r = offset.r + (self.Vel:Angle().r + 10)

            self:SetPos(self:GetPos() + vel)
            self:SetAngles(ang + offset)

        end

        local hit = b_tr.Hit
        local hitsky = b_tr.HitSky
        local hitpos = b_tr.HitPos
        local hitnormal = b_tr.HitNormal
        local hitbox = b_tr.HitBox
        local ent = b_tr.Entity

        if IsValid(self) and self:GetAType() and not self:GetHit() and hit then

            self.DmgAmt = self:GetCharge() * 1.25

            self:SetPos(hitpos)

            if hitsky or not self:IsInWorld() or not ent then
                self:SetNoDraw(true)
                self:Remove()
            end

            if IsValid(ent) and ent:GetClass() == "func_breakable_surf" then
                ent:Fire("Shatter")
                self:SetNoDraw(true)
                self:Remove()
            end

            if self.BurnSound then
                self.BurnSound:Stop()
            end

            if IsValid(self.Owner) then
                ent.FireCreditor = self.Owner
            end

            if (not ent:IsPlayer() and not ent:IsNPC() and not ent:IsNextBot() and not ent:GetClass() ~= "prop_ragdoll") and ent:GetClass() ~= self:GetClass() and self:GetCharge() < 100 then

                sound.Play("physics/metal/sawblade_stick"..math.random(1,3)..".wav", hitpos, 90, 100)

                self:SetAHitEnt(nil)
                self:SetAHitPos(self:GetPos())
                self:SetAHitAng(self:GetAngles())

                if not ent:IsWorld() then
                    self:SetParent(ent)
                end

            elseif (not ent:IsNPC()) then

                local bone = ent:GetHitBoxBone(hitbox,0)
                local bonepos = nil
                local boneang = nil

                if bone then
                    bonepos,boneang = ent:GetBonePosition(bone)
                end

                if bonepos and boneang and self:GetMoveType() == MOVETYPE_NONE and not self.Stuck and self.DmgAmt < ent:Health() then

                    self.Stuck = true

                    local localhpos,localhang = WorldToLocal(hitpos,self:GetAngles(),bonepos,boneang)

                    self:SetAHitEnt(ent)
                    self:SetAHitBone(bone)
                    self:SetAHitPos(localhpos)
                    self:SetAHitAng(localhang)
                    self:SetParent(ent)

                end

            end

            local dmg = DamageInfo()

            if IsValid(self.Owner) then
                dmg:SetAttacker(self.Owner)
            else
                dmg:SetAttacker(self)
            end

            if IsValid(self.Inflictor) then
                dmg:SetInflictor(self.Inflictor)
                else
                dmg:SetInflictor(self)
            end

            dmg:SetDamagePosition(hitpos)
            dmg:SetDamageForce(self.Vel * (self:GetCharge() / 10))

            if self:GetAType() ~= "grapple" then

                if self:GetCharge() == 100 then

                    util.ScreenShake(self:GetPos(), 50, 50, 1, 200)

                    dmg:SetDamageType(DMG_BURN)
                    dmg:SetDamage(self.DmgAmt * 1.5)

                    efdata = EffectData()
                    efdata:SetOrigin(hitpos)
                    efdata:SetEntity(self)
                    efdata:SetNormal(hitnormal)
                    efdata:SetDamageType(DMG_BULLET)
                    util.Effect("rj_boltimpact_explosive", efdata)

                    util.BlastDamageInfo(dmg, self:GetPos(), 150)

                    if IsValid(ent) and IsValid(ent:GetPhysicsObject()) then
                        ent:GetPhysicsObject():ApplyForceOffset(self.Vel * (self:GetCharge() / 5), hitpos)
                        ent:Ignite(5, 25)
                    end

                    self:Remove()

                else

                    dmg:SetDamageType(DMG_SLASH)
                    dmg:SetDamage(self.DmgAmt)

                    if self:GetCharge() > 10 then
                        if (ent:IsPlayer() or ent:IsNextBot()) and not self.Pinned then
                            ent:Ignite(5 * (self:GetCharge() / 100), 25)
                        elseif (not ent:IsPlayer()) then
                            ent:Ignite(20 * (self:GetCharge() / 100), 25)
                        end
                    end

                    efdata = EffectData()
                    efdata:SetOrigin(hitpos)
                    efdata:SetEntity(self)
                    efdata:SetNormal(hitnormal)
                    util.Effect("rj_boltimpact", efdata)

                    if (ent:IsPlayer() or ent:IsNextBot()) and ent.Health and (ent:Health() > 0 or ent:GetMaxHealth() == 0) then --ew

                        sound.Play("ambient/machines/slicer"..math.random(2,3)..".wav", hitpos, 90, 100)

                        local tracew = {}
                        tracew.start = hitpos
                        tracew.endpos = hitpos + self.Vel / 25
                        tracew.mask = MASK_SHOT_HULL

                        tracew.filter = function(tr_ent)
                            if tr_ent ~= ent then
                                return true
                            end
                        end

                        local trw = util.TraceLine(tracew)

                        if self.DmgAmt >= ent:Health() and trw.Hit then

                            local pos = hitpos
                            local offpos = pos - (hitpos - trw.HitPos)

                            if ent:IsPlayer() then
                                ent:TakeDamageInfo(dmg)
                            end

                            self.Pinned = true
                            local rag = ent

                            if IsValid(ent) and offpos and (not ent:IsPlayer() or (ent:IsPlayer() and not ent:Alive())) and not self.PerformPin then

                                self.PerformPin = true

                                if ent:GetMoveType() == MOVETYPE_VPHYSICS then
                                    rag = ents.Create("prop_physics")
                                else
                                    rag = ents.Create("prop_ragdoll")
                                end

                                rag:SetModel(ent:GetModel())
                                rag:SetPos(offpos)
                                rag:SetAngles(ent:GetAngles())
                                rag:SetColor(ent:GetColor())
                                rag:SetMaterial(ent:GetMaterial())
                                rag:Spawn()
                                rag:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
                                rag:Fire("Kill", 1, 300)

                                for i=0,rag:GetPhysicsObjectCount() - 1 do

                                    local bone = rag:TranslatePhysBoneToBone(i)
                                    local phys = rag:GetPhysicsObjectNum(i)

                                    if phys then

                                        local bpos,bang = ent:GetBonePosition(bone)

                                        if bpos and bang then
                                            phys:SetPos(bpos)
                                            phys:SetAngles(bang)
                                        end

                                        phys:Wake()
                                        phys:SetVelocity(ent:GetVelocity())

                                    end

                                end

                                local bonetrace = {}
                                bonetrace.start = hitpos
                                bonetrace.endpos = hitpos + self.Vel / 25
                                bonetrace.filter = {self, self.Owner, "rj_bolt"}
                                bonetrace.mask = MASK_SHOT - CONTENTS_SOLID
                                local bonetr = util.TraceLine(bonetrace)

                                if IsValid(rag) then

                                    local bone = rag:GetPhysicsObjectNum(bonetr.PhysicsBone)

                                    if bone then

                                        bone:SetPos(offpos)
                                        self:SetPos(offpos)

                                        local hitent = trw.Entity

                                        if IsValid(hitent) and (not hitent:IsPlayer() and not hitent:IsNPC() and not hitent:IsNextBot() and hitent:GetMoveType() == MOVETYPE_VPHYSICS) then
                                            self:SetParent(hitent)
                                            rag:SetOwner(hitent:GetOwner() or hitent)
                                            constraint.Weld(rag, hitent, bonetr.PhysicsBone, 0, 0, false, true)
                                        elseif trw.HitWorld then
                                            bone:EnableMotion(false)
                                            timer.Simple(1,function()
                                                constraint.Weld(rag, game.GetWorld(), bonetr.PhysicsBone, 0, 0, false, true)
                                            end)
                                        end

                                    end

                                    if ent:IsPlayer() then
                                        local oldrag = ent:GetRagdollEntity()
                                        if IsValid(oldrag) then
                                            oldrag:Remove()
                                        end
                                    else
                                        ent:Remove()
                                    end

                                    if self:GetCharge() > 10 then
                                        rag:Ignite(10 * (self:GetCharge() / 100), 25)
                                        sound.Play("weapons/crossbow/bolt_skewer1.wav", rag:GetPos(), 90, 100)
                                    end

                                end

                            end

                        elseif self.DmgAmt >= ent:Health() and not trw.Hit then
                            self:SetNoDraw(true)
                            self:Remove()
                        end

                    end

                    if not self.Pinned then
                        ent:TakeDamageInfo(dmg)
                    end

                end

            else

                sound.Play("ambient/machines/catapult_throw.wav", hitpos, 90, 130)
                self:SetGrappled(true)

            end

            if self:GetAType() ~= "grapple" then
                self:Fire("kill", 1, 60)
            end

            self:SetHit(true)

        end

        if self:GetAType() == "grapple" and self:GetGrappled() and IsValid(self.Owner) then

            self.Owner.IsGrappling = true

            if self.Owner:KeyDown(IN_JUMP) then
                local vecSub = self:GetPos() - self.Owner:GetPos()
                local vecNormal = vecSub:GetNormalized()
                local vecFinal = (self.Owner:GetVelocity() + vecNormal - self.Owner:GetVelocity()) * 50
                self.Owner:SetVelocity(vecFinal)
            end

            if self.Owner:KeyDown(IN_RELOAD) or (self.Owner:IsPlayer() and not self.Owner:Alive() and self:GetHit()) then

                self:SetGrappled(false)
                self.Owner.IsGrappling = false

                sound.Play("physics/metal/metal_sheet_impact_bullet"..math.random(1,2)..".wav", hitpos, 90, 100)

                if self.Owner:Alive() then
                    self.Owner:EmitSound("weapons/crossbow/reload1.wav", 100, 100)
                end

                self:Fire("kill", 1, 60)

            end

        end

        if self:GetHit() and IsValid(self:GetAHitEnt()) and self:GetAHitEnt():Health() <= 0 and not self.PerformPin then
            self:SetNoDraw(true)
            self:Remove()
        end

        self.LastTrace = CurTime()
        self:NextThink(CurTime() + 0.01)
        return true

    end

    function ENT:OnRemove()
        if self.BurnSound then
            self.BurnSound:Stop()
        end
    end

    local function CrossbowDamageOverrides(ent, dmginfo)

        local attacker = dmginfo:GetAttacker()
        local inflictor = dmginfo:GetInflictor()

        if IsValid(attacker) and attacker == inflictor then
            if attacker:GetClass() == "entityflame" and IsValid(ent.FireCreditor) then
                dmginfo:SetInflictor(attacker)
                dmginfo:SetAttacker(ent.FireCreditor)
            end
        end

        if IsValid(ent) and dmginfo:IsFallDamage() and ent.IsGrappling then
            dmginfo:ScaleDamage(0.1)
        end

    end
    hook.Add("EntityTakeDamage","CrossbowDamageOverrides",CrossbowDamageOverrides)

    local function DenyBoltMoving(ply, ent)
        if ent:GetClass() == "rj_bolt" then return false end
    end
    hook.Add("PhysgunPickup", "DenyBoltPhysGunning", DenyBoltMoving)



end

scripted_ents.Register(ENT, "rj_bolt", true)

if CLIENT then

    local TRAIL = {}

    function TRAIL:Init(ed)

        self.LastPuff = CurTime()
        if not IsValid(ed:GetEntity()) then return end
        self.Ent = ed:GetEntity()
        self.Emitter = ParticleEmitter(self.Ent:GetPos())
        self.Emitter:SetNearClip(64,128)

        if IsValid(self.Ent) then
            self.Charge = self.Ent:GetCharge()
            self.FxScale = self.Ent:GetCharge() / 100
            self.AType = self.Ent:GetAType()
        else
            self.Charge = 0
            self.FxScale = 1
        end

    end

    function TRAIL:Think()

        if not IsValid(self.Ent) or (IsValid(self.Ent) and self.Ent:GetHit()) then return false end

        if self.LastPuff < CurTime() then

            local embers = self.Emitter:Add("effects/fire_embers"..math.random(1,3), self.Ent:GetPos())

            for i=1,16 do

                if embers then

                    embers:SetColor(255, 200, 170)
                    embers:SetVelocity(VectorRand():GetNormal() * math.random(-50, 50))
                    embers:SetRoll(math.Rand(0, 360))
                    embers:SetRollDelta(math.Rand(-2, 2))
                    embers:SetDieTime(1.0)
                    embers:SetStartSize(2 * (self.FxScale + 1))
                    embers:SetStartAlpha(225)
                    embers:SetEndSize(0)
                    embers:SetEndAlpha(0)

                end

            end

            local fire = self.Emitter:Add("particles/flamelet"..math.random(1,5), self.Ent:GetPos())

            for i=1,16 do

                if fire then

                    fire:SetColor(255, 130, 100)
                    fire:SetVelocity(VectorRand():GetNormal() * math.random(-0, 0))
                    fire:SetRoll(math.Rand(0, 360))
                    fire:SetRollDelta(math.Rand(-4, 4))
                    fire:SetDieTime(0.15)
                    fire:SetStartSize(10 * self.FxScale)
                    fire:SetStartAlpha(255)
                    fire:SetEndSize(0)
                    fire:SetEndAlpha(255)

                end

            end

            local fire2 = self.Emitter:Add("effects/fire_cloud"..math.random(1,2), self.Ent:GetPos())

            for i=1,16 do

                if fire2 then

                    fire2:SetColor(255, 190, 130)
                    fire2:SetVelocity(VectorRand():GetNormal() * math.random(-10, 10))
                    fire2:SetRoll(math.Rand(0, 360))
                    fire2:SetRollDelta(math.Rand(-4, 4))
                    fire2:SetDieTime(0.05)
                    fire2:SetStartSize(15 * self.FxScale)
                    fire2:SetStartAlpha(200)
                    fire2:SetEndSize(0)
                    fire2:SetEndAlpha(100)

                end

            end

            local fire3 = self.Emitter:Add("effects/fire_cloud"..math.random(1,2), self.Ent:GetPos())

            for i=1,8 do

                if fire3 then

                    fire3:SetColor(255, 255, 255)
                    fire3:SetVelocity(VectorRand():GetNormal() * math.random(-10, 10))
                    fire3:SetRoll(math.Rand(0, 360))
                    fire3:SetRollDelta(math.Rand(-4, 4))
                    fire3:SetDieTime(0.05)
                    fire3:SetStartSize(10 * self.FxScale)
                    fire3:SetStartAlpha(255)
                    fire3:SetEndSize(1)
                    fire3:SetEndAlpha(255)

                end

            end

            if self.Charge == 100 then

                local heat = self.Emitter:Add("sprites/heatwave", self.Ent:GetPos())

                for i=1,2 do

                    if heat then

                        heat:SetColor(50, 50, 50)
                        heat:SetVelocity(VectorRand():GetNormal() * math.random(-100, 100))
                        heat:SetRoll(math.Rand(0, 360))
                        heat:SetRollDelta(math.Rand(-2, 2))
                        heat:SetDieTime(1.5)
                        heat:SetStartSize(25)
                        heat:SetStartAlpha(50)
                        heat:SetEndSize(0)
                        heat:SetEndAlpha(0)

                    end

                end

                local fire4 = self.Emitter:Add("effects/fire_cloud"..math.random(1,2), self.Ent:GetPos())

                for i=1,4 do

                    if fire4 then

                        fire4:SetColor(255, 255, 255)
                        fire4:SetVelocity(VectorRand():GetNormal() * math.random(-10, 10))
                        fire4:SetRoll(math.Rand(0, 360))
                        fire4:SetRollDelta(math.Rand(-4, 4))
                        fire4:SetDieTime(0.3)
                        fire4:SetStartSize(20)
                        fire4:SetStartAlpha(255)
                        fire4:SetEndSize(1)
                        fire4:SetEndAlpha(255)

                    end

                end

                local smoke = self.Emitter:Add("particle/particle_smokegrenade", self.Ent:GetPos())

                for i=1,8 do

                    if smoke then
                        smoke:SetColor(50, 50, 50)
                        smoke:SetVelocity(VectorRand():GetNormal() * math.random(-30, 30))
                        smoke:SetRoll(math.Rand(0, 360))
                        smoke:SetRollDelta(math.Rand(-2, 2))
                        smoke:SetDieTime(2)
                        smoke:SetStartSize(20)
                        smoke:SetStartAlpha(200)
                        smoke:SetEndSize(40)
                        smoke:SetEndAlpha(0)
                    end

                end

            end

            local glow = self.Emitter:Add("sprites/light_glow02_add", self.Ent:GetPos())

            for i=1,5 do

                if glow then

                    glow:SetColor(255, 75, 0)
                    glow:SetVelocity(VectorRand():GetNormal() * math.random(-0, 0))
                    glow:SetRoll(math.Rand(0, 360))
                    glow:SetRollDelta(math.Rand(-4, 4))
                    glow:SetDieTime(0.025)
                    glow:SetStartSize(20 * (self.FxScale + 1))
                    glow:SetStartAlpha(200)
                    glow:SetEndSize(0)
                    glow:SetEndAlpha(200)

                end

            end

            local flare = self.Emitter:Add("sprites/light_glow02_add", self.Ent:GetPos())

            for i=1,4 do

                if flare then

                    flare:SetColor(255, 190, 150)
                    flare:SetVelocity(VectorRand():GetNormal() * math.random(-0, 0))
                    flare:SetRoll(math.Rand(0, 360))
                    flare:SetRollDelta(math.Rand(-4, 4))
                    flare:SetDieTime(0.01)
                    flare:SetStartSize(40 * self.FxScale)
                    flare:SetStartAlpha(255)
                    flare:SetEndSize(0)
                    flare:SetEndAlpha(255)

                end

            end

            self.LastPuff = CurTime() + 0.01

        end

        return true

    end

    function TRAIL:Render()
        return false
    end

    effects.Register(TRAIL,"rj_bolttrail",true)

    local FSPLODE = {}

    function FSPLODE:Init(data)

        self.Pos = data:GetOrigin()
        self.Normal = data:GetNormal():Angle() + Angle(0.01, 0.01, 0.01)

        local trdata = {}
        trdata.start = self.Pos
        trdata.endpos = self.Pos + data:GetNormal() * -1
        local tr = util.TraceLine(trdata)
        util.Decal("Scorch", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)

        self.DieTime = CurTime() + 0.5
        self.FadeSpeed = 5

        self.Emitter = ParticleEmitter(self.Pos)
        self.Emitter:SetNearClip(128,192)

        local vOrig = self.Pos

        for i=1,24 do

            local smoke = self.Emitter:Add("particle/particle_smokegrenade", vOrig)

            if smoke then

                smoke:SetColor(0, 0, 0)
                smoke:SetVelocity(VectorRand():GetNormal() * math.random(125, 225))
                smoke:SetRoll(math.Rand(0, 360))
                smoke:SetRollDelta(math.Rand(-2, 2))
                smoke:SetDieTime(1)
                smoke:SetLifeTime(0)
                smoke:SetStartSize(50)
                smoke:SetStartAlpha(255)
                smoke:SetEndSize(125)
                smoke:SetEndAlpha(0)
                smoke:SetGravity(Vector(0,0,0))

            end

        end

        for i=1,8 do

            local flash = self.Emitter:Add("effects/muzzleflash1", vOrig)

            if flash then

                flash:SetColor(255, 255, 255)
                flash:SetVelocity(VectorRand():GetNormal() * math.random(20, 50))
                flash:SetRoll(math.Rand(0, 360))
                flash:SetDieTime(0.10)
                flash:SetLifeTime(0)
                flash:SetStartSize(80)
                flash:SetStartAlpha(255)
                flash:SetEndSize(100)
                flash:SetEndAlpha(0)
                flash:SetGravity(Vector(0,0,0))

            end

        end

        for i=1,20 do

            local fire = self.Emitter:Add("particles/flamelet"..math.random(1,5), vOrig)

            if fire then

                fire:SetColor(255, 150, 50)
                fire:SetVelocity(VectorRand():GetNormal() * math.random(200, 600))
                fire:SetRoll(math.Rand(0, 360))
                fire:SetRollDelta(math.Rand(-2, 2))
                fire:SetDieTime(0.05)
                fire:SetLifeTime(0)
                fire:SetStartSize(5)
                fire:SetStartAlpha(255)
                fire:SetEndSize(100)
                fire:SetEndAlpha(0)
                fire:SetGravity(Vector(0,0,50))

            end

        end

        sound.Play("ambient/fire/gascan_ignite1.wav", vOrig, 100, 100)
        sound.Play("weapons/explode"..math.random(3,4)..".wav", vOrig, 100, 100)

    end

    function FSPLODE:Think()

        if self.DieTime and CurTime() > self.DieTime then
            return false
        end

        return true

    end

    function FSPLODE:Render()
    end

    effects.Register(FSPLODE, "rj_boltimpact_explosive", true)

    local FIREHIT = {}

    function FIREHIT:Init(data)

        self.Pos = data:GetOrigin()
        self.Ent = data:GetEntity()
        self.Normal = data:GetNormal():Angle() + Angle(0.01, 0.01, 0.01)

        if IsValid(self.Ent) then
            self.FxScale = self.Ent:GetCharge() / 100
        else
            self.FxScale = 1
        end

        self.DieTime = CurTime() + 0.5
        self.FadeSpeed = 5

        self.Emitter = ParticleEmitter(self.Pos)
        self.Emitter:SetNearClip(128,192)

        local vOrig = self.Pos

        local trdata = {}
        trdata.start = self.Pos
        trdata.endpos = self.Pos + data:GetNormal() * -10
        if IsValid(self.Ent) then
            trdata.filter = self.Ent
        end
        local tr = util.TraceLine(trdata)

        local ef = EffectData()
        ef:SetStart(self:GetVelocity():GetNormalized() * -1)
        ef:SetOrigin(tr.HitPos)
        ef:SetStart(self.Pos)
        ef:SetSurfaceProp(tr.SurfaceProps)
        ef:SetHitBox(tr.HitBox)
        ef:SetNormal(tr.HitNormal)
        ef:SetDamageType(DMG_BULLET)
        ef:SetScale(1)
        ef:SetMagnitude(1)
        ef:SetEntity(tr.Entity or game.GetWorld())

        util.Effect("Impact", ef)

        for i=1,8 do

            local flash = self.Emitter:Add("effects/muzzleflash1", vOrig)

            if flash then

                flash:SetColor(255, 255, 255)
                flash:SetVelocity(VectorRand():GetNormal() * math.random(20, 50))
                flash:SetRoll(math.Rand(0, 360))
                flash:SetDieTime(0.10)
                flash:SetLifeTime(0)
                flash:SetStartSize(5 * self.FxScale)
                flash:SetStartAlpha(255)
                flash:SetEndSize(10 * self.FxScale)
                flash:SetEndAlpha(0)
                flash:SetGravity(Vector(0,0,0))

            end

        end

        for i=1,20 do

            local fire = self.Emitter:Add("particles/flamelet"..math.random(1,5), vOrig)

            if fire then

                fire:SetColor(255, 150, 50)
                fire:SetVelocity(VectorRand():GetNormal() * math.random(200, 600))
                fire:SetRoll(math.Rand(0, 360))
                fire:SetRollDelta(math.Rand(-2, 2))
                fire:SetDieTime(0.05)
                fire:SetLifeTime(0)
                fire:SetStartSize(2.5 * self.FxScale)
                fire:SetStartAlpha(255)
                fire:SetEndSize(5 * self.FxScale)
                fire:SetEndAlpha(0)
                fire:SetGravity(Vector(0,0,50))

            end

        end

    end

    function FIREHIT:Think()

        if self.DieTime and CurTime() > self.DieTime then
            return false
        end

        return true

    end

    function FIREHIT:Render()
    end

    effects.Register(FIREHIT,"rj_boltimpact",true)

end

-- 37062385

