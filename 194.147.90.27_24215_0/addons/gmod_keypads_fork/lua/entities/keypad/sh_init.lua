-- oink.industries
-- lua source: addons/gmod_keypads_fork/lua/entities/keypad/sh_init.lua
ENT.Base=WireLib&&"base_wire_entity"||"base_gmodentity"
ENT.Type="anim"

ENT.Model=Model("models/props_lab/keypad.mdl")
ENT.Scale=0.02
ENT.Value=""

ENT.Status_None=0
ENT.Status_Granted=1
ENT.Status_Denied=2

ENT.Command_Enter=0
ENT.Command_Accept=1
ENT.Command_Abort=2

ENT.IsKeypad=true

AccessorFunc(ENT,"m_Password","Password",FORCE_STRING)

function ENT:Initialize()
self:SetModel(self.Model)

do
 self.Mins=self:OBBMins()
self.Maxs=self:OBBMaxs()

self.Width2D,self.Height2D=(self.Maxs.y - self.Mins.y)/ self.Scale,(self.Maxs.z - self.Mins.z)/ self.Scale
 end














































end

function ENT:SetupDataTables()
self:NetworkVar("String",0,"Text")

self:NetworkVar("Int",0,"Status")

self:NetworkVar("Bool",0,"Secure")
end

scripted_ents.Alias("keypad_wire","keypad")
