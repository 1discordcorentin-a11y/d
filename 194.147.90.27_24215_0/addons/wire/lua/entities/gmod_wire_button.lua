-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_button.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Button"
ENT.WireDebugName="Button"

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"On")
end

 do
 local halo_ent,halo_blur

 function ENT:Initialize()
self.PosePosition=0.0
 end

 function ENT:Think()
baseclass.Get("gmod_button").UpdateLever(self)
end

 function ENT:Draw(flags)
self:DoNormalDraw(true,false,flags)
if LocalPlayer():GetEyeTrace().Entity==self&&EyePos():DistToSqr(self:GetPos())<512^2&&GetConVarNumber("wire_drawoutline")~=0 then
 if self:GetOn()then
 halo_ent=self
 halo_blur=4+math.sin(CurTime()*20)*2
 else
 self:DrawEntityOutline()
end
 end
 Wire_Render(self)
end

 hook.Add("PreDrawHalos","Wiremod_button_overlay_halos",function()
if halo_ent then
 halo.Add({halo_ent},Color(255,100,100),halo_blur,halo_blur,1,true,true)
halo_ent=nil
 end
 end)

return
end
