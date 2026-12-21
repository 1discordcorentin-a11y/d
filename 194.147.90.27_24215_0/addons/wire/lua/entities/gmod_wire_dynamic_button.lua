-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_dynamic_button.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Dynamic Button"
ENT.WireDebugName="Dynamic Button"

function ENT:SetupDataTables()
self:NetworkVar("Bool",0,"On")
end


 do
 local halo_ent,halo_blur

 function ENT:Draw(flags)
self:DoNormalDraw(true,false,flags)
if LocalPlayer():GetEyeTrace().Entity==self&&EyePos():Distance(self:GetPos())<512 then
 if self:GetOn()then
 halo_ent=self
 halo_blur=4+math.sin(CurTime()*20)*2
 else
 self:DrawEntityOutline()
end
 end
 Wire_Render(self)
end

 hook.Add("PreDrawHalos","Wiremod_dynbutton_overlay_halos",function()
if halo_ent then
 halo.Add({halo_ent},Color(255,100,100),halo_blur,halo_blur,1,true,true)
halo_ent=nil
 end
 end)

return
end
