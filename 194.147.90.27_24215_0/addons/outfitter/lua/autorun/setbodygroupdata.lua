-- oink.industries
-- lua source: addons/outfitter/lua/autorun/setbodygroupdata.lua
local Tag='BodyGroupData'


FindMetaTable"Player".SetBodyGroupData=SERVER&&function(self,n)
n=n>2^32&&2^32||n<0&&0||n
 self:SetSaveValue("SetBodyGroup",n)
end||function(self,n)
n=n>2^32&&2^32||n<0&&0||n
 if self~=LocalPlayer()then return end
 self[Tag]=n
 net.Start(Tag)
net.WriteUInt(n||0,32)
net.SendToServer()
end


FindMetaTable"Player".GetBodyGroupData=function(self)
return self[Tag]
end
