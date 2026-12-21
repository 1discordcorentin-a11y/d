-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/mediaplayer_mimic.lua
















TOOL.Category="Media Player"
TOOL.Name="#tool.mediaplayer_mimic.name"
TOOL.Command=nil
TOOL.ConfigName=""

do
 language.Add("tool.mediaplayer_mimic.name",MediaPlayer.L("mp.tool.mimic.name"))
language.Add("tool.mediaplayer_mimic.desc",MediaPlayer.L("mp.tool.mimic.desc"))
language.Add("tool.mediaplayer_mimic.0",MediaPlayer.L("mp.tool.mimic.usage"))
end




local function IsMediaPlayerTarget(tr)
if!tr||!tr.Hit then return false end

 local ent=tr.Entity
 if!IsValid(ent)||ent:IsWorld()then return false end
 if!ent.IsMediaPlayerEntity then return false end


 if ent:GetClass()=="mediaplayer_spatial_anchor"then return false end

 return true
end
































































































































































































do

 function TOOL:LeftClick(tr)
return IsMediaPlayerTarget(tr)
end

 function TOOL:RightClick(tr)
return IsMediaPlayerTarget(tr)
end

 function TOOL:Reload(tr)
return IsMediaPlayerTarget(tr)
end


 local cam_Start3D2D=cam.Start3D2D
 local cam_End3D2D=cam.End3D2D
 local surface_SetFont=surface.SetFont
 local surface_GetTextSize=surface.GetTextSize
 local surface_SetDrawColor=surface.SetDrawColor
 local surface_DrawRect=surface.DrawRect
 local draw_SimpleText=draw.SimpleText
 local EyeAngles=EyeAngles
 local TEXT_ALIGN_CENTER=TEXT_ALIGN_CENTER

 local HALO_SOURCE_COLOR=Color(0,200,0,255)
local HALO_MIMIC_COLOR=Color(255,140,0,255)
local LABEL_COLOR=Color(255,255,255,255)
local LABEL_BG=Color(0,0,0,200)

local cachedFrame=0
 local cachedSourceHalos={}
local cachedMimicHalos={}
local cachedLabels={}

local function UpdateTargets()
local frame=FrameNumber()
if frame==cachedFrame then return end
 cachedFrame=frame

 local ply=LocalPlayer()
local plyPos=ply:GetPos()
local radiusSqr=2500*2500

 local sourceHalos={}
local mimicHalos={}
local labels={}


local sourceEntIndex=ply:GetNWInt("MimicTool_SourceEnt",0)
if sourceEntIndex>0 then
 local sourceEnt=Entity(sourceEntIndex)
if IsValid(sourceEnt)&&plyPos:DistToSqr(sourceEnt:GetPos())<=radiusSqr then
 sourceHalos[#sourceHalos+1]=sourceEnt
 labels[#labels+1]={
pos=sourceEnt:GetPos()+Vector(0,0,sourceEnt:OBBMaxs().z+15),
text="SOURCE"
}
end
 end


 for _,mp in pairs(MediaPlayer.List)do
 if mp:GetType()=="mimic"&&mp.GetEntity then
 local ent=mp:GetEntity()
if IsValid(ent)&&plyPos:DistToSqr(ent:GetPos())<=radiusSqr then
 mimicHalos[#mimicHalos+1]=ent
 labels[#labels+1]={
pos=ent:GetPos()+Vector(0,0,ent:OBBMaxs().z+15),
text="MIMIC"
}
end
 end
 end

 cachedSourceHalos=sourceHalos
 cachedMimicHalos=mimicHalos
 cachedLabels=labels
 end

 local function MimicToolHalo()
UpdateTargets()

if#cachedSourceHalos>0 then
 halo.Add(cachedSourceHalos,HALO_SOURCE_COLOR,3,3,3)
end
 if#cachedMimicHalos>0 then
 halo.Add(cachedMimicHalos,HALO_MIMIC_COLOR,3,3,3)
end
 end

 local function MimicToolLabels(depth,skybox,skybox3d)
if skybox||skybox3d then return end

 UpdateTargets()

if#cachedLabels==0 then return end

 local billboardAng=Angle(0,EyeAngles().y - 90,90)

for i=1,#cachedLabels do
 local info=cachedLabels[i]
cam_Start3D2D(info.pos,billboardAng,0.15)
surface_SetFont("DermaLarge")
local tw,th=surface_GetTextSize(info.text)
surface_SetDrawColor(LABEL_BG)
surface_DrawRect(-tw/ 2 - 8,-th/ 2 - 4,tw+16,th+8)
draw_SimpleText(info.text,"DermaLarge",0,0,LABEL_COLOR,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
cam_End3D2D()
end
 end

 function TOOL:Think()
if!self._hooksActive then
 self:RegisterHooks()
end
 end

 function TOOL:Deploy()
self:RegisterHooks()
end

 function TOOL:Holster()
self:UnregisterHooks()
end




 function TOOL:RegisterHooks()
if self._hooksActive then return end

 hook.Add("PreDrawHalos","MP.MimicTool.Halo",MimicToolHalo)
hook.Add("PostDrawTranslucentRenderables","MP.MimicTool.Labels",MimicToolLabels)
self._hooksActive=true
 end




 function TOOL:UnregisterHooks()
hook.Remove("PreDrawHalos","MP.MimicTool.Halo")
hook.Remove("PostDrawTranslucentRenderables","MP.MimicTool.Labels")
self._hooksActive=false
 end
end

function TOOL.BuildCPanel(panel)
panel:Help(MediaPlayer.L("mp.tool.mimic.help_copy"))
panel:Help(MediaPlayer.L("mp.tool.mimic.help_paste"))
panel:Help("")
panel:Help(MediaPlayer.L("mp.tool.mimic.help_remove"))
end
