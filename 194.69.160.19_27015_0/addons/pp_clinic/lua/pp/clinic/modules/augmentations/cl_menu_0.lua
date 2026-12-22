-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_menu.lua
local A = PP_Augmentations
if not PP or not PP.UI or not PP.UI.Loaded then
    include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui")
end
local U=PP.UI.Modern
local function notify(text)
    if PP and PP.HUD and PP.HUD.AddNotification then PP.HUD.AddNotification(text,0,5)
    else notification.AddLegacy(text,NOTIFY_HINT,5) end
end
local function send(action,slot,id,options)
    options=options or {}
    local state=A.Client
    net.Start("PP_Aug_Action")
    net.WriteUInt(state.character,32)
    net.WriteEntity(IsValid(A.Menu) and A.Menu.Clinic or NULL)
    local code = action
    if action == "buy" then
        if options.replace then code = "swap" end
        if options.bonusOnly then code = code .. "_bonus" end
    end
    net.WriteString(code)
    net.WriteUInt(slot or 0, 3)
    net.WriteUInt(id or 0, 10)
    net.WriteUInt(options.variant or 1,6) net.WriteUInt(options.hide or 0,2) net.WriteUInt(options.skin or 0,4)
    net.WriteColor(options.color or color_white,false)
    if options.replace then net.WriteUInt(options.replace, 10) end
    if action == "sell" or options.replace then net.WriteUInt(options.saleAmount, 32) end
    net.SendToServer()
end
local function modal(title,text,accept)
    if not IsValid(A.Menu) then return end
    U.ConfirmOverlay(A.Menu,title,text,"Confirmer",accept)
end
local function stats(def)
    if def.Description then return def.Description end
    local p=def.Parameters or {}
    local parts={}
    if p.RunSpeed then parts[#parts+1]="Course +"..p.RunSpeed end
    if p.JumpPower then parts[#parts+1]="Saut +"..p.JumpPower end
    if p.Regen then parts[#parts+1]="Régénération "..p.Regen.." PV/s, hors combat" end
    if p.ArmorRegen then parts[#parts+1]="Régénération "..p.ArmorRegen.." armure/s, hors combat" end
    if p.Cloak then parts[#parts+1]="Furtivité optique • consomme de l'énergie" end
    if p.Nightvision then parts[#parts+1]="Vision nocturne" end
    if p.Thermalvision then parts[#parts+1]="Vision thermique" end
    if p.Echolocation then parts[#parts+1]="Écholocation" end
    local names={[DMG_BULLET]="balles",[DMG_BUCKSHOT]="chevrotine",[DMG_BLAST]="explosions",[DMG_FALL]="chutes",[DMG_GENERIC]="autres"}
    for kind,value in SortedPairs(p.Protection or {}) do parts[#parts+1]="Protection "..(names[kind] or tostring(kind)).." "..value.."%" end
    return table.concat(parts,"   /   ")
end
local function isInstalled(slot,id)
    local d=A.Client.data
    if slot == 5 then return d.chips[tostring(id)] end
    if slot == 6 then return A.EyeID(LocalPlayer()) == id end
    local limb=d.slots[tostring(slot)]
    return limb and limb.id == id
end
function A.ValidLocalClinic(ent)
    local ply=LocalPlayer()
    return IsValid(ent) and IsValid(ply) and ent:GetPos():DistToSqr(ply:GetPos())<=A.Config.MaxDistance^2
end

A.UI={send=send,modal=modal,stats=stats,isInstalled=isInstalled}
net.Receive("PP_Aug_Notify",function() notify(net.ReadString()) end)
concommand.Add("pp_augmentations",function() A.OpenMenu() end)
concommand.Add("cyber_augs_command_infokey",function() A.OpenMenu() end)

