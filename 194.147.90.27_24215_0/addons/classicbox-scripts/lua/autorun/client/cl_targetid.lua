-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_targetid.lua
local cbdraw=classicbox.cbdraw

cbdraw.CreateFont("CustomTargetID",{
font="Roboto",
size=20,
extended=true,
shadow=true
},2)

hook.Add("PostGamemodeLoaded","CustomTargetID_Init",function()
function GAMEMODE:HUDDrawTargetID()
local ply=LocalPlayer():GetEyeTrace().Entity
 if!ply:IsValid()||!ply:IsPlayer()then return end

 local scrw,scrh=ScrW(),ScrH()
local teamcolor=self:GetTeamColor(ply)
local mark=ec_markup.Parse(ply:RichNick(),nil,true,teamcolor,"CustomTargetID","CustomTargetID_Shadow")
mark:Draw(scrw/ 2 - mark:GetWide()/ 2,scrh/ 2+20)

cbdraw.SimpleText(ply:Health().. "%",scrw/ 2,scrh/ 2+40,teamcolor,"CustomTargetID","CustomTargetID_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
cbdraw.SimpleText(ply:HasBuildMode()&&"Билд-мод"||"ПВП-мод",scrw/ 2,scrh/ 2+60,teamcolor,"CustomTargetID","CustomTargetID_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
end

 if pac then
 hook.Add("HUDPaint","pac_onuse_only",function()
if!pac.IsEnabled()||!pac.IsPacOnUseOnly()then return end

 local trace=LocalPlayer():GetEyeTrace()
local ent=trace.Entity

 if!ent.pac_onuse_only||!ent.pac_onuse_only_check then return end
 if trace.HitPos:DistToSqr(trace.StartPos)>72900 then return end

 local scrw,scrh=ScrW(),ScrH()
local teamcolor=GAMEMODE:GetTeamColor(ent)

cbdraw.SimpleText("Нажмите E чтобы отобразить",scrw/ 2,scrh/ 2+100,teamcolor,"CustomTargetID","CustomTargetID_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
cbdraw.SimpleText("PAC3 игрока",scrw/ 2,scrh/ 2+120,teamcolor,"CustomTargetID","CustomTargetID_Shadow",5,TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP)
end)
end
end)
