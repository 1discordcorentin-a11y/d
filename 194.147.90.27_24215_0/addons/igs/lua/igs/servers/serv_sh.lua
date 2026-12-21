-- oink.industries
-- lua source: addons/igs/lua/igs/servers/serv_sh.lua
IGS.SERVERS=setmetatable({
ID=function()return IGS.SERVERS.CURRENT end,
Name=function()return IGS.SERVERS.MAP[IGS.SERVERS.CURRENT]end,


Broadcast=function()

IGS.nw.SetGlobal("igs_servers",true)
end,

MAP={},



TOTAL=0,
ENABLED=0,
},{
__call=function(self,id)
return IGS.SERVERS.MAP[id]
end
})


IGS.nw.Register("igs_servers")
:Write(function()
net.WriteUInt(IGS.SERVERS.CURRENT,16)
net.WriteUInt(IGS.SERVERS.TOTAL,8)
net.WriteUInt(IGS.SERVERS.ENABLED,8)

for id,name in pairs(IGS.SERVERS.MAP)do
 net.WriteUInt(id,16)
net.WriteString(name)
end
 end)
:Read(function()
IGS.SERVERS.CURRENT=net.ReadUInt(16)
IGS.SERVERS.TOTAL=net.ReadUInt(8)
IGS.SERVERS.ENABLED=net.ReadUInt(8)

for i=1,IGS.SERVERS.TOTAL do
 IGS.SERVERS.MAP[net.ReadUInt(16)]=net.ReadString()
end

 return IGS.SERVERS
 end)
:SetGlobal():SetHook("IGS.ServersLoaded")
