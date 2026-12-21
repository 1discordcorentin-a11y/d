-- oink.industries
-- lua source: addons/primitive/lua/primitive/entities/physics.lua

do
 local class={}

function class:PrimitiveGetConstruct()
return self:PrimitiveGetConstructSimple("ladder")
end


 function class:PrimitiveSetupDataTables()
local category="ladder"

self:PrimitiveVar("PrimSOPT","Int",{category=category,title="options",panel="bitfield",lbl={"solid","rail_enabled"}},true)

self:PrimitiveVar("PrimSCOUNT","Int",{category=category,title="step count",panel="int",min=1,max=32},true)
self:PrimitiveVar("PrimSHEIGHT","Float",{category=category,title="step height",panel="float",min=1,max=50},true)
self:PrimitiveVar("PrimRDIM","Vector",{category=category,title="rung size",panel="vector",min=Vector(MinSize,MinSize,MinSize),max=Vector(1000,1000,50)},true)

self:PrimitiveVar("PrimXDIM","Vector",{category=category,title="rail size",panel="vector",min=Vector(MinSize,MinSize,0),max=Vector(1000,1000,50)},true)

end


 function class:PrimitiveOnSetup(initial,args)




self:SetPrimSOPT(bit.bor(2))

self:SetPrimSCOUNT(16)
self:SetPrimSHEIGHT(12)
self:SetPrimRDIM(Vector(1.5,24,1))
self:SetPrimXDIM(Vector(3,2,12))

local physics,uv=unpack(args)

if physics~=nil then self:SetPrimMESHPHYS(tobool(physics))end
 if tonumber(uv)then self:SetPrimMESHUV(tonumber(uv))end
 end


 local spawnlist
 do
 spawnlist={
{category="physics",entity="primitive_ladder",title="ladder",command="1 48"},
}

local callbacks={
EDITOR_OPEN=function(self,editor,name,val)
for k,cat in pairs(editor.categories)do
 if k=="debug"||k=="mesh"||k=="model"then cat:ExpandRecurse(false)else cat:ExpandRecurse(true)end
 end
 end,
}

function class:EditorCallback(editor,name,val)
if callbacks[name]then callbacks[name](self,editor,name,val)end
 end
 end

 Primitive.funcs.registerClass("ladder",class,spawnlist)
end


do
 local class={}

function class:PrimitiveGetConstruct()
return self:PrimitiveGetConstructSimple("staircase")
end


 function class:PrimitiveSetupDataTables()
local category="staircase"

self:PrimitiveVar("PrimSOPT","Int",{category=category,title="options",panel="bitfield",lbl={"solid"}},true)
self:PrimitiveVar("PrimSCOUNT","Int",{category=category,title="step count",panel="int",min=1,max=32},true)
self:PrimitiveVar("PrimSWIDTH","Float",{category=category,title="step width",panel="float",min=1,max=1000},true)
self:PrimitiveVar("PrimSRISE","Float",{category=category,title="rise",panel="float",min=1,max=50},true)
self:PrimitiveVar("PrimSRUN","Float",{category=category,title="run",panel="float",min=1,max=50},true)
end


 function class:PrimitiveOnSetup(initial,args)




self:SetPrimSOPT(1)
self:SetPrimSCOUNT(16)
self:SetPrimSRISE(7)
self:SetPrimSRUN(11)
self:SetPrimSWIDTH(48)

local physics,uv=unpack(args)

if physics~=nil then self:SetPrimMESHPHYS(tobool(physics))end
 if tonumber(uv)then self:SetPrimMESHUV(tonumber(uv))end
 end


 local spawnlist
 do
 spawnlist={
{category="physics",entity="primitive_staircase",title="staircase",command="1 48"},
}

local callbacks={
EDITOR_OPEN=function(self,editor,name,val)
for k,cat in pairs(editor.categories)do
 if k=="debug"||k=="mesh"||k=="model"then cat:ExpandRecurse(false)else cat:ExpandRecurse(true)end
 end
 end,
}

function class:EditorCallback(editor,name,val)
if callbacks[name]then callbacks[name](self,editor,name,val)end
 end
 end

 Primitive.funcs.registerClass("staircase",class,spawnlist)
end


do
 local class={}

function class:PrimitiveGetConstruct()
return self:PrimitiveGetConstructSimple("rail_slider")
end


 function class:PrimitiveSetupDataTables()
self:PrimitiveVar("PrimBASE","Bool",{category="base",title="enabled",panel="bool"},true)
self:PrimitiveVar("PrimBPOS","Vector",{category="base",title="offset",panel="vector",min=Vector(-500,-500,-500),max=Vector(500,500,500)},true)
self:PrimitiveVar("PrimBDIM","Vector",{category="base",title="size",panel="vector",min=Vector(MinSize,MinSize,MinSize),max=Vector(100,100,100)},true)

local types={wedge="slider_wedge",spike="slider_spike",cube="slider_cube",blade="slider_blade"}
self:PrimitiveVar("PrimCTYPE","String",{category="contact point",title="type",panel="combo",values=types},true)

local options={"front left","front right","rear left","rear right","double"}
self:PrimitiveVar("PrimCENUMS","Int",{category="contact point",title="options",panel="bitfield",lbl=options},true)
self:PrimitiveVar("PrimCGAP","Float",{category="contact point",title="gap",panel="float",min=0,max=100},true)
self:PrimitiveVar("PrimCPOS","Vector",{category="contact point",title="offset",panel="vector",min=Vector(0,0,0),max=Vector(500,500,500)},true)
self:PrimitiveVar("PrimCROT","Angle",{category="contact point",title="rotate",panel="angle"},true)
self:PrimitiveVar("PrimCDIM","Vector",{category="contact point",title="size",panel="vector",min=Vector(MinSize,MinSize,MinSize),max=Vector(100,100,100)},true)

local types={wedge="slider_wedge",spike="slider_spike",cube="slider_cube",blade="slider_blade"}
self:PrimitiveVar("PrimFTYPE","String",{category="flange",title="type",panel="combo",values=types},true)

local options={"front left","front right","rear left","rear right"}
self:PrimitiveVar("PrimFENUMS","Int",{category="flange",title="options",panel="bitfield",lbl=options},true)
self:PrimitiveVar("PrimFGAP","Float",{category="flange",title="width",panel="float",min=0,max=100},true)
end


 function class:PrimitiveOnSetup(initial,args)





self:SetPrimBASE(true)
self:SetPrimBDIM(Vector(24,24,1))

self:SetPrimCTYPE("slider_spike")
self:SetPrimFTYPE("slider_spike")

self:SetPrimCENUMS(bit.bor(1,1,2,4,8))
self:SetPrimFENUMS(bit.bor(1,1,2,4,8))

self:SetPrimBPOS(Vector(0,0,16))
self:SetPrimCPOS(Vector(24,38,0))
self:SetPrimCDIM(Vector(24,1,8))

self:SetPrimCGAP(14)
self:SetPrimFGAP(14)

self:SetPrimMESHPHYS(true)
end


 local spawnlist
 do
 class.baseMaterial=Material("phoenix_storms/iron_rails")

spawnlist={
{category="physics",entity="primitive_rail_slider",title="rail_slider",command=""},
}

local callbacks={
EDITOR_OPEN=function(self,editor,name,val)
for k,cat in pairs(editor.categories)do
 if k=="debug"||k=="mesh"||k=="model"then cat:ExpandRecurse(false)else cat:ExpandRecurse(true)end
 end
 end,

PrimBASE=function(self,editor,name,val)
editor:HideRow("PrimBPOS",tobool(val))
editor:HideRow("PrimBDIM",tobool(val))
end,

PrimCENUMS=function(self,editor,name,val)
local enabled=bit.band(val,bit.bor(1,1,2,4,8))~=0
 local double=bit.band(val,16)==16

 editor:HideRow("PrimCGAP",enabled&&double)
editor:HideRow("PrimCPOS",enabled)
editor:HideRow("PrimCROT",enabled)
editor:HideRow("PrimCDIM",enabled)

editor:HideRow("PrimFGAP",!double)

if editor.m_bInitialzied then
 editor:ScrollToChild(editor.categories["contact point"])
end
 end,

PrimFENUMS=function(self,editor,name,val)
local enabled=bit.band(val,bit.bor(1,1,2,4,8))~=0

 if editor.m_bInitialzied then
 editor:ScrollToChild(editor.categories.flange)
end
 end,
}

function class:EditorCallback(editor,name,val)
if callbacks[name]then callbacks[name](self,editor,name,val)end
 end
 end

 Primitive.funcs.registerClass("rail_slider",class,spawnlist)
end
