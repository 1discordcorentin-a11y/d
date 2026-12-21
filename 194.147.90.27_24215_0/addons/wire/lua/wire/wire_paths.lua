-- oink.industries
-- lua source: addons/wire/lua/wire/wire_paths.lua










if!WireLib then return end

 do
 net.Receive("WireLib.Paths.TransmitPath",function(length)
local path={
Path={}
}
path.Entity=net.ReadEntity()
if!path.Entity:IsValid()then return end
 path.Name=net.ReadString()
path.Width=net.ReadFloat()
if path.Width<=0 then
 if path.Entity.WirePaths then
 path.Entity.WirePaths[path.Name]=nil
 end
 return
 end
 path.StartPos=net.ReadVector()
path.Material=net.ReadString()
path.Color=net.ReadColor()

local num_points=net.ReadUInt(16)
for i=1,num_points do
 path.Path[i]={Entity=net.ReadEntity(),Pos=net.ReadVector()}
end

 if path.Entity.WirePaths==nil then path.Entity.WirePaths={}end
 path.Entity.WirePaths[path.Name]=path

 end)
return
end
