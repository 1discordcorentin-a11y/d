-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/sh_point_confirmation.lua
local ME=PPMiniEvents
if SERVER then
    util.AddNetworkString("PPME.ConfirmPointClear")
    local pending=setmetatable({},{__mode="k"})
    local sequence=0
    local function points(kind) return kind=="gas" and ME.GetGasPoints() or ME.GetFirePoints() end
    local function revision(kind) return util.CRC(util.TableToJSON(points(kind)) or "") end
    local function equipped(p,kind)
        local w=p:GetActiveWeapon()
        return IsValid(w) and w:GetClass()=="gmod_tool" and w:GetMode()=="pp_minievent_"..kind.."_points"
    end
    function ME.RequestPointClear(p,kind)
        if (kind~="fire" and kind~="gas") or not ME.CanEditPoints(p,kind) or not equipped(p,kind) then return false end
        if pending[p] and pending[p].expires>CurTime() then return false end
        local count=#points(kind) if count==0 then ME.Notify(p,"Aucun point à supprimer.") return false end
        sequence=(sequence+1)%4294967295
        pending[p]={kind=kind,id=sequence,map=game.GetMap(),revision=revision(kind),expires=CurTime()+30}
        net.Start("PPME.ConfirmPointClear") net.WriteUInt(sequence,32) net.WriteString(kind) net.WriteUInt(count,16) net.Send(p)
        return true
    end
    net.Receive("PPME.ConfirmPointClear",function(_,p)
        local id,accepted=net.ReadUInt(32),net.ReadBool()
        local request=pending[p]
        if not request or request.id~=id then return end
        pending[p]=nil
        if not accepted then return end
        if request.expires<CurTime() or request.map~=game.GetMap() or not ME.CanEditPoints(p,request.kind)
            or not equipped(p,request.kind) then return end
        if request.revision~=revision(request.kind) then
            ME.Notify(p,"Les points ont changé. Appuie sur R pour confirmer à nouveau.","warning") return
        end
        local ok,reason
        if request.kind=="gas" then ok,reason=ME.ClearGasPoints(p) else ok,reason=ME.ClearFirePoints(p) end
        ME.Notify(p,ok and "Les points de cette carte ont été supprimés après confirmation."
            or (reason or "La suppression des points a échoué."),ok and "success" or "warning")
    end)
else
    local active
    net.Receive("PPME.ConfirmPointClear",function()
        local id,kind,count=net.ReadUInt(32),net.ReadString(),net.ReadUInt(16)
        if IsValid(active) then active:Remove() end
        active=PP.UI.Tools.Decision("Effacer les points",
            "Supprimer les "..count.." points "..(kind=="gas" and "de fuite de gaz" or "d’incendie").." de cette carte ?",
            "Tout supprimer",function(accepted)
                net.Start("PPME.ConfirmPointClear")
                net.WriteUInt(id,32) net.WriteBool(accepted) net.SendToServer()
            end)
    end)
end

