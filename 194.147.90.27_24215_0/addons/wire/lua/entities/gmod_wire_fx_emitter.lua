-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_fx_emitter.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire FX Emitter"
ENT.WireDebugName="FX Emitter"

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"On")
self:NetworkVar("Int",0,"Effect")
self:NetworkVar("Float",0,"Delay")
self:NetworkVar("Vector",0,"FXDir")
end

function ENT:GetFXPos()
return self:GetPos()
end



ENT.Effects={}
ENT.fxcount=0
local fx_emitter=ENT

ComboBox_Wire_FX_Emitter_Options={}

function AddFXEmitterEffect(name,func,nicename)
fx_emitter.fxcount=fx_emitter.fxcount+1

 ComboBox_Wire_FX_Emitter_Options[name]=fx_emitter.fxcount
 do
 fx_emitter.Effects[fx_emitter.fxcount]=func
 language.Add("wire_fx_emitter_"..name,nicename)
end
end


include("wire/fx_emitter_default.lua")


do
 ENT.Delay=0.05

 function ENT:Draw()

local ply=LocalPlayer()
local wep=ply:GetActiveWeapon()
if wep:IsValid()then
 local weapon_name=wep:GetClass()
if weapon_name=="gmod_camera"then return end
 end

 BaseClass.Draw(self)
end

 function ENT:Think()
if!self:GetOn()then return end

 if self.Delay>CurTime()then return end
 self.Delay=CurTime()+self:GetDelay()

local Effect=self:GetEffect()


if!self.Effects[ Effect]then if self.Effects[1]then Effect=1 else return end end

 local Angle=self:GetAngles()

local FXDir=self:GetFXDir()
if FXDir&&!FXDir:IsZero()then Angle=FXDir:Angle()else self:GetUp():Angle()end

 local FXPos=self:GetFXPos()
if!FXPos||FXDir:IsZero()then FXPos=self:GetPos()+Angle:Forward()*12 end

 local b,e=pcall(self.Effects[Effect],FXPos,Angle)

if!b then

 Print(self.Effects)
Print(FXPos)
Print(Angle)
Msg("Error in Emitter "..tostring(Effect).."\n -> "..tostring(e).."\n")


self.Effects[ Effect]=nil
 end
 end

 return
end
