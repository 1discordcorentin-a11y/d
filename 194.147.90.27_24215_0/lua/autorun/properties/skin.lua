-- oink.industries
-- lua source: lua/autorun/properties/skin.lua

AddCSLuaFile()

properties.Add("skin",{
MenuLabel="#skin",
Order=601,
MenuIcon="icon16/picture_edit.png",

Filter=function(self,ent,ply)

if!IsValid(ent)then return false end
 if ent:IsPlayer()then return false end
 if!gamemode.Call("CanProperty",ply,"skin",ent)then return false end
 if IsValid(ent.AttachedEntity)then ent=ent.AttachedEntity end
 if!ent:SkinCount()then return false end

 return ent:SkinCount()>1

 end,

MenuOpen=function(self,option,ent,tr)




local submenu=option:AddSubMenu()




local target=IsValid(ent.AttachedEntity)&&ent.AttachedEntity||ent

 local num=target:SkinCount()

for i=0,num - 1 do

 local opt=submenu:AddOption(language.FormatPhrase("skinX",i))
opt:SetRadio(true)
opt:SetChecked(target:GetSkin()==i)
opt:SetIsCheckable(true)
opt.OnChecked=function(s,checked)if checked then self:SetSkin(ent,i)end end

 end

 end,

Action=function(self,ent)



end,

SetSkin=function(self,ent,id)

self:MsgStart()
net.WriteEntity(ent)
net.WriteUInt(id,8)
self:MsgEnd()

end,

Receive=function(self,length,ply)

local ent=net.ReadEntity()
local skinid=net.ReadUInt(8)

if!properties.CanBeTargeted(ent,ply)then return end
 if!self:Filter(ent,ply)then return end

 ent=IsValid(ent.AttachedEntity)&&ent.AttachedEntity||ent
 ent:SetSkin(skinid)

end

})
