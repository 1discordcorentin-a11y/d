-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/discord/client/cl_vip_announcements.lua
local queue, current = {}, nil
local function escapeName(name)
    if echat and echat.EscapeParsed then return echat:EscapeParsed(name) end
    return name
end
net.Receive("PPDiscordLink.VIPAnnouncement",function()
    local name,streak,total=net.ReadString(),net.ReadUInt(16),net.ReadUInt(16)
    local gift,duration,stock,extension=net.ReadBool(),net.ReadString(),net.ReadBool(),net.ReadBool()
    if name=="" or streak<1 or total<1 then return end
    local action=streak==1 and " rejoint les VIP !" or " renouvelle son VIP !"
    local detail,title
    if gift then
        action=stock and " récupère un cadeau VIP en réserve !" or extension and " prolonge son VIP offert !" or " reçoit un VIP offert !"
        detail="Durée offerte : "..duration..(stock and " · Activation après Patreon." or " · Félicitations !")
        title=stock and "Cadeau VIP en réserve" or extension and "VIP offert prolongé" or "Nouveau VIP offert"
    end
    chat.AddText(unpack(PP.UI.SupporterChat(escapeName(name),action,streak,total,detail)))

    if PP and PP.HUD and PP.HUD.IsCustomEnabled and PP.HUD.IsCustomEnabled("ChatBox") and PP.HUD.AddChatMessage then
        PP.HUD.AddChatMessage("VIP ★",name..action.." "..(detail or streak.." mois consécutif(s), "..total.." au total."),PP.UI.Color("amber"))
    end
    queue[#queue+1]={name=name,streak=streak,total=total,action=action,detail=detail,title=title}
    if #queue>8 then table.remove(queue,1) end
end)
hook.Add("HUDPaint","PPDiscordLink.VIPCelebration",function()
    local now = RealTime()
    local hud = PP and PP.HUD
    if hud and hud.IsTabletFocusActive and hud.IsTabletFocusActive() then
        if current and not current.hiddenAt then current.hiddenAt = now end
        return
    end
    if not current then
        if #queue == 0 then return end
        current = table.remove(queue, 1)
        current.started = now
    elseif current.hiddenAt then
        current.started = current.started + now - current.hiddenAt
        current.hiddenAt = nil
    end
    local elapsed = now - current.started
    if elapsed>=7 then current=nil return end
    local fade=math.min(math.Clamp(elapsed/.5,0,1),math.Clamp((7-elapsed)/1.2,0,1))
    PP.UI.HUD.SupporterCelebration(current,elapsed,fade)
end)

