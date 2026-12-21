-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/trails.lua

TOOL.Category="Render"
TOOL.Name="#tool.trails.name"

TOOL.ClientConVar[ "r"]=255
TOOL.ClientConVar[ "g"]=255
TOOL.ClientConVar[ "b"]=255
TOOL.ClientConVar[ "a"]=255

TOOL.ClientConVar[ "length"]=5
TOOL.ClientConVar[ "startsize"]=32
TOOL.ClientConVar[ "endsize"]=0

TOOL.ClientConVar[ "material"]="trails/lol"

TOOL.Information={
{name="left"},
{name="right"}
}

cleanup.Register("trails")

local function SetTrails(ply,ent,data)

if IsValid(ent.SToolTrail)then

 ent.SToolTrail:Remove()
ent.SToolTrail=nil

 end

 if!data then

 duplicator.ClearEntityModifier(ent,"trail")
return

 end


 if data.StartSize<=0&&data.EndSize<=0 then return end


 if!game.SinglePlayer()then


 if!list.Contains("trail_materials",data.Material)then return end


 data.Length=math.Clamp(data.Length,0.1,10)
data.EndSize=math.Clamp(data.EndSize,0,128)
data.StartSize=math.Clamp(data.StartSize,0,128)

end

 data.StartSize=math.max(0.0001,data.StartSize)

local trail_entity=util.SpriteTrail(ent,0,data.Color,false,data.StartSize,data.EndSize,data.Length,1/((data.StartSize+data.EndSize)*0.5),data.Material .. ".vmt")
if!IsValid(trail_entity)then return end

 ent.SToolTrail=trail_entity

 if IsValid(ply)then
 ply:AddCleanup("trails",trail_entity)
end

 duplicator.StoreEntityModifier(ent,"trail",data)

return trail_entity

end




function TOOL:LeftClick(trace)

if!IsValid(trace.Entity)then return false end
 if trace.Entity:IsPlayer()then return false end
 do return true end





























end

function TOOL:RightClick(trace)

if!IsValid(trace.Entity)then return false end
 if trace.Entity:IsPlayer()then return false end
 do return true end




end





list.Set("trail_materials","#trail.plasma","trails/plasma")
list.Set("trail_materials","#trail.tube","trails/tube")
list.Set("trail_materials","#trail.electric","trails/electric")
list.Set("trail_materials","#trail.smoke","trails/smoke")
list.Set("trail_materials","#trail.laser","trails/laser")
list.Set("trail_materials","#trail.physbeam","trails/physbeam")
list.Set("trail_materials","#trail.love","trails/love")
list.Set("trail_materials","#trail.lol","trails/lol")

if IsMounted("tf")then
 list.Set("trail_materials","#trail.beam001_blu","effects/beam001_blu")
list.Set("trail_materials","#trail.beam001_red","effects/beam001_red")
list.Set("trail_materials","#trail.beam001_white","effects/beam001_white")
list.Set("trail_materials","#trail.arrowtrail_blu","effects/arrowtrail_blu")
list.Set("trail_materials","#trail.arrowtrail_red","effects/arrowtrail_red")
list.Set("trail_materials","#trail.repair_claw_trail_blue","effects/repair_claw_trail_blue")
list.Set("trail_materials","#trail.repair_claw_trail_red","effects/repair_claw_trail_red")
list.Set("trail_materials","#trail.australiumtrail_red","effects/australiumtrail_red")
list.Set("trail_materials","#trail.beam_generic01","effects/beam_generic01")
end

local ConVarsDefault=TOOL:BuildConVarList()

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.trails.desc")
CPanel:ToolPresets("trails",ConVarsDefault)

CPanel:ColorPicker("#tool.trails.color","trails_r","trails_g","trails_b","trails_a")

CPanel:NumSlider("#tool.trails.length","trails_length",0,10)
CPanel:NumSlider("#tool.trails.startsize","trails_startsize",0,128)
CPanel:NumSlider("#tool.trails.endsize","trails_endsize",0,128)

CPanel:MatSelect("trails_material",list.Get("trail_materials"),true,0.25,0.25)

end
