-- oink.industries
-- lua source: addons/gmodrp_guard/lua/entities/npc_guard_defensive.lua
AddCSLuaFile()
ENT.Base = "base_nextbot"
ENT.PrintName = "Defensive Guard"
ENT.Spawnable = false

if SERVER then
    local function FindSafeTeleportPos(pos)
        return GuardSystem.FindSafeTeleportPos(pos)
    end

    function ENT:SetWweaponModel(weaponMdl)
        if IsValid(self.WeaponModel) then
            self.WeaponModel:Remove()
        end
        local wm = ents.Create("prop_dynamic")

        wm:SetModel(weaponMdl or "models/weapons/w_irifle.mdl")
        wm:SetMoveType(MOVETYPE_NONE)
        wm:SetSolid(SOLID_NONE)
        wm:Spawn()
        wm:SetParent(self)
        local bone = self:LookupBone("ValveBiped.Bip01_R_Hand") or 0
        if bone > 0 then
            wm:FollowBone(self, bone)
            wm:SetLocalPos(Vector(17.5, -1, -1))
            wm:SetLocalAngles(Angle(180, 0, 0))
        else
            wm:AddEffects(EF_BONEMERGE)
        end
        self.WeaponModel = wm
    end

    function ENT:GetDamageAndDelay()
        local owner = self:GetOwner()
        if not IsValid(owner) or not owner.guardData then return 5, 0.6 end
        local lvl = math.max(0, math.min(tonumber(owner.guardData["dmg_level_defensive"]) or 0, 3))
        local fl = math.max(0, math.min(tonumber(owner.guardData["firerate_level_defensive"]) or 0, 3))
        local dmg_min, dmg_max = 5, 40
        local delay_max, delay_min = 0.6, 0.1
        local dmg = dmg_min + (dmg_max - dmg_min) * (lvl / 3)
        local delay = delay_max + (delay_min - delay_max) * (fl / 3)
        return dmg, delay
    end

    function ENT:Initialize()
        local owner = self:GetOwner()
        ---@type GuardData
        local guardData = owner.guardData
        if IsValid(owner) and guardData then
            self:SetModel(guardData.model_defensive)
        else
            self:SetModel("models/combine_soldier.mdl")
        end
        self:SetHealth(999999)
        self:SetCollisionBounds(Vector(-10, -10, 0), Vector(10, 10, 65))
        self:SetCollisionGroup(COLLISION_GROUP_PASSABLE_DOOR)
        self.loco:SetDeathDropHeight(500)
        self.loco:SetDesiredSpeed(300)
        self.loco:SetAcceleration(500)
        self.loco:SetDeceleration(500)
        self.loco:SetStepHeight(35)
        self.loco:SetJumpHeight(100)
        self.Enemy = nil
        self.MovePath = Path("Follow")
        self.MovePath:SetMinLookAheadDistance(300)
        self.MovePath:SetGoalTolerance(20)
        self.afrodetka = false
        self.bombastik = 0
        self.NextShoot = 0
        self.MaxEnemyDistance = 450
        self.lastTargetPos = nil
        self.lastRepath = 0
        timer.Simple(0.2, function()
            if IsValid(self) then
                self:SetWweaponModel(guardData.weapon_defensive)
            end
        end)
    end

    function ENT:RunBehaviour()
        while true do
            self:BehaveUpdate()
            coroutine.wait(0.2)
        end
    end

    function ENT:BehaveUpdate()
        local owner = self:GetOwner()
        if not IsValid(owner) or not owner:Alive() then
            self:Remove()
            return
        end

        if self.afrodetka then return end

        if IsValid(self.Enemy) and (not self.Enemy:Alive() or not owner:Alive()) then
            self.Enemy = nil
        end

        local targetPos, activity
        if IsValid(self.Enemy) and self.Enemy:Alive() and self.Enemy:GetPos():Distance(owner:GetPos()) <= self.MaxEnemyDistance then
            targetPos = self.Enemy:GetPos()
            self.loco:SetDesiredSpeed(350)
            activity = ACT_RUN_AIM_RIFLE
        else
            self.Enemy = nil
            targetPos = owner:GetPos()
            self.loco:SetDesiredSpeed(owner:GetVelocity():Length() + 150)
            activity = ACT_RUN_RIFLE
        end

        if self:GetPos():Distance(owner:GetPos()) > 500 then
            if not self.lastTeleport or CurTime() > self.lastTeleport then
                local tpPos = FindSafeTeleportPos(owner:GetPos() - owner:GetForward() * 50 - owner:GetRight() * 40)
                if tpPos then
                    self:SetPos(tpPos)
                    self.MovePath:Invalidate()
                    self.lastTeleport = CurTime() + 3
                    return
                end
            end
        end

        local dist = self:GetPos():Distance(targetPos)
        if dist > 100 then
            if self:GetActivity() ~= activity then
                self:StartActivity(activity)
            end
            if not self.MovePath:IsValid() or not self.lastTargetPos or self.lastTargetPos:DistToSqr(targetPos) > 40000 or CurTime() > self.lastRepath then
                self.MovePath:Compute(self, targetPos)
                self.lastRepath = CurTime() + 1.5
                self.lastTargetPos = targetPos
            end
            if self.MovePath:IsValid() then
                self.MovePath:Update(self)
            end
        else
            if IsValid(self.Enemy) and self.Enemy:Alive() then
                if self:GetActivity() ~= ACT_RANGE_ATTACK_AR2 then
                    self:StartActivity(ACT_RANGE_ATTACK_AR2)
                end
            else
                if self:GetActivity() ~= ACT_IDLE then
                    self:StartActivity(ACT_IDLE)
                end
            end
            self.MovePath:Invalidate()
        end
    end

    function ENT:SetTargetEnemy(enemy)
        if IsValid(enemy) and enemy:IsPlayer() and enemy:Alive() then
            self.Enemy = enemy
        end
    end

    function ENT:Think()
        if self.afrodetka then
            self:CheckArea()
            self:NextThink(CurTime() + 1)
            return true
        end

        if not self.nextAreaCheck or CurTime() > self.nextAreaCheck then
            self:CheckArea()
            self.nextAreaCheck = CurTime() + 1
        end

        if IsValid(self.Enemy) and self:Visible(self.Enemy) then
            if self.Enemy:Alive() and IsValid(self:GetOwner()) and self:GetOwner():Alive() and not self.Enemy:GetSitting() then
                local dmg, delay = self:GetDamageAndDelay()
                if CurTime() >= (self.NextShoot or 0) then
                    self:FireWeapon(dmg)
                    self.NextShoot = CurTime() + delay
                end
            else
                self.Enemy = nil
            end
        end
        self:NextThink(CurTime() + 0.2)
        return true
    end

    function ENT:CheckArea()
        if !IsValid(self) or !IsValid(self:GetOwner()) then return false end
        local pos = self:GetOwner():GetPos()
        local in_main_box = pos:WithinAABox(Vector(-1743.97, 2687.05, -3000), Vector(10751.97, -4527.30, 2000))
        local boxes = {
            { Vector(-1742.83, 448.26, 0.03),                 Vector(-1104.03, 1582.01, 1000.60) },
            { Vector(-450.46, 1584.03, 0.46),                 Vector(-1743.97, 2671.24, 1000.11) },
            { Vector(2776.63, 1584.03, 0.15),                 Vector(1904.03, 2672.30, 1000.25) },
            { Vector(-1282.816040, -1010.579102, 44.342121),  Vector(-1708.003540, -1366.125000, 334.83181) },
            { Vector(-150.971298, -3117.681641, 42.843323),   Vector(376.929901, -2389.898926, 186.804474) },
            { Vector(2277.639160, -847.283264, 43.054314),    Vector(2881.346191, -284.731659, 211.788818) },
            { Vector(3193.37, -1083.26, 72.03),               Vector(1916.15, -64.44, 543.96) },
            { Vector(-10266.194336, 7784.139160, -25.527306), Vector(-9534.830078, 8233.883789, 221.064407) },
            { Vector(13634.755859, 9805.313477, -9.771675),   Vector(14398.163086, 10274.219727, 221.924515) }
        }
        local in_extra_box = false
        for _, box in ipairs(boxes) do
            if pos:WithinAABox(box[1], box[2]) then
                in_extra_box = true
                break
            end
        end
        if (not in_main_box) or in_extra_box then
            self.afrodetka = true
            self:SetNoDraw(true)
            if IsValid(self.WeaponModel) then self.WeaponModel:SetNoDraw(true) end
        else
            self.afrodetka = false
            self:SetNoDraw(false)
            if IsValid(self.WeaponModel) then self.WeaponModel:SetNoDraw(false) end
        end
    end

    function ENT:FireWeapon(dmg)
        if not IsValid(self.Enemy) then return end

        local shootPos = self:GetPos() + Vector(0, 0, 50)
        local enemy = self.Enemy
        local targetCenter = enemy:LocalToWorld((enemy:OBBMins() + enemy:OBBMaxs()) * 0.5)
        local dir = (targetCenter - shootPos):GetNormalized()

        local owner = self:GetOwner()
        if IsValid(owner) then
            local tr = util.TraceLine({
                start = shootPos,
                endpos = targetCenter,
                filter = { self, self.WeaponModel },
                mask = MASK_SHOT
            })
            if tr.Entity == owner then return end
        end

        self:FireBullets({
            Attacker = self,
            Damage = dmg,
            Force = 5,
            Num = 1,
            Tracer = 1,
            Src = shootPos,
            Dir = dir
        })

        self:EmitSound("Weapon_AR2.Single")
        self:RestartGesture(ACT_GESTURE_RANGE_ATTACK_SMG1)
    end

    function ENT:HandleStuck()
        self.loco:ClearStuck()
    end

    hook.Add("EntityTakeDamage", "DefensiveGuardProtectOwner", function(target, dmg)
        if target:IsPlayer() and target:Alive() then
            local attacker = dmg:GetAttacker()
            if not attacker:IsPlayer() then return end
            local guard = target.Guards and target.Guards["npc_guard_defensive"]
            if IsValid(guard) and guard:GetClass() == "npc_guard_defensive" and attacker ~= guard:GetOwner() then
                guard:SetTargetEnemy(attacker)
            end
        end
    end)
end

