-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/discord/client/cl_link.lua
PPDiscordLink = PPDiscordLink or {}
local D = PPDiscordLink
local frame, status
local binding,unlinkPending
local unlinkSerial,nextUnlink=0,0
D.Linked = nil
D.NextStateRequest = 0
function D.IsLinked() return D.Linked == true end
function D.CanLink() return D.Linked == false end
function D.CanUnlink() return D.IsLinked() and binding~=nil and not unlinkPending end
function D.RequestState()
    if not IsValid(LocalPlayer()) or (D.NextStateRequest or 0) > CurTime() then return end
    D.NextStateRequest = CurTime() + 5
    net.Start("PPDiscordLink.State") net.SendToServer()
end
local function setLinked(linked,id)
    D.Linked = linked == true
    binding=D.Linked and id or nil
    if D.Linked and IsValid(frame) then frame:Remove() end
    hook.Run("PPDiscordLink.StateChanged", D.Linked)
end
net.Receive("PPDiscordLink.State",function(length)
    local linked=net.ReadBool()
    local id=linked and length>1 and net.ReadString() or nil
    setLinked(linked,id and #id==32 and not string.find(id,"[^a-f0-9]") and id or nil)
end)
hook.Add("InitPostEntity", "PPDiscordLink.State", D.RequestState)

timer.Simple(0, D.RequestState)
function D.RequestUnlink(expected)
    if expected and expected~=binding then
        notification.AddLegacy("Votre liaison Discord a changé. Vérifiez son état dans le menu.",NOTIFY_ERROR,8)
        return false
    end
    if not D.CanUnlink() or not IsValid(LocalPlayer()) then return false end
    if nextUnlink>CurTime() then
        notification.AddLegacy("Patientez quelques instants avant de réessayer.",NOTIFY_ERROR,8)
        return false
    end
    nextUnlink=CurTime()+13
    unlinkSerial=(unlinkSerial+1)%65536
    local request=unlinkSerial
    unlinkPending=request
    net.Start("PPDiscordLink.Unlink")
    net.WriteString(binding) net.WriteUInt(request,16) net.SendToServer()
    timer.Simple(30,function()
        if unlinkPending~=request then return end
        unlinkPending=nil
        notification.AddLegacy("Déliaison Discord non confirmée. L’état de votre liaison va être vérifié.",NOTIFY_ERROR,8)
        D.RequestState()
        hook.Run("PPDiscordLink.StateChanged",D.Linked)
    end)
    hook.Run("PPDiscordLink.StateChanged",D.Linked)
    return true
end
function D.PrepareUnlink()
    if not D.CanUnlink() then return end
    local expected=binding
    return function() return D.RequestUnlink(expected) end
end
net.Receive("PPDiscordLink.UnlinkResult",function()
    local request=net.ReadUInt(16)
    if unlinkPending~=request then return end
    unlinkPending=nil
    local ok,message=net.ReadBool(),net.ReadString()
    notification.AddLegacy(message,ok and NOTIFY_GENERIC or NOTIFY_ERROR,8)
    hook.Run("PPDiscordLink.StateChanged",D.Linked)
end)
function D.OpenMenu()
    if not D.CanLink() then D.RequestState() return end
    if IsValid(frame) then frame:Remove() end
    status=nil
    frame=PP.UI.CodeLinkWindow({
        title="Liaison Discord",
        status=function() return status or "Code personnel · ne le partagez pas" end,
        submit=function(value,window)
            if not D.CanLink() then window:Remove() return end
            local code=string.upper(string.Trim(value))
            if #code~=12 or not string.match(code,"^[A-F0-9]+$") then status="Code invalide · 12 caractères de 0 à 9 ou de A à F attendus" return end
            if (D.NextSubmit or 0)>CurTime() then status="Veuillez patienter avant de réessayer" return end
            D.NextSubmit=CurTime()+12
            net.Start("PPDiscordLink.Claim") net.WriteString(code) net.SendToServer()
            window.PPCode:SetText("") status="Validation en cours…"
        end
    })
end
net.Receive("PPDiscordLink.Result",function()
    local ok,message=net.ReadBool(),net.ReadString()
    if ok then setLinked(true,binding) end
    status=ok and "Liaison validée" or "Échec · consultez la notification"
    notification.AddLegacy(message,ok and NOTIFY_GENERIC or NOTIFY_ERROR,8)
end)

