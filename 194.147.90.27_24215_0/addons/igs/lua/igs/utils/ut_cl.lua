-- oink.industries
-- lua source: addons/igs/lua/igs/utils/ut_cl.lua


function IGS.ServerName(iID)
local serv_name=iID==0&&"Откл."||IGS.SERVERS(iID)
serv_name=serv_name||"Глоб."


return serv_name
end


function IGS.ProcessActivate(dbID,cb)
IGS.Activate(dbID,function(ok,iPurchID,sMsg_)
sMsg_=sMsg_||"Предмет активирован. Спасибо вам!"
IGS.ShowNotify(sMsg_,ok&&"Успешная активация"||"Ошибка активации")

if cb then
 cb(ok,iPurchID,sMsg_)
end
 end)
end

net.Receive("IGS.Notify",function()
chat.AddText(Color(255,122,0),"[CB]",Color(250,30,90)," > ",color_white,net.ReadString())
end)
