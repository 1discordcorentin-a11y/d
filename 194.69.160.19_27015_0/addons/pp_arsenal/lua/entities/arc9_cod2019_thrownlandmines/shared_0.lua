-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_thrownlandmines/shared.lua
AddCSLuaFile()

ENT.Base = "arc9_cod2019_plantable"
ENT.PrintName = "Mine de proximité"

ENT.Model = "models/weapons/w_eq_landmines_dropped.mdl"
ENT.WeaponClass = "arc9_cod2019_nade_landmines"
ENT.Bury = 3
ENT.DetectionRange = 96
ENT.ArmDelay = 3
ENT.Radius = 300
ENT.SpinAngles = Vector(0, 0, 900)

ENT.MinS = Vector(-6, -6, 0)
ENT.MaxS = Vector(6, 6, 3)

PrecacheParticleSystem("small_smoke_effect3")

if CLIENT then
    killicon.Add( "arc9_cod2019_thrownlandmines", "VGUI/killicons/cod2019_landmines", Color(251, 85, 25, 255))
end

function ENT:OnPlant()
    self:EmitSound("weapons/cod2019/throwables/mine/proxy_plant_01.ogg", 75, 100, 1, CHAN_AUTO)
    ParticleEffect("small_smoke_effect3", self:GetPos(), self:GetAngles(), nil)
end

function ENT:Think()
    if PPGM.EMP.Active(self) and self:GetArmed() then
        if SERVER then self:NextThink(PPGM.EMP.Until(self)) return true end
        return
    end
    if SERVER and self:GetArmed() and not self.Primed then
        for _, i in ipairs(ents.FindInSphere(self:GetPos(), self.DetectionRange)) do
            if PPLimbo and PPLimbo.IsSeparated(self, i) then continue end
			if PPStaffSafety and PPStaffSafety.IsProtectedNoClip(i) then continue end
            if IsValid(i) and ((i:IsPlayer() and i:GetVelocity():Length2DSqr() >= 22500) or i:IsNPC() or i:IsNextBot() or i:IsVehicle()) then
                self.Primed = true
                timer.Simple(0.75, function()
                    if not IsValid(self) then return end
                    if PPGM.EMP.Active(self) then self.Primed = false return end
                    self:Detonate()
                end)
                break
            end
        end

        self:NextThink(CurTime() + 0.25)
        return true
    elseif SERVER and self.Primed then
        local effectData = EffectData()
        effectData:SetEntity(self)
        effectData:SetOrigin(self:GetPos())
        util.Effect("cod2019_effect_semtex", effectData)
        self:NextThink(CurTime() + 0.075)
        return true
    end
end

function ENT:Detonate()
    if SERVER then
        if not self:IsValid() then return end
        local pos = self:GetPos() + self:GetUp() * 6
        local effectdata = EffectData()
        effectdata:SetOrigin(pos)
        effectdata:SetStart(pos)
        effectdata:SetRadius(512)
        effectdata:SetEntity(self)

        if self:WaterLevel() >= 1 then
            util.Effect("WaterSurfaceExplosion", effectdata)
        else
            --ParticleEffect("explosion_grenade", pos, self:GetAngles(), nil)
            util.Effect("cod2019_grenade_explosion", effectdata)
            self:EmitSound("COD2019.Mine.Explode")
            local spos = pos

            local trs = util.TraceLine({
                start = spos + Vector(0, 0, 64),
                endpos = spos + Vector(0, 0, -32),
                filter = self
            })
            util.Decal("Scorch", trs.HitPos + trs.HitNormal, trs.HitPos - trs.HitNormal)
        end

        local oldowner = self.Attacker or self:GetOwner()
        if not IsValid(oldowner) then
            oldowner = self
        end

        local d = Lerp(self:GetUp():Dot(Vector(0, 0, 1)), 0.5, 1)
        --self:SetOwner(NULL)
        util.BlastDamage(self, oldowner, pos, 127, 150 * d)
        util.BlastDamage(self, oldowner, pos, 241, 82 * d)
        self:Remove()
    end
end

local flare = CLIENT and Material("effects/blueflare1")
function ENT:Draw()
    if CLIENT then
        self:DrawModel()

        if self:GetArmed() and not PPGM.EMP.Active(self) and math.sin(self.SpawnTime + CurTime() * 2) >= 0.8 then
            local pos = self:GetPos() + self:GetUp() * 4
            cam.Start3D() -- Start the 3D function so we can draw onto the screen.
            render.SetMaterial(flare) -- Tell render what material we want, in this case the flash from the gravgun
            render.DrawSprite(pos, 12, 12, Color(255, 0, 0)) -- Draw the sprite in the middle of the map, at 16x16 in it's original colour with full alpha.
            cam.End3D()
        end
    end
end

