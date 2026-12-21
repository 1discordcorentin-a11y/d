-- oink.industries
-- lua source: addons/wire/lua/wire/flir.lua



















if!FLIR then FLIR={enabled=false}end
















FLIR.RenderStack={}
FLIR.enabled=false

FLIR.gcvar=CreateClientConVar("wire_flir_gain",2.2,true,false,"Brightness of FLIR ents. Higher = less detail, more visible.",0,10)
cvars.AddChangeCallback("wire_flir_gain",function(_,_,v)
FLIR.gain=v
end)

FLIR.gain=FLIR.gcvar:GetInt()
FLIR.mat=Material("phoenix_storms/concrete0")
FLIR.transmat=Material("phoenix_storms/iron_rails")
FLIR.hide=false

function FLIR.Render(self,flags)
if!FLIR.hide then
 if self.BackupRenderOverride then
 self:BackupRenderOverride(flags)
end
 self:DrawModel(flags)

return
 end
end

FLIR.mapcol={
[ "$pp_colour_brightness"]=0.5,
[ "$pp_colour_contrast"]=0.4
}

FLIR.skycol={
[ "$pp_colour_contrast"]=0.2,
[ "$pp_colour_brightness"]=1
}

FLIR.desat={
["$pp_colour_colour"]=0,
["$pp_colour_contrast"]=1,
["$pp_colour_brightness"]=0
}

FLIR.classWhitelist={

["prop_physics"]=true,
["gmod_wire_hologram"]=true,


["starfall_hologram"]=true,


["sent_prop2mesh"]=true,
["base_anim"]=true,
}



local function RemoveFLIR(ent)
FLIR.RenderStack[ent]=nil
 if ent:IsValid()then
 ent.RenderOverride=ent.BackupRenderOverride
 ent.BackupRenderOverride=nil
 end
end

local function SetFLIR(ent)
if!ent:IsValid()||FLIR.RenderStack[ent]then return end
 local classname=ent:GetClass()

if ent:GetColor().a>0&&(FLIR.classWhitelist[classname]||ent:GetMoveType()==MOVETYPE_VPHYSICS||ent:IsPlayer()||ent:IsNPC()||ent:IsRagdoll())then
 FLIR.RenderStack[ent]=true

 if ent.RenderOverride~=FLIR.Render then
 ent.BackupRenderOverride=ent.RenderOverride
 end

 ent.RenderOverride=FLIR.Render
 end
end

function FLIR.start()
if FLIR.enabled then return else FLIR.enabled=true end

 for _,v in ents.Iterator()do
 SetFLIR(v)
end

 hook.Add("PreRender","wire_flir",function()
render.SetLightingMode(2)
FLIR.hide=true
 end)

hook.Add("PostDraw2DSkyBox","wire_flir",function()
DrawColorModify(FLIR.skycol)
end)

hook.Add("PostDrawOpaqueRenderables","wire_flir",function(_,_,sky)
if sky then return end

 DrawColorModify(FLIR.mapcol)

render.MaterialOverride(FLIR.mat)
render.SuppressEngineLighting(true)
render.SetColorModulation(FLIR.gain,FLIR.gain,FLIR.gain)

for ent in pairs(FLIR.RenderStack)do
 if ent:IsValid()&&!ent:GetNoDraw()then
 if!ent:IsDormant()then
 FLIR.hide=false
 ent:DrawModel()
FLIR.hide=true
 end
 else
 RemoveFLIR(ent)
end
 end

 render.SuppressEngineLighting(false)
render.MaterialOverride(FLIR.transmat)
end)

hook.Add("PostDrawTranslucentRenderables","wire_flir",function()
render.SuppressEngineLighting(false)

render.MaterialOverride(nil)
end)

hook.Add("RenderScreenspaceEffects","wire_flir",function()

DrawColorModify(FLIR.desat)
DrawBloom(0.5,1.0,2,2,2,1,1,1,1)
DrawBokehDOF(1,0.1,0.1)

render.SetLightingMode(0)

end)

hook.Add("OnEntityCreated","wire_flir",function(ent)
if FLIR.enabled then
 SetFLIR(ent)
end
 end)

hook.Add("CreateClientsideRagdoll","wire_flir",function(_,rag)
if FLIR.enabled then
 SetFLIR(rag)
end
 end)
end

function FLIR.stop()
if FLIR.enabled then FLIR.enabled=false else return end

 render.SetLightingMode(0)

hook.Remove("PostDrawOpaqueRenderables","wire_flir")
hook.Remove("PostDrawTranslucentRenderables","wire_flir")
hook.Remove("RenderScreenspaceEffects","wire_flir")
hook.Remove("PostDraw2DSkyBox","wire_flir")
hook.Remove("PreRender","wire_flir")
hook.Remove("OnEntityCreated","wire_flir")
hook.Remove("CreateClientsideRagdoll","wire_flir")

for ent in pairs(FLIR.RenderStack)do
 RemoveFLIR(ent)
end
end

function FLIR.toggle()
if!FLIR.enabled then FLIR.start()else FLIR.stop()end
end

concommand.Add("flir_toggle",function()
FLIR.toggle()
end)

function FLIR.enable(enabled)
if enabled then FLIR.start()else FLIR.stop()end
end

net.Receive("FLIR.enable",function()
local enabled=net.ReadBool()
FLIR.enable(enabled)
end)
