-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_penetration.lua
local function IsPenetrating(ptr, ptrent)
    if ptrent:IsWorld() then
        return !ptr.StartSolid or ptr.AllSolid
    elseif IsValid(ptrent) then
        local mins, maxs = ptrent:WorldSpaceAABB()
        local wsc = ptrent:WorldSpaceCenter()
        -- Expand the bounding box by a bit to account for hitboxes outside it
        -- This is more consistent but less accurate
        mins = mins + (mins - wsc) * 0.25
        maxs = maxs + (maxs - wsc) * 0.25
        local withinbounding = ptr.HitPos:WithinAABox(mins, maxs)
        -- if ARC9.Dev(2) then
        --     debugoverlay.Cross(ptr.HitPos, withinbounding and 2 or 6, 5, withinbounding and Color(255, 255, 0) or Color(128, 255, 0), true)
        -- end

        if withinbounding then return true end
    end
    return false
end

SWEP.MaxPenetrationLayers = 3
SWEP.Penned = 0

local arc9_mod_penetration = GetConVar("arc9_mod_penetration")
local ARC9_ricochet = GetConVar("ARC9_ricochet")

function SWEP:Penetrate(tr, range, penleft, alreadypenned)

    if !IsValid(self) then return end
    local owner = self:GetOwner()
    if !IsValid(owner) then return end
    if owner:IsNPC() then return end -- no pen for npcs! they dont deserve wasting performance on that

    if not tr.Hit or tr.HitSky or tr.StartSolid or tr.AllSolid then return end
    if self.Penned >= self.MaxPenetrationLayers then return end
    local allowPenetration = arc9_mod_penetration:GetBool() and penleft > 0
    if not allowPenetration and not self:GetProcessedValue("PPRicochetRound", true) then return end
    self.Penned = self.Penned + 1

    local hitpos = tr.HitPos
    local dir = (hitpos - tr.StartPos):GetNormalized()

    alreadypenned = alreadypenned or {}

    local skip = false

    local trent = tr.Entity

    local penmult     = ARC9.PenTable[tr.MatType] or 1
    local curr_ent    = trent

    if self:GetRicochetChance(tr) > math.Rand(0, 100) then
        local degree = -tr.HitNormal:Dot(dir)
        if degree <= 0 then return end
        local reflection = dir + tr.HitNormal * (2 * degree)
        local angle = reflection:Angle() + AngleRand() * ((1 - degree) * 15 / 360)
        dir = angle:Forward()
        if dir:Dot(tr.HitNormal) <= 0 then dir = reflection end

        if self:GetProcessedValue("RicochetSeeking", true) then
            local tgt = nil
            for _, e in pairs(ents.FindInCone(hitpos, dir, self:GetProcessedValue("RicochetSeekingRange", true), math.cos(math.rad(self:GetProcessedValue("RicochetSeekingAngle", true))))) do
                if PPLimbo and PPLimbo.IsSeparated(self:GetOwner(), e) then continue end
                if (e:IsNPC() or e:IsPlayer() or e:IsNextBot()) and e:Health() > 0 and e ~= owner
                    and (e:WorldSpaceCenter() - hitpos):Dot(tr.HitNormal) > 0 then
                    tgt = e
                    break
                end
            end
            if tgt then
                dir = (tgt:WorldSpaceCenter() - hitpos):GetNormalized()
            end
        end

        local d = math.Rand(0.25, 0.95)

        penleft = penleft * d

        local ricochetsounds = self:GetProcessedValue("RicochetSounds", true) or {}

        if #ricochetsounds > 0 then
            sound.Play(ricochetsounds[math.random(#ricochetsounds)], hitpos, 75, math.Rand(90, 110), 1)
        end

        skip = true
    end

    -- if !tr.HitWorld then penmult = penmult * 0.5 end

    if not skip and not allowPenetration then return end
    -- Décoller l’origine de la surface. Le rayon réfléchi ne traverse pas le mur touché.
    local endpos = skip and hitpos + tr.HitNormal * 0.5 or hitpos
    local dist = 8
    local exitpos = endpos

    if !skip then

        if trent.mmRHAe then penmult = trent.mmRHAe end

        penmult = penmult * math.Rand(0.9, 1.1) * math.Rand(0.9, 1.1)

        -- if tr.HitWorld and tr.HitBox > 0 then
        local pentracelen = math.min(math.max(penleft * penmult / 8, 1), 4)

        local ptrent = tr.Entity
        local step = dir * pentracelen
        local traceData = {start = endpos, endpos = endpos + step, mask = MASK_SHOT}
        local ptr = util.TraceLine(traceData)
        local firstSegment = true

        while penleft > 0 and ptr.Fraction < 1 and ptrent == curr_ent and IsPenetrating(ptr, ptrent) do
            penleft = penleft - (pentracelen * penmult)

            if firstSegment then
                firstSegment = false
            else
                traceData.start = endpos
                traceData.endpos = endpos + step
                ptr = util.TraceLine(traceData)
            end

            -- if ARC9.Dev(2) then
            --     local pdeltap = penleft / self:GetValue("Penetration")
            --     local colorlr = Lerp(pdeltap, 0, 255)

            --     debugoverlay.Line(endpos, endpos + (dir * pentracelen), 10, Color(255, colorlr, colorlr), true)
            -- end

            -- if ARC9.Dev(2) then
            --     debugoverlay.Line(endpos, endpos + (dir * pentracelen), 10, Color(255, 0, 0), true)
            -- end

            endpos = endpos + step
            range = range + pentracelen
            exitpos = ptr.HitPos
            dist = pentracelen + 1
        end
        -- else
        --     local td  = {}
        --     td.start  = endpos
        --     td.endpos = endpos + (dir * 520000)
        --     td.mask   = MASK_SHOT

        --     if !tr.HitWorld then
        --         td.filter = tr.Entity
        --     end

        --     td.start = endpos + (dir * 0.25)
        --     local ptr = util.TraceLine(td)

        --     -- Penetrate through to whatever the next thing is

        --     if !ptr.Hit then return end
        --     if ptr.HitSky then return end

        --     -- If we'd shoot through to the sky, then we don't really care if we can penetrate or not.

        --     local ntr = util.TraceLine({
        --         start = ptr.HitPos,
        --         endpos = endpos,
        --         mask = MASK_SHOT
        --     })

        --     -- Go backwards to find out where this thing ends

        --     if ARC9.Dev(2) then
        --         debugoverlay.Line(endpos, ntr.HitPos, 10, Color(255, 0, 0), true)
        --     end
        --     local d1 = (endpos - ntr.HitPos):Length()
        --     local amt = d1 * penmult
        --     endpos = ntr.HitPos

        --     penleft = penleft - amt
        --     range = range + amt

        --     exitpos = ptr.HitPos - (dir * 1)
        --     dist = (ptr.HitPos - ntr.HitPos):Length() + 1
        -- end
    end

    if not skip and tr.HitTexture == "**displacement**" then return end

    if penleft > 0 or skip then
        if (dir:Length() == 0) then return end

        if !ARC9.IsPointOutOfBounds(endpos) then
            local bullet_table = {
                Damage = self:GetProcessedValue("DamageMax", true),
                PPWheelchairARC9 = true,
                Force = 4,
                Tracer = skip and 1 or 0,
                Num = 1,
                Dir = dir,
                Src = endpos,
                Callback = function(att, btr, dmg)
                    range = range + (btr.HitPos - btr.StartPos):Length()
                    self:AfterShotFunction(btr, dmg, range, penleft, alreadypenned)

                    -- if ARC9.Dev(2) then
                    -- 	if SERVER then
                    -- 		debugoverlay.Cross(btr.HitPos, 4, 5, Color(255, 0, 0), false)
                    -- 	else
                    -- 		debugoverlay.Cross(btr.HitPos, 4, 5, Color(255, 255, 255), false)
                    -- 	end
                    -- end
                end
            }
            if table.Count(alreadypenned) == 1 then
                --We penetrated only one entity.
                --The reason why we do this for one entity only is that in 99.99% of cases when we penetrate more than one entity, we won't be penetrating the first entity again with the same penetration instance.
                --God I hope this isn't intensive during firefights, but this is the only way to prevent a double-damage bug where the arm is penetrated and it deals damage to the torso.
                local first_entity = next(alreadypenned)
                if not skip and IsValid(first_entity) and first_entity.GetMaxHealth then
                    bullet_table.IgnoreEntity = first_entity
                end
            end
            self:GetOwner():FireBullets(bullet_table)
        end

        if not skip and not ARC9.IsPointOutOfBounds(exitpos) then
            self:GetOwner():FireBullets({
                Damage = 0,
                PPWheelchairARC9 = true,
                Force = 0,
                Tracer = 0,
                Num = 1,
                Distance = dist,
                Dir = -dir,
                Src = exitpos,
            })
        end
    end
end

function SWEP:GetRicochetChance(tr)
    if !ARC9_ricochet:GetBool() then return 0 end
    local degree = tr.HitNormal:Dot((tr.StartPos - tr.HitPos):GetNormalized())

    degree = 90 - math.deg(math.acos(math.Clamp(degree, -1, 1)))

    local ricmult = ARC9.PenTable[tr.MatType] or 1

    -- 0 at 1
    -- 100 at 0

    if degree > self:GetProcessedValue("RicochetAngleMax", true) then return 0 end

    local c = self:GetProcessedValue("RicochetChance", true)

    c = c * ricmult

    -- c = c * GetConVar("arccw_ricochet_mult"):GetFloat()

    -- c = 100

    c = c * 100

    return math.Clamp(c, 0, 100)
end

local defaultPenetrate = SWEP.Penetrate
local defaultRicochetChance = SWEP.GetRicochetChance
function SWEP:PenetrateImpact(trace, range, remaining, hitEntities)
    local penetrate = self.Penetrate
    local originalPenetrate = penetrate
    if penetrate ~= defaultPenetrate then
        local blocking = bshields and bshields.Blocking
        local wrappers = blocking and blocking.Wrapped
        originalPenetrate = wrappers and wrappers[penetrate] or penetrate
    end
    if originalPenetrate ~= defaultPenetrate or self.GetRicochetChance ~= defaultRicochetChance then
        trace = table.Copy(trace)
    end
    return penetrate(self, trace, range, remaining, hitEntities)
end

