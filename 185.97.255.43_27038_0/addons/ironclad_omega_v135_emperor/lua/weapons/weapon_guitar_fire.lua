-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/weapons/weapon_guitar_fire.lua
-- ============================================================================
-- IRONCLAD WINTER EDITION: ГИТАРА ВОЗМЕЗДИЯ (NEW YEAR ULTIMATE V2.0)
--   - Держание от 1-го и 3-го лица сохранено 1-в-1
--   - Правдоподобный замах + хлесткий бросок с вращением (ПКМ)
--   - 4 разных новогодних/зимних стиля эффектов (меняются каждый бросок!)
--   - Оптимизированный салют-взрыв с разноцветными блёстками (0 лагов, 0 утечек!)
--   - Поджог + плавное горение по краям экрана у подожжённого игрока (HUD)
--   - Полная интеграция с PointShop V7.0 (аксессуар на спине + оружие в слоте)
-- ============================================================================

AddCSLuaFile()

SWEP.PrintName              = "Гитара Возмездия [Зима]"
SWEP.Category               = "Top weapon"
SWEP.Spawnable              = true
SWEP.AdminSpawnable         = true

SWEP.ViewModel              = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel             = "models/props_phx/misc/fender.mdl"
SWEP.UseHands               = true

SWEP.Slot                   = 5
SWEP.SlotPos                = 1

SWEP.Primary.ClipSize       = -1
SWEP.Primary.DefaultClip    = -1
SWEP.Primary.Automatic      = true
SWEP.Primary.Ammo           = "none"

SWEP.Secondary.ClipSize     = -1
SWEP.Secondary.DefaultClip  = -1
SWEP.Secondary.Automatic    = false
SWEP.Secondary.Ammo         = "none"

-- 4 зимних / новогодних цветовых стиля (меняются на КАЖДЫЙ бросок!)
local WINTER_STYLES = {
    [1] = { -- Ледяной Неон
        name   = "Ледяной Неон",
        trail1 = Color(0, 225, 255),
        trail2 = Color(220, 245, 255),
        sparks = { Color(0, 225, 255), Color(120, 240, 255), Color(255, 255, 255), Color(60, 140, 255) },
        light  = Color(0, 210, 255),
    },
    [2] = { -- Новогодний Салют
        name   = "Новогодний Салют",
        trail1 = Color(255, 198, 40),
        trail2 = Color(255, 55, 75),
        sparks = { Color(255, 210, 50), Color(255, 50, 70), Color(45, 235, 130), Color(255, 255, 255) },
        light  = Color(255, 180, 40),
    },
    [3] = { -- Северное Сияние
        name   = "Северное Сияние",
        trail1 = Color(195, 85, 255),
        trail2 = Color(0, 255, 200),
        sparks = { Color(195, 85, 255), Color(0, 255, 200), Color(255, 90, 210), Color(140, 220, 255) },
        light  = Color(180, 90, 255),
    },
    [4] = { -- Бенгальское Пламя
        name   = "Бенгальское Пламя",
        trail1 = Color(255, 120, 25),
        trail2 = Color(255, 235, 120),
        sparks = { Color(255, 130, 30), Color(255, 225, 90), Color(90, 220, 255), Color(255, 70, 50) },
        light  = Color(255, 130, 35),
    },
}

if SERVER then
    util.AddNetworkString("GuitarFire_WinterFX")
    util.AddNetworkString("GuitarFire_BurnHUD")

    local function SendBurnHUD(victim, duration)
        if not IsValid(victim) or not victim:IsPlayer() then return end
        net.Start("GuitarFire_BurnHUD")
            net.WriteFloat(duration or 5)
        net.Send(victim)
    end

    local function BroadcastWinterFX(pos, styleIdx, isExplosion)
        net.Start("GuitarFire_WinterFX")
            net.WriteVector(pos)
            net.WriteUInt(math.Clamp(styleIdx or 1, 1, #WINTER_STYLES), 4)
            net.WriteBool(isExplosion == true)
        net.Broadcast()
    end

    function SWEP:Initialize()
        self:SetHoldType("melee2")
        self._StyleCounter = math.random(1, #WINTER_STYLES)
    end

    function SWEP:NextStyle()
        self._StyleCounter = ((self._StyleCounter or 0) % #WINTER_STYLES) + 1
        return self._StyleCounter
    end

    -- ==========================================
    -- ЛКМ: Удар вблизи с новогодними искрами и поджогом
    -- ==========================================
    function SWEP:PrimaryAttack()
        local _op = self:GetOwner(); if IsValid(_op) then _op:SetAnimation(PLAYER_ATTACK1); _op:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true) end
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        self:SetNextPrimaryFire(CurTime() + 0.48)
        ply:SetAnimation(PLAYER_ATTACK1)
        self:SendWeaponAnim(ACT_VM_HITCENTER)
        self:EmitSound("Weapon_Crowbar.Single")

        ply:LagCompensation(true)
        local tr = util.TraceLine({
            start  = ply:GetShootPos(),
            endpos = ply:GetShootPos() + ply:GetAimVector() * 82,
            filter = ply
        })
        ply:LagCompensation(false)

        if tr.Hit then
            self:EmitSound("physics/metal/metal_sheet_impact_hard2.wav")
            local stIdx = self:NextStyle()
            BroadcastWinterFX(tr.HitPos, stIdx, false)

            local ent = tr.Entity
            if IsValid(ent) then
                local dmg = DamageInfo()
                dmg:SetDamage(45)
                dmg:SetAttacker(ply)
                dmg:SetInflictor(self)
                dmg:SetDamageType(bit.bor(DMG_CLUB, DMG_BURN))
                ent:TakeDamageInfo(dmg)
                if ent:IsPlayer() or ent:IsNPC() then
                    ent:Ignite(5)
                    SendBurnHUD(ent, 5)
                end
            end
        end
    end

    -- ==========================================
    -- ПКМ: Правдоподобный замах + хлесткий бросок с вращением и разными эффектами!
    -- ==========================================
    function SWEP:SecondaryAttack()
        local _op = self:GetOwner(); if IsValid(_op) then _op:SetAnimation(PLAYER_ATTACK1); _op:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true) end
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        self:SetNextSecondaryFire(CurTime() + 2.8)
        self:SetNextPrimaryFire(CurTime() + 0.45)

        -- Фаза 1: Замах (анимация + плавный клиентский взмах от 1-го лица)
        ply:SetAnimation(PLAYER_ATTACK1)
        self:SendWeaponAnim(ACT_VM_MISSCENTER)
        self:SetNWFloat("GuitarThrowStart", CurTime())
        self:EmitSound("Weapon_Crowbar.Single", 75, 115)

        local stIdx = self:NextStyle()
        local st = WINTER_STYLES[stIdx] or WINTER_STYLES[1]

        -- Фаза 2: Вылет гитары ровно в пик взмаха (0.14 сек)
        timer.Simple(0.14, function()
            if not IsValid(self) or not IsValid(ply) or not ply:Alive() then return end

            local ent = ents.Create("prop_physics")
            if not IsValid(ent) then return end

            ent:SetModel(self.WorldModel)
            local aim = ply:GetAimVector()
            local right = ply:GetRight()
            local pos = ply:GetShootPos() + aim * 34 + right * 8
            local startAng = ply:EyeAngles()
            startAng:RotateAroundAxis(startAng:Forward(), 75)

            ent:SetPos(pos)
            ent:SetAngles(startAng)
            ent:Spawn()
            ent:SetOwner(ply)
            ent:SetNWInt("GuitarWinterStyle", stIdx)

            -- Поджигаем и вешаем двойной яркий новогодний шлейф в цветах текущего стиля!
            ent:Ignite(5)
            util.SpriteTrail(ent, 0, st.trail1, true, 20, 2, 0.75, 0.04, "trails/laser")
            util.SpriteTrail(ent, 0, st.trail2, true, 10, 0, 0.55, 0.06, "trails/physbeam")

            -- Защита от двойного срабатывания столкновения
            ent._GuitarDetonated = false
            local weaponRef = self

            local function DetonateGuitar(entity, hitPos, directTarget)
                if not IsValid(entity) or entity._GuitarDetonated then return end
                entity._GuitarDetonated = true

                local inflictor = IsValid(weaponRef) and weaponRef or entity
                local attacker  = IsValid(ply) and ply or entity

                -- Прямое попадание: 500 урона + гарантированный поджог и горение экрана
                if IsValid(directTarget) and directTarget ~= ply and (directTarget:IsPlayer() or directTarget:IsNPC()) then
                    local dmg = DamageInfo()
                    dmg:SetDamage(500)
                    dmg:SetAttacker(attacker)
                    dmg:SetInflictor(inflictor)
                    dmg:SetDamageType(bit.bor(DMG_CRUSH, DMG_BURN))
                    directTarget:TakeDamageInfo(dmg)
                    directTarget:Ignite(5)
                    SendBurnHUD(directTarget, 5)
                end

                -- Небольшой праздничный сплеш-поджог рядом (радиус 140)
                for _, v in ipairs(ents.FindInSphere(hitPos, 140)) do
                    if IsValid(v) and v ~= ply and v ~= directTarget and (v:IsPlayer() or v:IsNPC()) then
                        local sdmg = DamageInfo()
                        sdmg:SetDamage(45)
                        sdmg:SetAttacker(attacker)
                        sdmg:SetInflictor(inflictor)
                        sdmg:SetDamageType(DMG_BURN)
                        v:TakeDamageInfo(sdmg)
                        v:Ignite(4)
                        SendBurnHUD(v, 4)
                    end
                end

                entity:EmitSound("ambient/explosions/explode_9.wav", 85, math.random(95, 115))
                BroadcastWinterFX(hitPos, stIdx, true)
                SafeRemoveEntityDelayed(entity, 0)
            end

            ent:AddCallback("PhysicsCollide", function(entity, data)
                if not IsValid(entity) or entity._GuitarDetonated then return end
                local target = data.HitEntity
                if target == ply then return end

                if IsValid(target) and (target:IsPlayer() or target:IsNPC()) then
                    DetonateGuitar(entity, data.HitPos, target)
                elseif data.Speed > 450 then
                    -- При сильном ударе о стену/пол тоже даём праздничный новогодний взрыв!
                    DetonateGuitar(entity, data.HitPos, nil)
                else
                    entity:EmitSound("physics/metal/metal_sheet_impact_hard2.wav", 70, 110)
                end
            end)

            local phys = ent:GetPhysicsObject()
            if IsValid(phys) then
                phys:EnableGravity(true)
                phys:SetVelocity(aim * 2900 + Vector(0, 0, 85))
                phys:AddAngleVelocity(Vector(120, 1400, 260))
            end

            SafeRemoveEntityDelayed(ent, 4.5)
        end)
    end
end

if CLIENT then
    function SWEP:Initialize()
        self:SetHoldType("melee2")
    end

    function SWEP:PrimaryAttack()
        local _op = self:GetOwner(); if IsValid(_op) then _op:SetAnimation(PLAYER_ATTACK1); _op:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true) end
        self:SetNextPrimaryFire(CurTime() + 0.48)
    end

    function SWEP:SecondaryAttack()
        local _op = self:GetOwner(); if IsValid(_op) then _op:SetAnimation(PLAYER_ATTACK1); _op:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true) end
        self:SetNextSecondaryFire(CurTime() + 2.8)
    end

    -- Кэшированный спавнер оптимизированных новогодних блёсток (0 утечек ParticleEmitter!)
    local SPARK_MAT = "effects/spark"
    local GLOW_MAT  = "sprites/light_glow02_add"

    local function SpawnWinterBurst(pos, styleIdx, isExplosion)
        local st = WINTER_STYLES[styleIdx] or WINTER_STYLES[1]
        local emitter = ParticleEmitter(pos, false)
        if not emitter then return end

        local count = isExplosion and 26 or 10
        for i = 1, count do
            local col = st.sparks[math.random(1, #st.sparks)]
            local p = emitter:Add(i % 3 == 0 and GLOW_MAT or SPARK_MAT, pos)
            if p then
                local dir = VectorRand()
                local spd = isExplosion and math.Rand(140, 420) or math.Rand(50, 160)
                p:SetVelocity(dir * spd + Vector(0, 0, isExplosion and 90 or 30))
                p:SetDieTime(isExplosion and math.Rand(0.45, 0.95) or math.Rand(0.25, 0.45))
                p:SetStartAlpha(255)
                p:SetEndAlpha(0)
                p:SetStartSize(isExplosion and math.Rand(6, 13) or math.Rand(3, 6))
                p:SetEndSize(0)
                p:SetRoll(math.Rand(0, 360))
                p:SetRollDelta(math.Rand(-6, 6))
                p:SetGravity(Vector(0, 0, isExplosion and -240 or -120))
                p:SetAirResistance(isExplosion and 75 or 50)
                p:SetColor(col.r, col.g, col.b)
            end
        end
        emitter:Finish()

        -- Лёгкая вспышка неонового света при взрыве (0.25 сек, не лагает!)
        if isExplosion then
            local dl = DynamicLight(math.random(40000, 59999))
            if dl then
                dl.pos        = pos
                dl.r          = st.light.r
                dl.g          = st.light.g
                dl.b          = st.light.b
                dl.brightness = 4
                dl.Decay      = 1400
                dl.Size       = 260
                dl.DieTime    = CurTime() + 0.25
            end
        end
    end

    net.Receive("GuitarFire_WinterFX", function()
        local pos = net.ReadVector()
        local stIdx = net.ReadUInt(4)
        local isExp = net.ReadBool()
        SpawnWinterBurst(pos, stIdx, isExp)
    end)

    -- ==========================================
    -- ЭФФЕКТ ГОРЕНИЯ ПО КРАЯМ ЭКРАНА У ПОДОЖЖЁННОГО ИГРОКА (0 GC в HUDPaint!)
    -- ==========================================
    local burnEndTime = 0
    local MAT_GRAD_L = Material("vgui/gradient-l")
    local MAT_GRAD_R = Material("vgui/gradient-r")
    local MAT_GRAD_U = Material("vgui/gradient-u")
    local MAT_GRAD_D = Material("vgui/gradient-d")

    net.Receive("GuitarFire_BurnHUD", function()
        local dur = math.Clamp(net.ReadFloat() or 5, 1, 10)
        burnEndTime = math.max(burnEndTime, CurTime() + dur)
    end)

    hook.Add("HUDPaint", "GuitarFire_BurnEdgeHUD", function()
        local ct = CurTime()
        if ct >= burnEndTime then return end
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() or lp:WaterLevel() >= 2 then
            burnEndTime = 0
            return
        end

        local rem = burnEndTime - ct
        local fade = math.Clamp(rem / 1.0, 0, 1)
        local pulse = 0.72 + 0.28 * math.sin(ct * 11)
        local alpha = math.floor(135 * fade * pulse)
        if alpha <= 2 then return end

        local w, h = ScrW(), ScrH()
        local edgeX = math.floor(w * 0.11)
        local edgeY = math.floor(h * 0.12)

        surface.SetDrawColor(255, 85, 18, alpha)
        surface.SetMaterial(MAT_GRAD_L)
        surface.DrawTexturedRect(0, 0, edgeX, h)

        surface.SetMaterial(MAT_GRAD_R)
        surface.DrawTexturedRect(w - edgeX, 0, edgeX, h)

        surface.SetMaterial(MAT_GRAD_U)
        surface.DrawTexturedRect(0, 0, w, edgeY)

        surface.SetMaterial(MAT_GRAD_D)
        surface.DrawTexturedRect(0, h - edgeY, w, edgeY)

        -- Тонкая золотисто-огненная кромка у самых краёв
        local innerA = math.floor(alpha * 0.65)
        surface.SetDrawColor(255, 200, 50, innerA)
        surface.DrawOutlinedRect(0, 0, w, h, 3)
    end)

    -- ==========================================
    -- ВИД ОТ 1-ГО ЛИЦА (сохранено 1-в-1 + плавный замах при ПКМ + зимние блёстки!)
    -- ==========================================
    function SWEP:ViewModelDrawn()
        local owner = self:GetOwner()
        if not IsValid(owner) then return end
        local vm = owner:GetViewModel()
        if not IsValid(vm) then return end

        if not IsValid(self.VMModel) then
            self.VMModel = ClientsideModel(self.WorldModel)
            if IsValid(self.VMModel) then
                self.VMModel:SetNoDraw(true)
            end
        end
        if not IsValid(self.VMModel) then return end

        local bone = vm:LookupBone("ValveBiped.Bip01_R_Hand")
        if bone then
            local matrix = vm:GetBoneMatrix(bone)
            if matrix then
                local pos = matrix:GetTranslation()
                local ang = matrix:GetAngles()
                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Right(), 10)
                ang:RotateAroundAxis(ang:Up(), -90)

                -- Правдоподобный визуальный замах и выброс при броске (ПКМ)
                local tSince = CurTime() - (self:GetNWFloat("GuitarThrowStart", 0))
                if tSince >= 0 and tSince < 0.45 then
                    local swing = math.sin((tSince / 0.45) * math.pi)
                    ang:RotateAroundAxis(ang:Right(), -55 * swing)
                    ang:RotateAroundAxis(ang:Up(), 25 * swing)
                    pos = pos + ang:Forward() * (16 + 10 * swing) + ang:Right() * -2 + ang:Up() * (-3 + 4 * swing)
                else
                    pos = pos + ang:Forward() * 16 + ang:Right() * -2 + ang:Up() * -3
                end

                self.VMModel:SetPos(pos)
                self.VMModel:SetAngles(ang)
                self.VMModel:DrawModel()
            end
        end
    end

    function SWEP:PreDrawViewModel(vm) vm:SetMaterial("engine/occlusionproxy") end
    function SWEP:PostDrawViewModel(vm) vm:SetMaterial("") end

    -- Отображение на спине (ТОЛЬКО если НЕ надета через PointShop, чтобы не было двойной гитары!)
    hook.Add("PostPlayerDraw", "GuitarBackDraw_Fixed", function(ply)
        if not IsValid(ply) or not ply:Alive() then return end

        -- Если у игрока гитара надета как аксессуар PointShop -> её рисует PointShop с его личной посадкой/цветом!
        if istable(ply.PS_Items) and istable(ply.PS_Items["guitar_fire"]) and ply.PS_Items["guitar_fire"].Equipped then
            return
        end

        local swep = nil
        for _, wep in ipairs(ply:GetWeapons()) do
            if IsValid(wep) and wep:GetClass() == "weapon_guitar_fire" then
                swep = wep
                break
            end
        end

        if not IsValid(swep) or ply:GetActiveWeapon() == swep then return end

        if not IsValid(swep.BackModel) then
            swep.BackModel = ClientsideModel("models/props_phx/misc/fender.mdl")
            if IsValid(swep.BackModel) then
                swep.BackModel:SetNoDraw(true)
            end
        end
        if not IsValid(swep.BackModel) then return end

        local bone = ply:LookupBone("ValveBiped.Bip01_Spine2")
        if bone then
            ply:SetupBones()
            local matrix = ply:GetBoneMatrix(bone)
            if matrix then
                local pos = matrix:GetTranslation()
                local ang = matrix:GetAngles()
                ang:RotateAroundAxis(ang:Forward(), -90)
                ang:RotateAroundAxis(ang:Right(), 180)
                pos = pos + ang:Up() * 2 + ang:Forward() * -10

                swep.BackModel:SetPos(pos)
                swep.BackModel:SetAngles(ang)
                swep.BackModel:DrawModel()
            end
        end
    end)

    -- В руках 3-е лицо (сохранено 1-в-1!)
    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()
        if not IsValid(owner) then self:DrawModel() return end

        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if bone then
            owner:SetupBones()
            local matrix = owner:GetBoneMatrix(bone)
            if matrix then
                local pos = matrix:GetTranslation()
                local ang = matrix:GetAngles()

                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Up(), 90)
                ang:RotateAroundAxis(ang:Right(), 180)

                pos = pos + ang:Forward() * 10 + ang:Right() * 4 + ang:Up() * -4

                self:SetRenderOrigin(pos)
                self:SetRenderAngles(ang)
                self:DrawModel()
                return
            end
        end
        self:DrawModel()
    end

    function SWEP:OnRemove()
        if IsValid(self.VMModel) then self.VMModel:Remove() end
        if IsValid(self.BackModel) then self.BackModel:Remove() end
    end
end

