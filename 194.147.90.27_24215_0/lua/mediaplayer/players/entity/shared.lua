-- oink.industries
-- lua source: lua/mediaplayer/players/entity/shared.lua
















include "sh_meta.lua"

DEFINE_BASECLASS("mp_base")





local MEDIAPLAYER=MEDIAPLAYER
MEDIAPLAYER.Name="entity"

function MEDIAPLAYER:IsValid()
if!BaseClass.IsValid(self)then
 return false
 end

 local ent=self.Entity

 if ent then
 return IsValid(ent)
end



 return true
end

function MEDIAPLAYER:Init(...)
BaseClass.Init(self,...)





end

function MEDIAPLAYER:SetEntity(ent)
self.Entity=ent







 do

 hook.Add("HUDPaint",self,self.DrawFullscreen)
hook.Add("PostDrawOpaqueRenderables",self,self.Draw)
end
end

function MEDIAPLAYER:GetEntity()

if CLIENT&&self._EntIndex then
 local ent=Entity(self._EntIndex)

if IsValid(ent)&&ent~=NULL then
 ent:InstallMediaPlayer(self)
self._EntIndex=nil
 else
 return nil
 end
 end

 return self.Entity
end

function MEDIAPLAYER:GetPos()
return IsValid(self.Entity)&&self.Entity:GetPos()||Vector(0,0,0)
end

function MEDIAPLAYER:Think()
BaseClass.Think(self)

local ent=self:GetEntity()

if IsValid(ent)then

 if ent._mp~=self then
 self:Remove()
end




 end
end

function MEDIAPLAYER:Remove()

do
 hook.Remove("HUDPaint",self)
hook.Remove("PostDrawOpaqueRenderables",self)
end


 if self.Entity then
 self.Entity._mp=nil
 end

 BaseClass.Remove(self)
end
