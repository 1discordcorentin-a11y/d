-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/entities/npc_ironclad_mika.lua
AddCSLuaFile()

ENT.Base       = "base_nextbot"
ENT.PrintName  = "Мика - Администратор Сервера (V4.0)"
ENT.Author     = "Дедушка | Ironclad Omega"
ENT.Spawnable  = true
ENT.AdminOnly  = true
ENT.Category   = "Умные NPC"

list.Set("NPC", "npc_ironclad_mika", {
    Name = "Мика - Администратор Сервера",
    Class = "npc_ironclad_mika",
    Category = "Умные NPC",
    AdminOnly = true
})

if SERVER then
    local VEC_MIN = Vector(-16, -16, 0)
    local VEC_MAX = Vector(16, 16, 72)
    local VEC_UP32 = Vector(0, 0, 32)
    local VEC_DN48 = Vector(0, 0, 48)

    local WALK_ACTS = {
        ACT_HL2MP_WALK,
        ACT_WALK,
        ACT_HL2MP_RUN,
        ACT_RUN
    }
    local WALK_SEQS = {
        "walk_all",
        "walk_all_moderate",
        "hl2mp_walk_all",
        "run_all_01",
        "run_all"
    }
    local IDLE_ACTS = {
        ACT_HL2MP_IDLE,
        ACT_IDLE,
        ACT_IDLE_RELAXED
    }
    local IDLE_SEQS = {
        "idle_subtle",
        "idle_all_01",
        "idle_all_02",
        "LineIdle01",
        "LineIdle02",
        "pose_standing_02"
    }

    local ATTACK_REPLIES = {
        "Эй! По администратору Мике стрелять бесполезно - броня Ironclad не пробивается!",
        "Ой, щекотно! У меня режим бессмертия от Дедушки, лучше дуэль на F7 сыграй!",
        "Не хулигань, а то отправлю тебя на Народный Суд или в Окаяние!",
        "Пули мимо, энергия на месте! Подойди лучше на E - покажу новости и VIP-Хаб."
    }

    function ENT:ResolveAnimations()
        self.WalkAct = nil
        self.WalkSeq = nil
        for i = 1, #WALK_ACTS do
            local seq = self:SelectWeightedSequence(WALK_ACTS[i])
            if seq and seq > 0 then
                self.WalkAct = WALK_ACTS[i]
                break
            end
        end
        if not self.WalkAct then
            for i = 1, #WALK_SEQS do
                local seq = self:LookupSequence(WALK_SEQS[i])
                if seq and seq > 0 then
                    self.WalkSeq = WALK_SEQS[i]
                    break
                end
            end
        end

        self.IdleAct = nil
        self.IdleSeqList = {}
        for i = 1, #IDLE_SEQS do
            local seq = self:LookupSequence(IDLE_SEQS[i])
            if seq and seq > 0 then
                self.IdleSeqList[#self.IdleSeqList + 1] = IDLE_SEQS[i]
            end
        end
        for i = 1, #IDLE_ACTS do
            local seq = self:SelectWeightedSequence(IDLE_ACTS[i])
            if seq and seq > 0 then
                self.IdleAct = IDLE_ACTS[i]
                break
            end
        end
    end

    function ENT:StartMikaWalkAnim()
        if self.WalkAct then
            self:StartActivity(self.WalkAct)
        elseif self.WalkSeq then
            self:ResetSequence(self.WalkSeq)
        else
            self:StartActivity(ACT_HL2MP_WALK)
        end
    end

    function ENT:StartMikaIdleAnim()
        if self.IdleAct then
            self:StartActivity(self.IdleAct)
        elseif self.IdleSeqList and #self.IdleSeqList > 0 then
            self:ResetSequence(self.IdleSeqList[1])
        else
            self:StartActivity(ACT_IDLE)
        end
    end

    function ENT:ApplyModelAndAnim(mdl)
        local path = string.Trim(tostring(mdl or ""))
        if path == "" or (not util.IsValidModel(path) and not file.Exists(path, "GAME")) then
            path = "models/alyx.mdl"
        end
        util.PrecacheModel(path)
        self:SetModel(path)
        self:SetNWString("MikaServerModel", path)
        self:SetCollisionBounds(VEC_MIN, VEC_MAX)
        self:ResolveAnimations()
        self:StartMikaIdleAnim()
    end

    function ENT:Initialize()
        local cfg = _G.IronMika and _G.IronMika.Config
        local mdl = (cfg and cfg.ModelPath) or "models/alyx.mdl"
        self:ApplyModelAndAnim(mdl)

        self:SetHealth(999999)
        self:SetMaxHealth(999999)
        self:SetSolid(SOLID_BBOX)
        self:SetCollisionBounds(VEC_MIN, VEC_MAX)
        self:SetCollisionGroup(COLLISION_GROUP_NPC)
        self:SetUseType(SIMPLE_USE)

        if self.loco then
            self.loco:SetGravity(800)
            self.loco:SetStepHeight(20)
            self.loco:SetJumpHeight(0)
            self.loco:SetAcceleration(320)
            self.loco:SetDeceleration(420)
            self.loco:SetDesiredSpeed(105)
        end

        self.HomePos = self:GetPos()
        self:SetNWString("MikaName", (cfg and cfg.BotName) or "МИКА")
        self:SetNWString("MikaTag", (cfg and cfg.BotTag) or "АДМИНИСТРАТОР СЕРВЕРА")

        if _G.IronMika then
            _G.IronMika.AvatarEnt = self
        end
    end

    function ENT:OnRemove()
        if _G.IronMika and _G.IronMika.AvatarEnt == self then
            _G.IronMika.AvatarEnt = nil
        end
    end

    function ENT:OnTakeDamage(dmginfo)
        self:SetHealth(999999)
        local attacker = dmginfo and dmginfo:GetAttacker()
        if IsValid(attacker) and attacker:IsPlayer() and attacker:Alive() then
            if (self.NextHurtTalk or 0) < CurTime() then
                self.NextHurtTalk = CurTime() + 5
                local line = ATTACK_REPLIES[math.random(#ATTACK_REPLIES)]
                if _G.IronMika and _G.IronMika.Say then
                    _G.IronMika.Say(attacker, line, false)
                else
                    attacker:ChatPrint("[МИКА] " .. line)
                end
            end
        end
        return 0
    end

    function ENT:OnInjured(dmginfo)
        self:SetHealth(999999)
        if dmginfo then dmginfo:SetDamage(0) end
    end

    function ENT:AcceptInput(name, activator, caller)
        if name == "Use" and IsValid(caller) and caller:IsPlayer() then
            local dir = caller:GetPos() - self:GetPos()
            dir.z = 0
            if dir:LengthSqr() > 4 then
                self:SetAngles(dir:Angle())
            end
            if _G.IronMika and _G.IronMika.OpenMenuForPlayer then
                _G.IronMika.OpenMenuForPlayer(caller, 1)
            end
        end
    end

    function ENT:BodyUpdate()
        if self.loco and self.loco:GetVelocity():Length2DSqr() > 25 then
            self:BodyMoveXY()
        else
            self:FrameAdvance()
        end
    end

    function ENT:PickSafePatrolTarget(rad)
        local home = self.HomePos or self:GetPos()
        local pos = self:GetPos()
        for _ = 1, 5 do
            local ang = math.Rand(0, math.pi * 2)
            local dist = math.Rand(75, math.max(95, rad))
            local cand = home + Vector(math.cos(ang) * dist, math.sin(ang) * dist, 0)
            local trWall = util.TraceLine({
                start = pos + VEC_UP32,
                endpos = cand + VEC_UP32,
                filter = self,
                mask = MASK_SOLID_BRUSHONLY
            })
            if not trWall.Hit then
                local trFloor = util.TraceLine({
                    start = cand + VEC_UP32,
                    endpos = cand - VEC_DN48,
                    filter = self,
                    mask = MASK_SOLID_BRUSHONLY
                })
                if trFloor.Hit then
                    return trFloor.HitPos
                end
            end
        end
        return nil
    end

    function ENT:RunBehaviour()
        self.HomePos = self.HomePos or self:GetPos()

        while true do
            local cfg = _G.IronMika and _G.IronMika.Config
            local roam = cfg and cfg.RoamEnabled

            if roam and self.loco then
                local rad = (cfg and tonumber(cfg.RoamRadius)) or 260
                local target = self:PickSafePatrolTarget(math.Clamp(rad, 80, 800))
                if target then
                    self.loco:SetDesiredSpeed(105)
                    self:StartMikaWalkAnim()
                    local deadline = CurTime() + 6
                    local lastPos = self:GetPos()
                    local stuckCheckAt = CurTime() + 1.2

                    while IsValid(self) and CurTime() < deadline do
                        local curCfg = _G.IronMika and _G.IronMika.Config
                        if not (curCfg and curCfg.RoamEnabled) then break end
                        local curPos = self:GetPos()
                        if curPos:DistToSqr(target) < 900 then break end

                        self.loco:Approach(target, 1)
                        self.loco:FaceTowards(target)

                        if CurTime() >= stuckCheckAt then
                            if curPos:DistToSqr(lastPos) < 100 then
                                break
                            end
                            lastPos = curPos
                            stuckCheckAt = CurTime() + 1.2
                        end
                        coroutine.yield()
                    end
                end
            end

            -- Живые позы ожидания (как у Грэка, без T-позы и 0 нагрузки)
            if self.IdleSeqList and #self.IdleSeqList > 0 then
                local seqName = self.IdleSeqList[math.random(#self.IdleSeqList)]
                local seqId = self:LookupSequence(seqName)
                if seqId and seqId > 0 then
                    self:PlaySequenceAndWait(seqName)
                else
                    self:StartMikaIdleAnim()
                    coroutine.wait(math.random(3, 5))
                end
            else
                self:StartMikaIdleAnim()
                coroutine.wait(math.random(3, 5))
            end

            coroutine.wait(math.random(1, 3))
        end
    end

    hook.Add("PlayerSpawnNPC", "IronMika_SuperAdminSpawnOnly", function(ply, npc_class)
        if npc_class == "npc_ironclad_mika" then
            if _G.IronMika and _G.IronMika.IsDedushka and not _G.IronMika.IsDedushka(ply) then
                ply:ChatPrint("[МИКА] Только Дедушка может спавнить Мику!")
                return false
            end
        end
    end)
end

if CLIENT then
    local VEC_UP = Vector(0, 0, 82)
    local ANG_3D = Angle(0, 0, 90)
    local COL_BG = Color(10, 14, 24, 232)
    local COL_PR = Color(185, 105, 255, 255)
    local COL_CY = Color(0, 215, 255, 255)
    local COL_WH = Color(245, 248, 255, 255)

    function ENT:Draw()
        local now = CurTime()
        if (self._nextWsModelCheck or 0) <= now then
            self._nextWsModelCheck = now + 1.0
            local wsMdl = _G.IronMika and _G.IronMika.ClientWorkshopModel
            if isstring(wsMdl) and wsMdl ~= "" then
                if self:GetModel() ~= wsMdl then
                    util.PrecacheModel(wsMdl)
                    self:SetModel(wsMdl)
                    self:InvalidateBoneCache()
                end
            else
                local srvMdl = self:GetNWString("MikaServerModel", "")
                if srvMdl ~= "" and self:GetModel() ~= srvMdl and (util.IsValidModel(srvMdl) or file.Exists(srvMdl, "GAME")) then
                    self:SetModel(srvMdl)
                    self:InvalidateBoneCache()
                end
            end
        end
        self:DrawModel()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        if lp:GetPos():DistToSqr(self:GetPos()) > 640000 then return end

        ANG_3D.y = lp:EyeAngles().y - 90
        cam.Start3D2D(self:GetPos() + VEC_UP, ANG_3D, 0.12)
            draw.RoundedBox(12, -175, -46, 350, 92, COL_BG)
            surface.SetDrawColor(COL_PR)
            surface.DrawRect(-165, -46, 330, 3)
            draw.SimpleText(self:GetNWString("MikaName", "МИКА"), "IMika_3DTitle", 0, -18, COL_PR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(self:GetNWString("MikaTag", "АДМИНИСТРАТОР СЕРВЕРА"), "IMika_3DSub", 0, 8, COL_CY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("[Нажми E - ИИ-Чат, Новости, Суд]", "IMika_3DHint", 0, 32, COL_WH, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

