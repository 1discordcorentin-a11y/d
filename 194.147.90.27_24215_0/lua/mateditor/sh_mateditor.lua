-- oink.industries
-- lua source: lua/mateditor/sh_mateditor.lua







local enabledVar=CreateConVar("advmat_sv_overridefootsteps","1",{FCVAR_ARCHIVE},"Enables/disables the advmat clientside footstep sound system.")
SetGlobal2Bool("advmat_sv_overridefootsteps",enabledVar:GetBool())
cvars.AddChangeCallback("advmat_sv_overridefootsteps",function(_,_,new)
SetGlobal2Bool("advmat_sv_overridefootsteps",tobool(new))
end,"advmat_cachebool")

local IsValid=IsValid

advMat_Table.DetailTranslations={
concrete="detail/noise_detail_01",
plaster="detail/plaster_detail_01",
metal="detail/metal_detail_01",
wood="detail/wood_detail_01",
rock="detail/rock_detail_01",
}


advMat_Table.stored=advMat_Table.stored||{}

function advMat_Table:ResetAdvMaterial(ent)
if ent.MaterialData then
 ent.MaterialData=nil
 end






 ent:SetMaterial("")
end


local alphaTypes={
[1]="$alphatest",
[2]="$vertexalpha",
[3]="$translucent"
}

function advMat_Table:ValidateAdvmatData(data)
local useNoise=data.UseNoise
 if isbool(useNoise)then
 if useNoise then
 useNoise=1
 else
 useNoise=0
 end
 end

 local noiseSetting=data.NoiseSetting
 local oldTexture=data.NoiseTexture
 if oldTexture then
 for setting,translation in pairs(advMat_Table.DetailTranslations)do
 if translation==oldTexture then
 noiseSetting=setting
 break
 end
 end
 end

 local dataValid={
texture=data.texture:lower()||"",
ScaleX=data.ScaleX||1,
ScaleY=data.ScaleY||1,
OffsetX=data.OffsetX||0,
OffsetY=data.OffsetY||0,
ROffset=data.ROffset||data.Rotate||0,
UseBump=data.UseBump||1,
UseNoise=useNoise||0,
NoiseSetting=noiseSetting||"",
StepOverride=data.StepOverride||"auto",
NoiseScaleX=data.NoiseScaleX||1,
NoiseScaleY=data.NoiseScaleY||1,
NoiseOffsetX=data.NoiseOffsetX||0,
NoiseOffsetY=data.NoiseOffsetY||0,
NoiseROffset=data.NoiseROffset||0,
AlphaType=math.Clamp(math.floor(tonumber(data.AlphaType)||0),0,#alphaTypes),
}
return dataValid

end

function advMat_Table:GetMaterialPathId(data)
local dataValid=self:ValidateAdvmatData(data)

local texture=string.Trim(dataValid.texture)
local uid=texture .. "+".. dataValid.ScaleX .. "+".. dataValid.ScaleY .. "+".. dataValid.OffsetX .. "+".. dataValid.OffsetY .. "+".. dataValid.ROffset .. "+".. dataValid.AlphaType

 if dataValid.UseNoise>0 then
 uid=uid .. "+".. dataValid.NoiseSetting .. "+".. dataValid.NoiseScaleX .. "+".. dataValid.NoiseScaleY .. "+".. dataValid.NoiseOffsetX .. "+".. dataValid.NoiseOffsetY .. "+".. dataValid.NoiseROffset
 end

 if dataValid.UseBump>0 then
 uid=uid .. "+".. dataValid.UseBump
 end

 uid=uid:gsub("%.","-")

return uid,dataValid
end

function advMat_Table:GetStored()
return self.stored
end

function advMat_Table:Set(ent,texture,data)
if!IsValid(ent)then return end
 data.texture=texture


















 do

 self:ResetAdvMaterial(ent)

data=data||{}

if data.texture==nil||data.texture==""then
 return
 end

 local uid,dataV=self:GetMaterialPathId(data)

if!self.stored[uid]then
 local tempMat=Material(dataV.texture)

local matTable={
["$basetexture"]=tempMat:GetName(),
["$vertexcolor"]=1
}

local iTexture=tempMat:GetTexture("$basetexture")
if!iTexture then return end

 if dataV.AlphaType>0 then
 matTable[alphaTypes[dataV.AlphaType]]=1
 end

 if dataV.UseNoise>0&&advMat_Table.DetailTranslations[dataV.NoiseSetting]then
 matTable["$detail"]=advMat_Table.DetailTranslations[dataV.NoiseSetting]
end

 local matrix=Matrix()
matrix:Scale(Vector(1/ dataV.ScaleX,1/ dataV.ScaleY,1))
matrix:Translate(Vector(dataV.OffsetX,dataV.OffsetY,0))
matrix:Rotate(Angle(0,dataV.ROffset,0))

local noiseMatrix=Matrix()
noiseMatrix:Scale(Vector(1/ dataV.NoiseScaleX,1/ dataV.NoiseScaleY,1))
noiseMatrix:Translate(Vector(dataV.NoiseOffsetX,dataV.NoiseOffsetY,0))
noiseMatrix:Rotate(Angle(0,dataV.NoiseROffset,0))

self.stored[uid]=CreateMaterial(uid,"VertexLitGeneric",matTable)
self.stored[uid]:SetTexture("$basetexture",iTexture)
self.stored[uid]:SetMatrix("$basetexturetransform",matrix)
self.stored[uid]:SetMatrix("$detailtexturetransform",noiseMatrix)

local bumpTex=tempMat:GetTexture("$bumpmap")
if bumpTex&&dataV.UseBump>0 then
 self.stored[uid]:SetTexture("$bumpmap",bumpTex)
self.stored[uid]:SetMatrix("$bumptransform",matrix)
else
 self.stored[uid]:SetUndefined("$bumpmap")
end
 end

 ent.MaterialData=dataV

 ent:SetMaterial("!".. uid)
end
end

local requestQueueBatchSize=50
local bitSize=17
local divisor=100

 do
 local function readDecimal()
return net.ReadInt(bitSize)/ divisor
 end

 net.Receive("AdvMatMaterialize",function()
local ent=net.ReadEntity()
if!IsValid(ent)then return end

 local texture=net.ReadString()
local data={
texture=texture,
AlphaType=net.ReadUInt(3),
NoiseOffsetX=readDecimal(),
NoiseOffsetY=readDecimal(),
NoiseROffset=readDecimal(),
NoiseScaleX=readDecimal(),
NoiseScaleY=readDecimal(),
NoiseSetting=net.ReadString(),
OffsetX=readDecimal(),
OffsetY=readDecimal(),
ROffset=readDecimal(),
ScaleX=readDecimal(),
ScaleY=readDecimal(),
StepOverride=net.ReadString(),
UseBump=net.ReadBool()&&1||0,
UseNoise=net.ReadBool()&&1||0,
}

advMat_Table:Set(ent,texture,data)
end)

net.Receive("AdvMatDematerialize",function()
local ent=net.ReadEntity()
if!IsValid(ent)then return end
 advMat_Table:ResetAdvMaterial(ent)
end)

local requestQueue={}

local function sendRequestQueue()
net.Start("AdvMatSync")
for _,netEnt in ipairs(requestQueue)do
 net.WriteBit(true)
net.WriteEntity(netEnt)
end
 net.SendToServer()

requestQueue={}
end

 hook.Add("EntityNetworkedVarChanged","AdvMatSync",function(ent,name,old,new)
if name~="AdvMaterialCRC"then return end
 if old==new then return end

 table.insert(requestQueue,ent)

if#requestQueue>=requestQueueBatchSize then
 sendRequestQueue()
return
 end

 timer.Create("AdvMatSyncTimer",0.05,1,sendRequestQueue)
end)
































































































end

duplicator.RegisterEntityModifier("MaterialData",function(_,entity,data)
advMat_Table:Set(entity,data.texture,data)
end)
