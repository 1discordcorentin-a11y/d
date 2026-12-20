-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/jobs/hitmenu/cl_init.lua
local localplayer
local textCol1, textCol2 = Color(0, 0, 0, 200), Color(128, 30, 30, 255)
local plyMeta = FindMetaTable("Player")

hook.Add("HUDPaint", "DrawHitOption", function()
    local localplayer = LocalPlayer()
    local x, y
    local ply = localplayer:GetEyeTrace().Entity

    if localplayer:isHitman() and localplayer:hasHit() and IsValid(localplayer:getHitTarget()) then
        if Camo.IsEnabled(ply) or ply.Disguise then
            return
        end
        x, y = chat.GetChatBoxPos()
        local text = DarkRP.getPhrase("current_hit", localplayer:getHitTarget():Nick())
        draw.DrawNonParsedText(text, "HUDNumber5", x + 1, y + 1, textCol1, 0)
        draw.DrawNonParsedText(text, "HUDNumber5", x, y, team.GetColor(localplayer:getHitTarget():Team()), 0)
    end
end)

hook.Add("nw.HitTarget", "DarkRP.HitTargetChange", function(ply, new, old)
	if new == nil && IsValid(old) then
    	hook.Run("onHitCompleted", ply, old)
	elseif IsValid(new) then
    	hook.Run("onHitAccepted", ply, new)
	end
end)

