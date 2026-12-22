-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/radio/code/soundredirection/cl_init.lua
if aradio.Config.ReplicateState <= 0 then return end
aradio.Config.SoundDist = aradio.Config.SoundDist or 200

local cache_clrwhite = aradio.Colors.Text
local dist = aradio.Config.SoundDist^2
local gunSounds = {"gun", "fire", "shot"}

hook.Add("EntityEmitSound", "aradio:SoundRedirection", function(infos)
    local lp = LocalPlayer()

    if !lp.aradioChannelID or aradio.stateHear or aradio.noSignal then return end
    if not PPGM.RadioPolicy:Online(lp) then return end

    local bestDist, bestPly
    if infos.Entity:IsPlayer() then
        local v = infos.Entity
        if v == lp or v.aradioChannelID != lp.aradioChannelID or v.aradiomuted or not PPGM.RadioPolicy:Online(v) then return end

        local isBullet = false

        for k, v in ipairs(gunSounds) do
            if string.find(infos.SoundName, v) then
                isBullet = true
                break
            end
        end

        infos.Pos = infos.Entity:GetEyeTrace().HitPos
        bestPly = infos.Entity

        if aradio.Config.ReplicateState == 1 then
            bestDist = 50
        else
            bestDist = isBullet and 50 or infos.Entity:GetPos():DistToSqr(infos.Pos)
        end

        bestPly.aradio_lastgunshot = CurTime()
    end

    if !infos.Pos or lp:GetPos():DistToSqr(infos.Pos) < (aradio.Config.IgnoreSound or 800)^2 then return end

    if !bestPly then
        for k, v in ipairs(ents.FindInSphere(infos.Pos, aradio.Config.SoundDist)) do
            if v != lp and v.aradioChannelID == lp.aradioChannelID and !v.aradiomuted and PPGM.RadioPolicy:Online(v) then

                local b = v:GetShootPos()
                local sqrt = b:DistToSqr(infos.Pos)

                if (!bestDist and sqrt <= dist) or (bestDist and sqrt < bestDist) then
                    bestDist = b:DistToSqr(infos.Pos)
                    bestPly = v
                end
            end
        end
    end

    if bestDist then
        local vol = infos.Volume * ((math.sqrt(bestDist) / aradio.Config.SoundDist) / aradio.Config.SoundDist / 2) * 100
        lp:EmitSound(infos.SoundName, 75, 100, vol, nil, 0, 57)

        bestPly.aradio_lastgunshot = CurTime()

        if IsValid(aradio.playerscrolllist) then
            local p = aradio.playerscrolllist:getMeterPanelPlayer(bestPly)
            if IsValid(p) then
                p:SetTextColor(aradio.Colors.Red)
                p:ColorTo(cache_clrwhite, 1, 0)
            end
        end
    end
end)

