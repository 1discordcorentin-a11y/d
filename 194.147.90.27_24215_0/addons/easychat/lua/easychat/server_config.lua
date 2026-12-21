-- oink.industries
-- lua source: addons/easychat/lua/easychat/server_config.lua
local TAG="EasyChat"
local NET_SEND_CONFIG="EASY_CHAT_SEND_SERVER_CONFIG"
local NET_WRITE_USER_GROUP="EASY_CHAT_SERVER_CONFIG_WRITE_USER_GROUP"
local NET_DEL_USER_GROUP="EASY_CHAT_SERVER_CONFIG_DEL_USER_GROUP"
local NET_WRITE_TAB="EASY_CHAT_SERVER_CONFIG_WRITE_TAB"
local NET_WRITE_PLY_TITLE="EASY_CHAT_SERVER_CONFIG_WRITE_PLY_TITLE"
local NET_DEL_PLY_TITLE="EASY_CHAT_SERVER_CONFIG_DEL_PLY_TITLE"
local NET_WRITE_SETTING_OVERRIDE="EASY_CHAT_SERVER_SETTING_WRITE_OVERRIDE"
local NET_WRITE_TAGS_IN_NAMES="EASY_CHAT_TAGS_IN_NAMES"
local NET_WRITE_TAGS_IN_MESSAGES="EASY_CHAT_TAGS_IN_MESSAGES"
local NET_WRITE_PLY_NAME="EASY_CHAT_WRITE_PLY_NAME"
local NET_MODULE_IGNORE_LIST="EASY_CHAT_MODULE_IGNORE_LIST"

local default_config={
OverrideClientSettings=true,
AllowTagsInNames=true,
AllowTagsInMessages=true,
UserGroups={},
Titles={},
Tabs={}
}







































































































































































































































do
 local ADMIN_WARN="Вам нужно быть админом для этого"
local SUPERADMIN_WARN="Вам нужно быть суперадмином для этого"

local config=default_config
 config.ModuleIgnoreList={}
EasyChat.Config=config

 hook.Add("InitPostEntity",TAG,function()
net.Start(NET_SEND_CONFIG)
net.SendToServer()
end)

local function process_tabs_config()
local newly_allowed_tabs={}


if EasyChat.GetTab then
 for tab_name,is_allowed in pairs(EasyChat.Config.Tabs)do
 local tab_data=EasyChat.GetTab(tab_name)
if tab_data&&!is_allowed then
 EasyChat.RemoveTab(tab_name)
elseif!tab_data&&is_allowed then
 table.insert(newly_allowed_tabs,tab_name)
end
 end
 end

 if#newly_allowed_tabs>0 then
 local msg=string.format("Вкладки чата (%s) были разблокированы. Перезагрузите чат для доступа к ним.",table.concat(newly_allowed_tabs,", "))
EasyChat.Warn(msg)
end
 end

 net.Receive(NET_SEND_CONFIG,function()
local data_len=net.ReadDouble()
local data=net.ReadData(data_len)
if#data<data_len then
 EasyChat.Warn("Конфигурация сервера СЛИШКОМ БОЛЬШАЯ, сообщите об этом администратору/владельцу")
return
 end

 local config_data=util.JSONToTable(util.Decompress(data))
if!config_data then return end

 for k,v in pairs(config_data)do
 EasyChat.Config[k]=v
 end

 process_tabs_config()
EasyChat.SafeHookRun("ECServerConfigUpdate",EasyChat.Config)
end)

net.Receive(NET_MODULE_IGNORE_LIST,function()
local paths=net.ReadTable()
EasyChat.Config.ModuleIgnoreList=paths
 EasyChat.SafeHookRun("ECServerConfigUpdate",EasyChat.Config)
end)

function config:WriteUserGroup(user_group,tag,emote_name,emote_size,emote_provider)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 user_group=string.Trim(user_group||"")
tag=string.Trim(tag||"")
emote_name=string.Trim(emote_name||"")
emote_size=tonumber(emote_size)||-1
 emote_provider=string.Trim(emote_provider||"")
if#user_group==0 then return false,"Группа не указана"end

 net.Start(NET_WRITE_USER_GROUP)
net.WriteString(user_group)
net.WriteString(tag)
net.WriteString(emote_name)
net.WriteInt(emote_size,32)
net.WriteString(emote_provider)
net.SendToServer()

return true
 end

 function config:DeleteUserGroup(user_group)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 user_group=string.Trim(user_group||"")
if#user_group==0 then return false,"Группа не указана"end

 net.Start(NET_DEL_USER_GROUP)
net.WriteString(user_group)
net.SendToServer()

return true
 end

 function config:WriteTab(tab_name,allowed)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 tab_name=string.Trim(tab_name||"")
if#tab_name==0 then return false,"Вкладка не указана"end

 net.Start(NET_WRITE_TAB)
net.WriteString(tab_name)
net.WriteBool(allowed)
net.SendToServer()

return true
 end

 function config:WritePlayerTitle(steam_id,title)
if!LocalPlayer():IsAdmin()then return false,ADMIN_WARN end

 steam_id=string.Trim(steam_id||"")
if#steam_id==0 then return false,"Неверный SteamID"end

 title=string.Trim(title||"")
if#title==0 then return false,"Титул не указан"end

 net.Start(NET_WRITE_PLY_TITLE)
net.WriteString(steam_id)
net.WriteString(title)
net.SendToServer()

return true
 end

 function config:DeletePlayerTitle(steam_id)
if!LocalPlayer():IsAdmin()then return false,ADMIN_WARN end

 steam_id=string.Trim(steam_id||"")
if#steam_id==0 then return false,"Неверный SteamID"end

 net.Start(NET_DEL_PLY_TITLE)
net.WriteString(steam_id)
net.SendToServer()

return true
 end

 function config:WriteSettingOverride(should_override)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 net.Start(NET_WRITE_SETTING_OVERRIDE)
net.WriteBool(should_override||false)
net.SendToServer()

return true
 end

 function config:WriteTagsInNames(allow)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 net.Start(NET_WRITE_TAGS_IN_NAMES)
net.WriteBool(allow||false)
net.SendToServer()

return true
 end

 function config:WriteTagsInMessages(allow)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 net.Start(NET_WRITE_TAGS_IN_MESSAGES)
net.WriteBool(allow||false)
net.SendToServer()

return true
 end

 function config:WritePlayerName(ply,name)
if!LocalPlayer():IsAdmin()then return false,ADMIN_WARN end
 if!IsValid(ply)then return false,"Неверный игрок"end
 if#name>32 then return false,"Имя слишком длинное"end

 net.Start(NET_WRITE_PLY_NAME)
net.WriteEntity(ply)
net.WriteString(name)
net.SendToServer()

return true
 end

 function config:WriteModuleIgnoreList(paths)
if!LocalPlayer():IsSuperAdmin()then return false,SUPERADMIN_WARN end

 net.Start(NET_MODULE_IGNORE_LIST)
net.WriteTable(paths)
net.SendToServer()

return true
 end
end
