-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/autorun/ps_funpack_core.lua

-- PS FUNPACK FINAL CORE
-- Stable version: effects + gravity + points x2/x3

----------------------------------------------------------------
-- 💰 выдача поинтов за убийство с множителем
----------------------------------------------------------------
hook.Add("PlayerDeath", "PS_GivePoints_OnKill", function(victim, inflictor, attacker)
    if not IsValid(attacker) or not attacker:IsPlayer() then return end
    if attacker == victim then return end

    local basePoints = 25
    local multiplier = attacker.PS_PointMultiplier or 1
    local total = basePoints * multiplier

    attacker:PS_GivePoints(total)

    local victimName = IsValid(victim) and victim:Nick() or "игрока"
    attacker:ChatPrint(
        "Ты получил " .. total .. " поинтов за убийство " ..
        victimName .. " (x" .. multiplier .. ")"
    )
end)

----------------------------------------------------------------
-- 💨 Пердящие шаги
----------------------------------------------------------------
hook.Add("PlayerFootstep", "PS_FartSteps", function(ply)
    if ply.PointShop_FartSteps then
        ply:EmitSound("ambient/levels/canals/toxic_slime_gurgle2.wav", 60)
        return true
    end
end)

----------------------------------------------------------------
-- 🌙 Лунная гравитация
----------------------------------------------------------------
hook.Add("PlayerSpawn", "PS_LowGravity", function(ply)
    if ply.PointShop_LowGravity then
        ply:SetGravity(0.4)
    else
        ply:SetGravity(1)
    end
end)

----------------------------------------------------------------
-- 🔥 Огненные шаги (постоянно при движении)
----------------------------------------------------------------
timer.Create("PS_FireFeet_Timer", 0.15, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if not IsValid(ply) then continue end
        if not ply.PointShop_FireFeet then continue end
        if not ply:OnGround() then continue end

        -- игрок реально движется
        if ply:GetVelocity():Length2D() < 20 then continue end

        local ed = EffectData()
        ed:SetOrigin(ply:GetPos() + Vector(0, 0, 4))
        ed:SetScale(0.4)     -- меньше размер
        ed:SetMagnitude(2)   -- насыщеннее
        util.Effect("StunstickImpact", ed)
    end
end)


----------------------------------------------------------------
-- 🌈 Радужный игрок
----------------------------------------------------------------
hook.Add("Think", "PS_RainbowPlayer", function()
    for _, ply in ipairs(player.GetAll()) do
        if ply.PointShop_Rainbow then
            local c = HSVToColor((CurTime()*80)%360,1,1)
            ply:SetColor(Color(c.r, c.g, c.b, 255))
        end
    end
end)

----------------------------------------------------------------
-- 🩸 Эффекты попаданий по игроку (покупаемые)
----------------------------------------------------------------
hook.Add("EntityTakeDamage", "PS_PlayerHitEffects", function(ent, dmg)
    if not ent:IsPlayer() then return end

    local ed = EffectData()
    ed:SetOrigin(dmg:GetDamagePosition())

    -- 😄 Смайл-кровь (приоритет)
    if ent.PointShop_EmojiBlood then
        util.Effect("balloon_pop", ed)
        return
    end

    -- 🩸 Покупаемый эффект попадания
    if ent.PointShop_HitEffect then
        util.Effect(ent.PointShop_HitEffect, ed)
    end
end)

