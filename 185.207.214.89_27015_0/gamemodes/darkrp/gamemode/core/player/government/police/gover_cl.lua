-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/player/government/police/gover_cl.lua
net.Receive("rp.GovernmentRequare_vec", function()
	local pos = net.ReadVector()
	local reason = net.ReadString()

	chat.AddText(Color(200,0,0), "[ВЫЗОВ ПОЛИЦИИ] ", Color(255,255,125), reason .. "!")
    EmitSound( Sound( "garrysmod/balloon_pop_cute.wav" ), LocalPlayer():GetPos(), 1, CHAN_AUTO, 1, 75, 0, 100 )

    AddGPSPos(pos, 300, "Вызов: " .. reason, "icon16/sound.png")
end)

local pendingJobGPS, nextJobGPS = nil, 0
local gpsTimer = "rp.JobGPS.Ready"
timer.Remove(gpsTimer)

local function sendJobGPS()
    local request = pendingJobGPS
    if not request or not IsValid(Player(request.uid)) or RealTime() >= request.time + 5 then
        pendingJobGPS = nil
        timer.Remove(gpsTimer)
        return true
    end
    if util.NetworkStringToID("rp.JobGPS") == 0 then return end
    timer.Remove(gpsTimer)
    net.Start("rp.JobGPS")
    net.WriteUInt(request.uid, 32)
    net.SendToServer()
    return true
end

function rp.RequestJobGPS(target, add, icon)
    if not IsValid(target) then return end
    icon = icon or "icon16/user_red.png"
    if not target:IsDormant() then
        pendingJobGPS = nil
        timer.Remove(gpsTimer)
        add(target:GetPos(), 450, target:GetJobName(), icon)
        return
    end
    local now = RealTime()
    if now < nextJobGPS then return end
    nextJobGPS = now + 1
    pendingJobGPS = {uid = target:UserID(), time = now, add = add, icon = icon}
    if not sendJobGPS() then timer.Create(gpsTimer, 0.1, 50, sendJobGPS) end
end

net.Receive("rp.JobGPS", function()
    local uid = net.ReadUInt(32)
    local request = pendingJobGPS
    if not request or uid ~= request.uid then return end
    pendingJobGPS = nil
    local target = Player(uid)
    if not IsValid(target) or RealTime() > request.time + 5 then return end
    local job = target:Team()
    if job ~= TEAM_COOK and job ~= TEAM_DOCTOR and job ~= TEAM_GUN then return end
    request.add(net.ReadVector(), 450, target:GetJobName(), request.icon)
end)

net.Receive("rp.GovernmentRequare", function(len)
    local ply = net.ReadEntity()
    local reason = net.ReadString()
    local pos
    if len > MAX_EDICT_BITS + (#reason + 1) * 8 then
        pos = net.ReadVector()
    elseif IsValid(ply) then
        pos = ply:GetPos()
    else
        return
    end

    if IsValid(ply) then
        chat.AddText(Color(200,0,0), "[ВЫЗОВ ПОЛИЦИИ] ", ply:GetJobColor(), ply:Nick(), Color(255,255,255), " вызывает полицию: ", Color(255,255,125), reason .. "!")
    else
        chat.AddText(Color(200,0,0), "[ВЫЗОВ ПОЛИЦИИ] ", Color(255,255,125), reason .. "!")
    end
    EmitSound( Sound( "garrysmod/balloon_pop_cute.wav" ), LocalPlayer():GetPos(), 1, CHAN_AUTO, 1, 75, 0, 100 )

    AddGPSPos(pos, 300, "Вызов: " .. reason, "icon16/sound.png")
end)

hook.Remove("PostDrawTranslucentRenderables", "PoliceWH")

