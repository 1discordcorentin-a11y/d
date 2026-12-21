-- oink.industries
-- lua source: addons/gmod_anticrash/lua/autorun/client/cl_anticrash.lua
net.Receive("anticrash_crashmsg",function()
notification.AddLegacy(net.ReadBool()&&"Заморозка всех энтити!"||"Выборочная заморозка энтити!",NOTIFY_GENERIC,5)

if net.BytesLeft()>0 then
 local ply=net.ReadPlayer()

if IsValid(ply)then
 if net.ReadBool()then
 chat.AddText(Color(255,0,0),"У ",ply," ",tostring(net.ReadUInt(MAX_EDICT_BITS))," проникающих физических обьекта!")
else
 chat.AddText(Color(255,0,0),"Энтити ",ply," вероятно вызывают физические лаги!")
end
 end
 end
end)
