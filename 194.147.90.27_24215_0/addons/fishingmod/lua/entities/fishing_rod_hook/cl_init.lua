-- oink.industries
-- lua source: addons/fishingmod/lua/entities/fishing_rod_hook/cl_init.lua
language.Add("fishing_rod_hook","Hook")

include("shared.lua")

function ENT:Initialize()
self:SetModelScale(0.3,0)
end

function ENT:Draw()
self:DrawModel()
end

function ENT:GetHookedEntity()
return IsValid(self.dt.hooked)&&self.dt.hooked||false
end
