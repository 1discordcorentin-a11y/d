-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_pp_electric_baton.lua
if SERVER then AddCSLuaFile() end
SWEP.Base="weapon_base"
SWEP.PrintName="Matraque électrique"
SWEP.Author="Projet Patate"
SWEP.Category="Projet Patate"
SWEP.Instructions="Clic gauche : repousser. Clic droit : 5 dégâts. Maintenir R : armer (10 dégâts ; trois coups électriques rendent inconscient 30 secondes)."
SWEP.Spawnable=true
SWEP.UseHands=true
SWEP.ViewModel="models/weapons/c_stunstick.mdl"
SWEP.WorldModel="models/weapons/w_stunbaton.mdl"
SWEP.ViewModelFOV=58
SWEP.DrawAmmo=false
SWEP.DrawCrosshair=true
SWEP.Slot=0
SWEP.SlotPos=4
SWEP.Primary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}
SWEP.Secondary={ClipSize=-1,DefaultClip=-1,Automatic=false,Ammo="none"}
function SWEP:SetupDataTables()
    self:NetworkVar("Bool",0,"Charged")
    self:NetworkVar("Float",0,"SwingEnd")
end
function SWEP:BatonHold()
    return (self:GetCharged() or self:GetSwingEnd()>CurTime()) and "melee" or "normal"
end
function SWEP:ApplyBatonHold(hold)
	self:SetHoldType(hold)
	self.PPBatonHold = hold
end

function SWEP:Initialize()
	self:ApplyBatonHold(self:BatonHold())
end

local function resetSwing(weapon)
	-- OwnerChanged peut aussi arriver chez un observateur, après SwingEnd.
	if SERVER or (not game.SinglePlayer() and weapon:GetOwner() == LocalPlayer()) then
		weapon:SetSwingEnd(0)
	end
end

local function playSwing(ply)
	local gesture = ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE
	local sequence = ply:SelectWeightedSequence(gesture)
	if not sequence or sequence < 0 then return false end
	if PPAnimationSafety and PPAnimationSafety.ValidSequence and not PPAnimationSafety.ValidSequence(ply, sequence) then
		return false
	end

	ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, gesture, true)

	return true
end

function SWEP:SetCharge(on)
    if self:GetCharged()==on then return end
    self:SetCharged(on) self:ApplyBatonHold(self:BatonHold())
    if SERVER then
        self:EmitSound(on and "weapons/stunstick/spark1.wav" or "weapons/stunstick/spark2.wav",80,on and 115 or 85,1,CHAN_ITEM)
        if on then
            if not self.PPBatonHum then self.PPBatonHum=CreateSound(self,"ambient/energy/electric_loop.wav") end
            if self.PPBatonHum then self.PPBatonHum:PlayEx(.45,105) end
        elseif self.PPBatonHum then self.PPBatonHum:Stop() end
    end
end
function SWEP:Think()
    local ply=self:GetOwner()
    local on=IsValid(ply) and ply:IsPlayer() and ply:Alive() and ply:GetActiveWeapon()==self
        and ply:KeyDown(IN_RELOAD) and not PPGM.EMP.Active(ply) and not ply:InVehicle() and not ply.WakeTime and not ply.TranqTime
    if SERVER then self:SetCharge(on) end

    local hold=self:BatonHold()
    if self.PPBatonHold~=hold then self:ApplyBatonHold(hold) end
    if self.PPBatonIdleAt and CurTime()>=self.PPBatonIdleAt then
        self.PPBatonIdleAt=nil
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
end
function SWEP:Reload() end
function SWEP:Deploy()
	resetSwing(self)
    if SERVER then self:SetCharge(false) end
    self:ApplyBatonHold(self:BatonHold())

    self:SendWeaponAnim(ACT_VM_IDLE)
    self.PPBatonIdleAt=nil
    if CLIENT then self.PPBatonRaise=0 end
    return true
end
function SWEP:StopCharge()
    self.PPBatonIdleAt=nil
	resetSwing(self)
    if SERVER then self:SetCharge(false) end
    self:ApplyBatonHold(self:BatonHold())
    if self.PPBatonHum then self.PPBatonHum:Stop() end
    if CLIENT and IsValid(self.PPBatonWorld) then self.PPBatonWorld:Remove() self.PPBatonWorld=nil end
end
function SWEP:Holster() self:StopCharge() return true end
function SWEP:OnRemove() self:StopCharge() end
function SWEP:OnDrop() self:StopCharge() end
function SWEP:OwnerChanged() self:StopCharge() end
function SWEP:Strike(damaging)
    local ply=self:GetOwner()
    if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() or ply:InVehicle()
        or ply.WakeTime or ply.TranqTime or not PPBaton then return end
    local powered = self:GetCharged() and ply:KeyDown(IN_RELOAD) and not PPGM.EMP.Active(ply)
    local cfg=PPBaton.Config
    self:SetNextPrimaryFire(CurTime()+cfg.AttackDelay) self:SetNextSecondaryFire(CurTime()+cfg.AttackDelay)
    if CLIENT and not IsFirstTimePredicted() then return end
    local untilTime=CurTime()+math.max(cfg.AttackDelay,.5)
    self:SetSwingEnd(untilTime)
    self:ApplyBatonHold("melee")
    local vm=ply:GetViewModel()
    local activity=ACT_VM_HITCENTER
    if IsValid(vm) and vm:SelectWeightedSequence(activity)<0 then activity=ACT_VM_PRIMARYATTACK end
    self:SendWeaponAnim(activity)

	if not playSwing(ply) then ply:SetAnimation(PLAYER_ATTACK1) end
    self.PPBatonIdleAt=untilTime

    self:EmitSound("weapons/stunstick/stunstick_swing1.wav",80,100,1,CHAN_WEAPON)
    if CLIENT then return end
    ply:LagCompensation(true)
    local start=ply:GetShootPos()
    local tr=util.TraceHull({start=start,endpos=start+ply:GetAimVector()*cfg.Reach,
        mins=Vector(-6,-6,-6),maxs=Vector(6,6,6),filter=ply,mask=MASK_SHOT_HULL})
    ply:LagCompensation(false)
    if not tr.Hit then return end
    local target=tr.Entity
    if IsValid(target) and PPLimbo and not PPLimbo.CanInteract(ply,target) then return end
    if IsValid(target) and target:IsPlayer() and PPBaton.Protected(target) then return end
    local fx=EffectData() fx:SetOrigin(tr.HitPos) fx:SetNormal(tr.HitNormal)
    if powered then util.Effect("StunstickImpact",fx,true,true) end

    sound.Play("weapons/stunstick/stunstick_fleshhit1.wav",tr.HitPos,85,math.random(95,105),1)
    if not IsValid(target) then return end
    local living=target:IsPlayer() or target:IsNPC() or target:IsNextBot()
    if living then
        local push=(target:GetPos()-ply:GetPos()) push.z=0 push:Normalize()
        target:SetVelocity(push*cfg.Push+Vector(0,0,12))
    end
    if not damaging then return end
    local before=target:Health()+(target:IsPlayer() and target:Armor() or 0)
    local dmg=DamageInfo()
    dmg:SetAttacker(ply) dmg:SetInflictor(self) dmg:SetDamage(powered and cfg.Damage or 5)
    dmg:SetDamageType(powered and bit.bor(DMG_CLUB,DMG_SHOCK) or DMG_CLUB) dmg:SetDamagePosition(tr.HitPos)
    dmg:SetDamageForce(vector_origin) target:TakeDamageInfo(dmg)
    if powered and target:IsPlayer() and target:Alive() and target:Health()+target:Armor()<before then PPBaton.RecordHit(target, ply) end
end
function SWEP:PrimaryAttack() self:Strike(false) end
function SWEP:SecondaryAttack() self:Strike(true) end
if CLIENT then
    function SWEP:GetViewModelPosition(pos,ang)
        local forward,right,up=ang:Forward(),ang:Right(),ang:Up()

        local result=pos+right*1.4+forward*2.5-up*4.5
        local rotation=Angle(ang.p,ang.y,ang.r)
        rotation:RotateAroundAxis(right,7)
        rotation:RotateAroundAxis(forward,9)
        local breathing=math.sin(CurTime()*1.9)*.08
        return result+up*breathing,rotation
    end
	-- L’attaque prédite anime déjà son porteur. Les autres clients, y compris
	-- après une entrée dans la PVS, rejouent chaque échéance encore active une fois.
	local function syncObserverPose(weapon, ply)
		if ply == LocalPlayer() and not game.SinglePlayer() then return end
		if weapon:GetOwner() ~= ply or not ply:Alive() or ply:InVehicle() or ply:IsDormant() then return end

		local hold = weapon:BatonHold()
		if weapon.PPBatonHold ~= hold then weapon:ApplyBatonHold(hold) end
		local deadline = weapon:GetSwingEnd()
		if deadline <= CurTime() or deadline <= (weapon.PPBatonObservedSwing or 0) then return end

		-- Un modèle encore en chargement peut momentanément refuser la séquence.
		if playSwing(ply) then weapon.PPBatonObservedSwing = deadline end
	end

    function SWEP:DrawHeldModel(ply)
        if self.PPBatonDrawing or not IsValid(ply) or not ply:IsPlayer()
            or ply:GetNoDraw() or ply:GetColor().a<=0 then return end

		syncObserverPose(self, ply)
		local disguise = PPChar and PPChar.Disguise
		local cover = disguise and disguise.DrawingPlayer == ply and disguise.Drawing
		local body = IsValid(cover) and cover or ply
		local bone = body:LookupBone("ValveBiped.Bip01_R_Hand")
		local hand = bone and body:GetBoneMatrix(bone)
        if not hand then return end
        self.PPBatonDrawing=true
        local ok,err=xpcall(function()
        local model=self.PPBatonWorld

        if IsValid(model) and (IsValid(model:GetParent()) or not model.PPGripPos) then
            model:Remove() self.PPBatonWorld=nil model=nil
        end
        if not IsValid(model) then
            model=ClientsideModel(self.WorldModel,RENDERGROUP_BOTH)
            if not IsValid(model) then return end
            self.PPBatonWorld=model model:SetNoDraw(true)
            model:SetPos(vector_origin) model:SetAngles(angle_zero)
            model:SetupBones()
            local gripBone=model:LookupBone("ValveBiped.Bip01_R_Hand")
            local grip=gripBone and model:GetBoneMatrix(gripBone)
            if not grip then model:Remove() self.PPBatonWorld=nil return end

            model.PPGripPos,model.PPGripAng=WorldToLocal(vector_origin,angle_zero,grip:GetTranslation(),grip:GetAngles())
        end
		local scale = body:GetModelScale()
        local pos,ang=LocalToWorld(model.PPGripPos*scale,model.PPGripAng,hand:GetTranslation(),hand:GetAngles())
        model:SetModelScale(scale,0) model:SetPos(pos) model:SetAngles(ang)
        model:SetColor(ply:GetColor()) model:SetRenderMode(ply:GetRenderMode())
        model:SetupBones() model:DrawModel()
        if self:GetCharged() and PPBaton then PPBaton.DrawElectric(model,false) end
        end,debug.traceback)
        self.PPBatonDrawing=false
        if not ok and (self.PPBatonNextRenderError or 0)<=RealTime() then
            self.PPBatonNextRenderError=RealTime()+30
            ErrorNoHalt("[PP Matraque] Rendu interrompu : "..tostring(err).."\n")
        end
    end
    function SWEP:DrawWorldModel()
        if IsValid(self:GetOwner()) then return end
        self:DrawModel()
        if self:GetCharged() and PPBaton then PPBaton.DrawElectric(self,false) end
    end
    function SWEP:ViewModelDrawn(vm)
        if not IsValid(vm) and IsValid(self:GetOwner()) then vm=self:GetOwner():GetViewModel() end
        if self:GetCharged() and PPBaton then PPBaton.DrawElectric(vm,true) end
    end
end

