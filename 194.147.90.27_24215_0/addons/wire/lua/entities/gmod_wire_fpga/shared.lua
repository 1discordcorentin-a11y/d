-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_fpga/shared.lua
DEFINE_BASECLASS("base_wire_entity")

ENT.PrintName="Wire FPGA"
ENT.Author=""
ENT.Contact=""
ENT.Purpose=""
ENT.Instructions=""

ENT.WireDebugName="FPGA"

CreateConVar("wire_fpga_quota_avg","2000",{FCVAR_REPLICATED})
CreateConVar("wire_fpga_quota_spike","-1",{FCVAR_REPLICATED})






FPGADefaultValueForType={
NORMAL=0,
VECTOR2=nil,
VECTOR=Vector(0,0,0),
VECTOR4=nil,
ANGLE=Angle(0,0,0),
STRING="",
ARRAY={},
ENTITY=NULL,
RANGER=nil,
WIRELINK=nil
}

FPGATypeEnum={
NORMAL=1,
VECTOR2=2,
VECTOR=3,
VECTOR4=4,
ANGLE=5,
STRING=6,
ARRAY=7,
ENTITY=8,
RANGER=9,
WIRELINK=10,
}

FPGATypeEnumLookup={
"NORMAL",
"VECTOR2",
"VECTOR",
"VECTOR4",
"ANGLE",
"STRING",
"ARRAY",
"ENTITY",
"RANGER",
"WIRELINK",
}

FPGANodeSize=5








 do
 function FPGASendOptionsToServer(options)
net.Start("wire_fpga_options")
net.WriteString(options)
net.SendToServer()
end


 net.Receive("wire_fpga_options",function(len)
local options=FPGAGetOptions()

FPGASendOptionsToServer(options)
end)
end
