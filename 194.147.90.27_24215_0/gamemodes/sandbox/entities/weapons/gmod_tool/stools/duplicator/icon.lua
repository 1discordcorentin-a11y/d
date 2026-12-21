-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/duplicator/icon.lua

hook.Add("PostRender","RenderDupeIcon",function()




if!g_ClientSaveDupe then return end




 local Dupe=g_ClientSaveDupe
 g_ClientSaveDupe=nil

 local FOV=17




 local Size=Dupe.Maxs - Dupe.Mins
 local Radius=Size:Length()*0.5
 local CamDist=Radius/ math.sin(math.rad(FOV)/ 2)
local Center=LerpVector(0.5,Dupe.Mins,Dupe.Maxs)
local CamPos=Center+Vector(-1,0,0.5):GetNormalized()*CamDist
 local EyeAng=(Center - CamPos):GetNormalized():Angle()




local view={
type="3D",
origin=CamPos,
angles=EyeAng,
x=0,
y=0,
w=512,
h=512,
aspect=1,
fov=FOV
}




local entities={}
local i=0
 for k,ent in pairs(Dupe.Entities)do

 if ent.Class=="prop_ragdoll"then

 entities[ k]=ClientsideRagdoll(ent.Model||"error.mdl",RENDERGROUP_OTHER)

if istable(ent.PhysicsObjects)then

 for boneid,v in pairs(ent.PhysicsObjects)do

 local obj=entities[ k]:GetPhysicsObjectNum(boneid)
if IsValid(obj)then
 obj:SetPos(v.Pos)
obj:SetAngles(v.Angle)
end

 end

 entities[ k]:InvalidateBoneCache()

end

 else

 entities[ k]=ClientsideModel(ent.Model||"error.mdl",RENDERGROUP_OTHER)

end
 i=i+1

 end




 render.SetMaterial(Material("gui/dupe_bg.png"))
render.DrawScreenQuadEx(0,0,512,512)
render.UpdateRefractTexture()





render.SuppressEngineLighting(true)




if i<800 then
 local BorderSize=CamDist*0.004
 local Up=EyeAng:Up()*BorderSize
 local Right=EyeAng:Right()*BorderSize

 render.SetColorModulation(1,1,1)
render.SetBlend(1)
render.MaterialOverride(Material("models/debug/debugwhite"))


for k,v in pairs(Dupe.Entities)do


 entities[ k]:SetSkin(v.Skin||0)
for bg_k,bg_v in pairs(v.BodyG||{})do entities[ k]:SetBodygroup(bg_k,bg_v)end

 for j=0,math.tau,0.2 do

 view.origin=CamPos+Up*math.sin(j)+Right*math.cos(j)
cam.Start(view)

render.Model({
model=v.Model,
pos=v.Pos,
angle=v.Angle
},entities[ k])

cam.End()

end

 end


 render.ClearDepth()
render.SetColorModulation(0,0,0)
render.SetBlend(1)


BorderSize=CamDist*0.002
 Up=EyeAng:Up()*BorderSize
 Right=EyeAng:Right()*BorderSize


 for k,v in pairs(Dupe.Entities)do

 for j=0,math.tau,0.2 do

 view.origin=CamPos+Up*math.sin(j)+Right*math.cos(j)
cam.Start(view)

render.Model({
model=v.Model,
pos=v.Pos,
angle=v.Angle
},entities[ k])

cam.End()

end

 end
 end






 render.ClearDepth()


render.SetModelLighting(0,0,0,0)
render.SetModelLighting(1,2,2,2)
render.SetModelLighting(2,3,2,0)
render.SetModelLighting(3,0.5,2.0,2.5)
render.SetModelLighting(4,3,3,3)
render.SetModelLighting(5,0,0,0)
render.MaterialOverride(nil)

view.origin=CamPos
 cam.Start(view)


for k,v in pairs(Dupe.Entities)do

 render.SetColorModulation(1,1,1)
render.SetBlend(1)


if v._DuplicatedColor then
 render.SetColorModulation(v._DuplicatedColor.r/ 255,v._DuplicatedColor.g/ 255,v._DuplicatedColor.b/ 255)

end
 if v._DuplicatedMaterial then render.MaterialOverride(Material(v._DuplicatedMaterial))end

 if istable(v.EntityMods)then

 if istable(v.EntityMods.colour)then
 render.SetColorModulation(v.EntityMods.colour.Color.r/ 255,v.EntityMods.colour.Color.g/ 255,v.EntityMods.colour.Color.b/ 255)

end

 if istable(v.EntityMods.material)then
 render.MaterialOverride(Material(v.EntityMods.material.MaterialOverride))
end

 end

 render.Model({
model=v.Model,
pos=v.Pos,
angle=v.Angle
},entities[ k])

render.MaterialOverride(nil)

end

 cam.End()


render.SuppressEngineLighting(false)
render.SetColorModulation(1,1,1)
render.SetBlend(1)




for k,v in pairs(entities)do
 v:Remove()
end





 local jpegdata=render.Capture({
format="jpeg",
x=0,
y=0,
w=512,
h=512,
quality=95
})




duplicator.FigureOutRequiredAddons(Dupe)




local DupeJSON=util.TableToJSON(Dupe)
if!isstring(DupeJSON)then
 MsgN("There was an error converting the dupe to a json string")
end

 DupeJSON=util.Compress(DupeJSON)




if engine.WriteDupe(DupeJSON,jpegdata)then


 hook.Run("DupeSaveUnavailable")
hook.Run("DupeSaved")

MsgN("Saved!")

spawnmenu.SwitchCreationTab("#spawnmenu.category.dupes")

end

end)
