-- oink.industries
-- lua source: addons/buildmode/lua/autorun/sh_buildmode.lua
local PLAYER=FindMetaTable("Player")

function PLAYER:HasBuildMode()
return self:GetCBBool("build_pvp")
end

 do
 CreateClientConVar("classicbox_buildmode_damage","0",true,true)

hook.Add("Initialize","BuildMode_PatchCPP",function()
if CPP then
 local draw_hud=GetConVar("cpp_drawpropowners")
local color_background=Color(0,0,0,110)
local color_green=Color(0,255,0)
local color_red=Color(255,0,0)

hook.Add("HUDPaint","CPP_InfoBox",function()
if!draw_hud:GetBool()then return end

 local ent=LocalPlayer():GetEyeTrace().Entity
 if!ent:IsValid()||ent:IsPlayer()then return end

 local owner=CPP.GetOwner(ent)
draw.WordBox(4,0,ScrH()/ 2,IsValid(owner)&&owner:Nick()..(owner:HasBuildMode()&&" (BUILD)"||" (PVP)")||"world","Default",color_background,CPP.CanTouch(LocalPlayer(),ent)&&color_green||color_red)
end)
end
 end)

list.Set(
"DesktopWindows",
"BuildMode_Context",
{
title="Билд-мод",
icon="gamemodes/sandbox/icon24.png",
init=function()
RunConsoleCommand("ulx",LocalPlayer():HasBuildMode()&&"pvp"||"build")
end
}
)
end

hook.Add("PlayerNoClip","BuildMode_BlockNoclip",function(ply,on)
if on&&!ply:HasBuildMode()then
 return false
 end
end)
