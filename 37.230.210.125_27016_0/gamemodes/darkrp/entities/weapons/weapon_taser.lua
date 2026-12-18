-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_taser.lua
SWEP.Base = 'weapon_rp_base'
SWEP.PrintName = 'Тазер'
SWEP.Category = 'RP'
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.DrawCrosshair = true
SWEP.Spawnable = true
SWEP.ViewModel = Model('models/weapons/c_pistol.mdl')
SWEP.WorldModel = Model('models/weapons/w_pistol.mdl')
SWEP.ViewModelFOV = 55
SWEP.HoldType = 'revolver'
SWEP.UseHands = true
SWEP.PrimarySound = Sound('weapons/mortar/mortar_fire1.wav')
SWEP.SecondarySound = Sound('ambient/energy/spark5.wav')
SWEP.HitDistance = 800
SWEP.Primary.Automatic = false
SWEP.EffectActive = 10
SWEP.Delay = 3.5
local hookCable = Material('sprites/physbeama')

if CLIENT then
	local color_bg = Color(0, 0, 0)
	local color_outline = Color(245, 245, 245)
	local math_clamp = math.Clamp
	local Color = Color
	local cam = cam

	function SWEP:DrawHUD()
		if (not LocalPlayer():Alive()) then return end
		local w, h = 150, 25
		local x, y = ScrW() - w - 30, ScrH() - h - 30
		local vm = self.Owner:GetViewModel()
		if (not IsValid(vm)) then return end
		render.SetMaterial(hookCable)
		local att = vm:GetAttachment(1)

		cam.Start3D()
			if IsValid(self:GetBolt()) then
				render.DrawBeam(att and att.Pos + Vector(2.5, 0, 3) or self.Owner:GetShootPos(), self:GetBolt():GetPos(), 3, 0, 2, Color(0, 255, 255, 255))
			else
				render.DrawBeam(self:GetPos(), self:GetPos(), 1, 0, 2, Color(255, 255, 255, 255))
			end
		cam.End3D()
	end

	function SWEP:DrawWorldModel()
		self:DrawModel()
		local att = self:GetAttachment(1)
		if IsValid(self:GetBolt()) and IsValid(self.Owner) then
			render.SetMaterial(hookCable)
			render.DrawBeam(self:GetBolt():GetPos(), att and att.Pos or self.Owner:GetShootPos(), 3, 0, 2, Color(0, 255, 255, 255))
		end
	end
end

function SWEP:SetupDataTables()
	self:NetworkVar('Entity', 0, 'Bolt')
end

function SWEP:Trace()
    local startpos = self.Owner:GetShootPos()
    local dir = self.Owner:GetAimVector()
    local len = self.HitDistance

    local tr = util.TraceLine({
        start = startpos,
        endpos = startpos + dir * len,
        filter = self.Owner
    })

    return tr
end

function SWEP:PullToGround(target)
    local pos = target:GetPos()
    local trace = util.TraceLine({
        start = pos,
        endpos = pos - Vector(0, 0, 10000),
        filter = target
    })

    if trace.Hit then
        local tpos = trace.HitPos + Vector(0, 0, target:GetCollisionBounds().z)
        local smooth = .6
        local startt = CurTime()
        local endtime = startt + smooth
        local startp = target:GetPos()
        local ind = target:EntIndex()

        timer.Create('PullToGround_' .. ind, .01, 0, function()
            if not IsValid(target) then
                timer.Remove('PullToGround_' .. ind)
                return
            end

            local cr = CurTime()
            local t = (cr - startt) / (endtime - startt)
            if t >= 1 then
                target:SetPos(tpos)
                timer.Remove('PullToGround_' .. ind)
            else
                target:SetPos(LerpVector(t, startp, tpos))
            end
        end)
    end
end

function SWEP:CheckWep(target)
    local wep = target:GetActiveWeapon()
    if not IsValid(wep) then return true end
    local active = wep:GetClass()
    if active == 'weapon_shield' then
        local tdir = (target:GetPos() - self.Owner:GetPos()):GetNormalized()
        local tforward = target:EyeAngles():Forward()
        local dot = tdir:Dot(tforward)
        return dot >= 0
    else
        return true
    end
end

function SWEP:PrimaryAttack()
    local wl = self.Owner:WaterLevel()
    if not IsValid(self.Owner) or IsValid(self:GetBolt()) or wl >= 3 then return end
    self.Weapon:EmitSound(self.PrimarySound)
    self.Weapon:SetNextPrimaryFire(CurTime() + self.Delay)
    self.Weapon:SetNextSecondaryFire(CurTime() + self.Delay)

    if SERVER then
        self.Owner:SetAnimation(PLAYER_ATTACK1)
        self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
        local tr = self:Trace()
        local target = tr.Entity

        if target:IsPlayer() then
            if target:IsAdmjob() then
                return rp.Notify(self.Owner, NOTIFY_ERROR, 'На администратора нельзя использовать шокер')
            elseif target:IsCP() then
                return rp.Notify(self.Owner, NOTIFY_ERROR, 'Вы не можете использовать шокер на госслужащих')
            elseif target:IsMayor() then
                return rp.Notify(self.Owner, NOTIFY_ERROR, 'Вы не можете использовать шокер на Главу города')
            elseif target:InSpawn() then
                return rp.Notify(self.Owner, NOTIFY_ERROR, 'На спавне запрещено использовать шокер')
            elseif target:IsRoot() then
                return rp.Notify(self.Owner, NOTIFY_ERROR, 'Nope')
            end
        end  

        if self.Owner:GetPos():Distance(self.Owner:GetEyeTraceNoCursor().HitPos) < 100 then
            tr.HitPos = self.Owner:GetEyeTraceNoCursor().HitPos
        end

        local tsr = ents.Create('ent_taser_hook')
        tsr:SetPos(tr.HitPos)
        tsr:SetOwner(self.Owner)
        local ang = tr.HitNormal:Angle()
        ang:RotateAroundAxis(ang:Up(), -90)
        tsr:SetAngles(ang)
        tsr:Spawn()
        self:SetBolt(tsr)

        timer.Create('Remove', 1, 0, function()
            if IsValid(tsr) then
                tsr:Remove()
            end
        end)

        if target and target:IsPlayer() then
            local check = self:CheckWep(target)
            if not check then return end
            if not target:IsOnGround() then self:PullToGround(target) end
            timer.Remove('Remove')
            target:SetMoveType(MOVETYPE_NONE)
            target:ConCommand('pp_motionblur 1')
            target:ConCommand('pp_motionblur_addalpha 0.05')
            target:ConCommand('pp_motionblur_delay 0.035')
            target:ConCommand('pp_motionblur_drawalpha 1.00')
            target:ConCommand('pp_dof 1')
            target:ConCommand('pp_dof_initlength 9')
            target:ConCommand('pp_dof_spacing 8')
            target:SelectWeapon('keys')
            target:Freeze(true)
            target.IsTased = true
            hook.Call('taseruser', nil, self.Owner, target)
            sound.Play(self.SecondarySound, tr.HitPos, 100, 100)
            tsr:SetMoveType(MOVETYPE_NONE)
            tsr:SetParent(target)
            timer.Simple(self.EffectActive, function()
                if not IsValid(target) then return end
                target:ConCommand('pp_motionblur 0')
                target:ConCommand('pp_dof 0')
                target:Freeze(false)
                target:SetMoveType(MOVETYPE_WALK)
                target.IsTased = false
                if IsValid(tsr) then
                    tsr:Remove()
                end
            end)
        elseif target and target:IsValid() then
            tsr:SetMoveType(MOVETYPE_NONE)
        end

        if timer.TimeLeft('Remove') then
            timer.Simple(1, function()
                if IsValid(tsr) then
                    tsr:Remove()
                end
            end)
        end
    end
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

-- Перезарядки у тазера нет. Reload базы weapon_rp_base пишет NetworkVar
-- NextReload, а тазер переопределяет SetupDataTables (только Bolt) — без
-- этой заглушки каждое нажатие R сыпало ошибку SetNextReload (a nil value).
function SWEP:Reload()
end

function SWEP:Holster()
	local bolt = self:GetBolt()
	if SERVER and IsValid(bolt) and IsValid(self.Owner) then
		bolt:Remove()
	end
	return true
end

hook.Add('PlayerSwitchWeapon', 'IsTaseredBlockSwitch', function(pl)
	if pl.IsTased then return true end
end)
