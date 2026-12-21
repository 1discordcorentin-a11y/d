-- oink.industries
-- lua source: addons/wire/lua/wire/client/cl_wirelib.lua





local WIRE_SCROLL_SPEED=0.5
local WIRE_SECONDS_PER_BLINK=0.5
local Wire_DisableWireRender=CreateClientConVar("cl_wire_disablewirerender",0,true,false)

WIRE_CLIENT_INSTALLED=1


local BeamMat=Material("tripmine_laser")
local BeamMatHR=Material("Models/effects/comball_tape")

local scroll,scroll_offset=0,0


local CurTime=CurTime
local render_SetMaterial=render.SetMaterial
local render_StartBeam=render.StartBeam
local render_AddBeam=render.AddBeam
local render_EndBeam=render.EndBeam
local render_DrawBeam=render.DrawBeam
local EntityMeta=FindMetaTable("Entity")
local IsValid=EntityMeta.IsValid
local ent_GetTable=EntityMeta.GetTable
local ent_WorldToLocal=EntityMeta.WorldToLocal
local ent_LocalToWorld=EntityMeta.LocalToWorld
local Vector=Vector

hook.Add("Think","Wire.WireScroll",function()
scroll_offset=CurTime()*WIRE_SCROLL_SPEED
end)

local nodeTransformer=WireLib.GetComputeIfEntityTransformDirty(function(ent)
return setmetatable({},{__index=function(t,k)
local transformed=ent_LocalToWorld(ent,k)
t[k]=transformed
 return transformed
 end})
end)

hook.Add("EntityRemoved","WireLib_Node_Cache_Cleanup",function(ent)
nodeTransformer[ent]=nil
end)

local mats_cache={}

local function getmat(mat)
local cached_mat=mats_cache[mat]

if!cached_mat then
 cached_mat=Material(mat)
mats_cache[mat]=cached_mat
 end

 return cached_mat
end

local function Wire_Render_Enabled(ent)
local ent_tbl=ent_GetTable(ent)
local wires=ent_tbl.WirePaths

 if!wires then
 ent_tbl.WirePaths={}

net.Start("WireLib.Paths.RequestPaths")
net.WriteEntity(ent)
net.SendToServer()

return
 end


 local blink=ent_tbl.WireBlinkWire
 local start,color,nodes,len,endpos,node,node_ent,last_node_ent,vector_cache,width

 for net_name,wiretbl in pairs(wires)do
 width=wiretbl.Width

 if width>0&&(blink~=net_name||(CurTime()%WIRE_SECONDS_PER_BLINK)/ WIRE_SECONDS_PER_BLINK<0.5)then
 nodes=wiretbl.Path
 len=#nodes

 if len>0 then
 last_node_ent=ent
 vector_cache=nodeTransformer(ent)
start=vector_cache[wiretbl.StartPos]
color=wiretbl.Color
 scroll=scroll_offset

 render_SetMaterial(getmat(wiretbl.Material))
render_StartBeam(len*2+1)
render_AddBeam(start,width,scroll,color)

for j=1,len do
 node=nodes[j]
node_ent=node.Entity

 if IsValid(node_ent)then
 if node_ent~=last_node_ent then
 last_node_ent=node_ent
 vector_cache=nodeTransformer(node_ent)
end

 endpos=vector_cache[node.Pos]
scroll=scroll+endpos:Distance(start)/ 10
 render_AddBeam(endpos,width,scroll,color)
render_AddBeam(endpos,width,scroll,color)
start=endpos
 end
 end

 render_EndBeam()
end
 end
 end
end

local function Set_Disable_Wire_Render(_,_,val)
Wire_Render=tobool(val)&&function()end||Wire_Render_Enabled
end

Set_Disable_Wire_Render(nil,nil,Wire_DisableWireRender:GetBool())
cvars.AddChangeCallback("cl_wire_disablewirerender",Set_Disable_Wire_Render)

local function Wire_GetWireRenderBounds(ent)
local tab=ent_GetTable(ent)
local bbmin,bbmax=ent:OBBMins(),ent:OBBMaxs()
local minx,miny,minz=bbmin:Unpack()
local maxx,maxy,maxz=bbmax:Unpack()

local WirePaths=tab.WirePaths

 if WirePaths then
 for net_name,wiretbl in pairs(WirePaths)do
 for _,v in ipairs(wiretbl.Path)do
 local node_ent=v.Entity

 if IsValid(node_ent)then
 local x,y,z=ent_WorldToLocal(ent,ent_LocalToWorld(node_ent,v.Pos)):Unpack()
if x<minx then minx=x end
 if y<miny then miny=y end
 if z<minz then minz=z end
 if x>maxx then maxx=x end
 if y>maxy then maxy=y end
 if z>maxz then maxz=z end
 end
 end
 end
 end

 local ExtraRBoxPoints=tab.ExtraRBoxPoints

 if ExtraRBoxPoints then
 for _,point in pairs(ExtraRBoxPoints)do
 local x,y,z=point:Unpack()
if x<minx then minx=x end
 if y<miny then miny=y end
 if z<minz then minz=z end
 if x>maxx then maxx=x end
 if y>maxy then maxy=y end
 if z>maxz then maxz=z end
 end
 end

 bbmin:SetUnpacked(minx,miny,minz)
bbmax:SetUnpacked(maxx,maxy,maxz)

return bbmin,bbmax
end

function Wire_UpdateRenderBounds(ent)
ent:SetRenderBounds(Wire_GetWireRenderBounds(ent))
end

function Wire_DrawTracerBeam(ent,beam_num,hilight,beam_length)
local entsTbl=EntityMeta.GetTable(ent)
local beam_length=beam_length||entsTbl.GetBeamLength(ent,beam_num)
if beam_length==0 then return end
 local pos=EntityMeta.GetPos(ent)
local trace={}
local target=entsTbl.GetTarget&&entsTbl.GetTarget(ent)||nil

 if target&&(target.X~=0||target.Y~=0||target.Z~=0)then
 trace.endpos=pos+(target - pos):GetNormalized()*beam_length
 if trace.endpos[1]~=trace.endpos[1]then trace.endpos=pos+Vector(entsTbl.GetBeamLength(ent),0,0)end
 elseif entsTbl.GetSkewX&&entsTbl.GetSkewY then
 local x,y=entsTbl.GetSkewX(ent,beam_num),entsTbl.GetSkewY(ent,beam_num)
if x~=0||y~=0 then
 local skew=Vector(x,y,1)
skew=skew*(beam_length/skew:Length())
local beam_x=EntityMeta.GetRight(ent)*skew.x
 local beam_y=EntityMeta.GetForward(ent)*skew.y
 local beam_z=EntityMeta.GetUp(ent)*skew.z
 trace.endpos=pos+beam_x+beam_y+beam_z
 else
 trace.endpos=pos+EntityMeta.GetUp(ent)*beam_length
 end
 else
 trace.endpos=pos+EntityMeta.GetUp(ent)*beam_length
 end

 trace.start=pos
 trace.filter={ent}
if entsTbl.GetTraceWater&&entsTbl.GetTraceWater(ent)then trace.mask=MASK_ALL end
 trace=util.TraceLine(trace)

ent.ExtraRBoxPoints=ent.ExtraRBoxPoints||{}
ent.ExtraRBoxPoints[beam_num]=EntityMeta.WorldToLocal(ent,trace.HitPos)

render_SetMaterial(BeamMat)
render_DrawBeam(pos,trace.HitPos,6,0,10,EntityMeta.GetColor(ent))
if hilight then
 render_SetMaterial(BeamMatHR)
render_DrawBeam(pos,trace.HitPos,6,0,10,Color(255,255,255,255))
end
end

hook.Add("InitPostEntity","language_strings",function()
for class,tbl in pairs(scripted_ents.GetList())do
 if tbl.t.PrintName&&tbl.t.PrintName~=""then
 language.Add(class,tbl.t.PrintName)
end
 end
end)

function Derma_StringRequestNoBlur(...)
local panel=Derma_StringRequest(...)
panel:SetBackgroundBlur(false)
return panel
end

function Derma_QueryNoBlur(...)
local panel=Derma_Query(...)
panel:SetBackgroundBlur(false)
return panel
end

local old_renderhalos=WireLib.__old_renderhalos||hook.GetTable().PostDrawEffects.RenderHalos
WireLib.__old_renderhalos=old_renderhalos
if old_renderhalos~=nil then
 hook.Add("PostDrawEffects","RenderHalos",function()
if hook.Run("ShouldDrawHalos")==false then return end

 old_renderhalos()
end)
else
 ErrorNoHalt("Wiremod RenderHalos detour failed (RenderHalos hook not found)!")
end



local severity2word={
[2]="warning",
[3]="error"
}

local notify_antispam=0









local function notify(ply,msg,severity,chatprint,color)
if!severity then severity=1 end
 if chatprint==nil then chatprint=severity<2 end

 if chatprint then
 chat.AddText(unpack(WireLib.NotifyBuilder(msg,severity,color)))
chat.PlaySound()
else
 MsgC(unpack(WireLib.NotifyBuilder(msg,severity,color)))
local time=CurTime()
if severity>1&&notify_antispam<time then
 notify_antispam=time+1
 notification.AddLegacy(string.format("Wiremod %s! Check your console for details",severity2word[severity]),NOTIFY_ERROR,5)
surface.PlaySound(severity==3&&"vo/k_lab/kl_fiddlesticks.wav"||"buttons/button22.wav")
end
 end
end
WireLib.Notify=notify


WireLib.Net.Trivial.Receive("notify",function()
local severity=net.ReadUInt(4)
local color=net.ReadBool()&&net.ReadColor(false)||nil
 local msg=util.Decompress(net.ReadData(net.ReadUInt(11)))
notify(nil,msg,severity,net.ReadBool(),color)
end)
