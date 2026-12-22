-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/pp_tactical_bomb.lua
if SERVER then AddCSLuaFile() end
ENT.Type="anim" ENT.Base="base_anim" ENT.PrintName="C4 à minuteur"
ENT.Spawnable=false ENT.RenderGroup=RENDERGROUP_BOTH
ENT.DoNotDuplicate=true ENT.DisableDuplicator=true ENT.CanDrag=false
function ENT:Initialize()
    if not SERVER then return end
    self:SetModel(PPTacticalBombs.Config.Model) self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_BBOX) self:SetCollisionBounds(Vector(-10,-8,0),Vector(10,8,8))
    self:SetUseType(SIMPLE_USE) self:SetHealth(20)
    self.PPArmedAt=CurTime()+PPTacticalBombs.Config.ArmingDelay
    self.PPDetonateAt=self.PPArmedAt+math.Clamp(self.PPSeconds or 30,
        PPTacticalBombs.Config.TimerMin,PPTacticalBombs.Config.TimerMax)
    self:SetNWBool("PPBomb.Training", self.PPTraining == true)
    self:SetNWFloat("PPBomb.ArmedAt",self.PPArmedAt)
    self:SetNWFloat("PPBomb.DetonateAt",self.PPDetonateAt)
end
if SERVER then
    function ENT:PPOnEMPStart(state)
        self.PPEMPHold = true
        if IsValid(self.PPDefuser) then PPTacticalBombs.Close(self.PPDefuser) end
    end

    function ENT:PPOnEMPEnd(state)
        if not self.PPEMPHold then return end
        self.PPEMPHold = nil
        local pause = math.max(0, math.min(CurTime(), state.expires) - state.started)
        if self.PPArmedAt > state.started then
            self.PPArmedAt = self.PPArmedAt + pause
            self:SetNWFloat("PPBomb.ArmedAt", self.PPArmedAt)
        end
        self.PPDetonateAt = self.PPDetonateAt + pause
        self:SetNWFloat("PPBomb.DetonateAt", self.PPDetonateAt)
        self:NextThink(CurTime())
    end

    function ENT:Use(p) PPTacticalBombs.StartDefuse(p,self) end
    function ENT:Detonate()
        if self.PPExploded or self.PPEMPHold then return end
        self.PPExploded=true
        local B=PPTacticalBombs
        for p,s in pairs(B.Sessions) do if s.bomb==self then B.Close(p) end end
        local owner=IsValid(self.PPPlacer) and self.PPPlacer or game.GetWorld()
        local pos=self:GetPos()+Vector(0,0,8)
        if self.PPTraining then
            local stun = ents.Create("arc9_cod2019_thrownstun")
            if IsValid(stun) then
                stun:SetOwner(owner)
                stun:SetPos(pos)
                stun.PPTraining = true
                stun:Spawn()
                stun:Detonate()
            end
            self:Remove()

            return
        end
        util.BlastDamage(self,owner,pos,B.Config.BlastRadius,B.Config.Damage)
        local effect=EffectData() effect:SetOrigin(pos) effect:SetScale(2)
        util.Effect("ThumperDust",effect,true,true) util.Effect("Explosion",effect,true,true)
        effect:SetEntity(self) effect:SetNormal(self:GetUp()) effect:SetRadius(67) effect:SetMagnitude(18)
        util.Effect("m9k_gdcw_cinematicboom",effect,true,true)
        self:EmitSound(B.Sounds.Explode,100,100,1)
        ARC9.PPShake(self,pos,40,255,2.5,1250)
        self:Remove()
    end
    function ENT:OnTakeDamage(dmg) if dmg:GetDamage()>=10 then self:Detonate() end end
    function ENT:Think()
        if self.PPEMPHold then self:NextThink(PPGM.EMP.Until(self) + 0.1) return true end
        if CurTime()>=self.PPDetonateAt then self:Detonate() return end
        if (self.PPNextBeep or 0)<=CurTime() then
            self.PPNextBeep=CurTime()+math.Clamp((self.PPDetonateAt-CurTime())/30,.25,2)
            self:EmitSound(PPTacticalBombs.Sounds.Beep,60,100,.35)
        end
        self:NextThink(CurTime()+.1) return true
    end
    function ENT:OnRemove()
        local B=PPTacticalBombs
        B.Active[self]=nil
        for p,s in pairs(B.Sessions) do if s.bomb==self then B.Close(p) end end
    end
else
    function ENT:Draw()
        self:DrawModel()
        if PPGM.EMP.Active(self) then return end
        if LocalPlayer():GetPos():DistToSqr(self:GetPos())>1000^2 then return end
        local angle=self:GetAngles() angle:RotateAroundAxis(angle:Up(),278.5)
        local pos=self:GetPos()+self:GetUp()*7-self:GetRight()*.5+self:GetForward()*1.15
        cam.Start3D2D(pos,angle,.07)
        if self:GetNWBool("PPBomb.Training") then
            draw.SimpleText("EXERCICE", "DermaDefaultBold", 31, -42, color_white, TEXT_ALIGN_CENTER)
        end
        draw.SimpleText(PPTacticalBombs.FormatTime(self:GetNWFloat("PPBomb.DetonateAt",0)-CurTime()),
            "CloseCaption_Normal",31,-22,Color(210,35,35),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

