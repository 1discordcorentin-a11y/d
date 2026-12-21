-- oink.industries
-- lua source: addons/gmod-hl2-tools/lua/entities/prop_door_dynamic.lua

AddCSLuaFile()

ENT.Base="base_entity"
ENT.Type="anim"

ENT.AutomaticFrameAdvance=true

function ENT:Initialize()

do return end















end

function ENT:SetupDataTables()

self:NetworkVar("Bool",0,"Opened")
self:NetworkVar("Bool",1,"Locked")






end

function ENT:SetCloseDelay(num)

self.CloseDelay=tonumber(num)

end

function ENT:OnDuplicated(table)


if self:GetOpened()then
 self:SetOpened(false)
local locked=self:GetLocked()
self:SetLocked(false)
self:Open()
self:SetLocked(locked)
end

end

function ENT:PlayAnimation(str)

self:ResetSequence(self:LookupSequence(str))

end

function ENT:Open()

if self.NextToggle>CurTime()||self:GetLocked()||self:GetOpened()==true then return end

 self:PlayAnimation("Open")

local model=self:GetModel():lower()
if model=="models/props_mining/elevator01_cagedoor.mdl"then
 self:EmitSound("ambient/levels/outland/ol04elevatorgate_up.wav")
end
 if model=="models/props_mining/techgate01.mdl"||model=="models/props_mining/techgate01_outland03.mdl"then
 self:EmitSound("ambient/levels/outland/ol03_slidingoverhead_open.wav")
end
 if model=="models/props_lab/elevatordoor.mdl"then
 self:EmitSound("plats/hall_elev_door.wav")
end
 if model=="models/props/portal_door_combined.mdl"then
 self:EmitSound("plats/door_round_blue_unlock_01.wav")
timer.Simple(SoundDuration("plats/door_round_blue_unlock_01.wav")- 0.3,function()
if!IsValid(self)then return end
 self:EmitSound("plats/door_round_blue_open_01.wav")
end)
end
 if model=="models/combine_gate_vehicle.mdl"then
 self:EmitSound("Doors.CombineGate_citizen_move1")
self:EmitSound("plats/hall_elev_door.wav")
timer.Simple(self:SequenceDuration()- 0.7,function()
if!IsValid(self)then return end
 self:StopSound("Doors.CombineGate_citizen_move1")
self:EmitSound("Doors.CombineGate_citizen_stop2")
end)
end

 self.NextToggle=CurTime()+self:SequenceDuration()
self:SetOpened(true)

if self.CloseDelay<0 then return end
 timer.Create("rb655_door_autoclose_".. self:EntIndex(),self:SequenceDuration()+self.CloseDelay,1,function()if IsValid(self)then self:Close()end end)

end

function ENT:Close()

if self.NextToggle>CurTime()||self:GetLocked()||self:GetOpened()==false then return end

 timer.Remove("rb655_door_autoclose_".. self:EntIndex())

self:PlayAnimation("close")

local model=self:GetModel():lower()
if model=="models/props_mining/elevator01_cagedoor.mdl"then
 self:EmitSound("ambient/levels/outland/ol01a_gate_open.wav")
end
 if model=="models/props_mining/techgate01.mdl"||model=="models/props_mining/techgate01_outland03.mdl"then
 self:EmitSound("ambient/levels/outland/ol03_slidingoverhead_open.wav")
end
 if model=="models/props_lab/elevatordoor.mdl"then
 self:EmitSound("plats/elevator_stop1.wav")
end
 if model=="models/props/portal_door_combined.mdl"then
 self:EmitSound("plats/door_round_blue_close_01.wav")
timer.Simple(SoundDuration("plats/door_round_blue_close_01.wav")- 0.3,function()
if!IsValid(self)then return end
 self:EmitSound("plats/door_round_blue_lock_01.wav")
end)
end
 if model=="models/combine_gate_vehicle.mdl"then
 self:EmitSound("Doors.CombineGate_citizen_move1")
self:EmitSound("plats/hall_elev_door.wav")
timer.Simple(self:SequenceDuration()- 0.7,function()
if!IsValid(self)then return end
 self:StopSound("Doors.CombineGate_citizen_move1")
self:EmitSound("Doors.CombineGate_citizen_stop2")
end)
end

 self.NextToggle=CurTime()+self:SequenceDuration()
self:SetOpened(false)

end

function ENT:OnRemove()








end

function ENT:AcceptInput(name,activator,caller,data)

name=string.lower(name)

if name=="open"&&self.NextToggle<CurTime()&&!self:GetLocked()&&self:GetOpened()==false then
 self:Open()
elseif name=="close"&&self.NextToggle<CurTime()&&!self:GetLocked()&&self:GetOpened()==true then
 self:Close()
elseif name=="lock"then
 self:SetLocked(true)
elseif name=="unlock"then
 self:SetLocked(false)
end

end

function ENT:Think()








end

function ENT:Draw(flags)

self:DrawModel(flags)

end

function ENT:DrawTranslucent(flags)

self:Draw(flags)

end
