-- oink.industries
-- lua source: addons/easychat/lua/easychat/networking.lua

local PLY=FindMetaTable("Player")
local TAG="EasyChat"

local NET_BROADCAST_MSG="EASY_CHAT_BROADCAST_MSG"
local NET_SEND_MSG="EASY_CHAT_RECEIVE_MSG"
local NET_ADD_TEXT="EASY_CHAT_ADD_TEXT"
local NET_SYNC_BLOCKED="EASY_CHAT_SYNC_BLOCKED"

local COLOR_PRINT_CHAT_TIME=Color(0,161,255)
local COLOR_PRINT_CHAT_NICK=Color(222,222,255)
local COLOR_PRINT_CHAT_MSG=Color(255,255,255)

local native=true
function EasyChat.IsCallingNativeHooks()
return native
end























































































































































































































































































 do
 local BLOCKED_PLAYERS_PATH="easychat/blocked_players.json"
local BLOCKED_STRINGS_PATH="easychat/BLOCKED_STRINGS.json"


local EC_TRANSLATE_INC_MSG=CreateConVar("easychat_translate_inc_msg","0",FCVAR_ARCHIVE,"Translates incoming chat messages")
local EC_TRANSLATE_INC_SRC_LANG=CreateConVar("easychat_translate_inc_source_lang","auto",FCVAR_ARCHIVE,"Language used in incoming chat messages")
local EC_TRANSLATE_INC_TARGET_LANG=CreateConVar("easychat_translate_inc_target_lang","en",FCVAR_ARCHIVE,"Language to translate incoming chat messages to")
local EC_TRANSLATE_OUT_MSG=CreateConVar("easychat_translate_out_msg","0",FCVAR_ARCHIVE,"Translates your chat messages")
local EC_TRANSLATE_OUT_SRC_LANG=CreateConVar("easychat_translate_out_source_lang","auto",FCVAR_ARCHIVE,"Language used in your chat messages")
local EC_TRANSLATE_OUT_TARGET_LANG=CreateConVar("easychat_translate_out_target_lang","en",FCVAR_ARCHIVE,"Language to translate your chat messages to")

local function user_id_to_ply(user_id)
for _,ply in player.Iterator()do
 if ply:UserID()==user_id then
 return ply
 end
 end

 return false
 end

 local BLOCKED_STRINGS=file.Read(BLOCKED_STRINGS_PATH,"DATA")||""
EasyChat.BlockedStrings=util.JSONToTable(BLOCKED_STRINGS)||{}

function EasyChat.BlockString(word,is_pattern)
table.insert(EasyChat.BlockedStrings,{
Content=word,
IsPattern=is_pattern||false
})

file.Write(BLOCKED_STRINGS_PATH,util.TableToJSON(EasyChat.BlockedStrings))
end

 function EasyChat.UnblockString(id)
table.remove(EasyChat.BlockedStrings,id)
file.Write(BLOCKED_STRINGS_PATH,util.TableToJSON(EasyChat.BlockedStrings))
end



 local racial_slur_testers=string.Split(util.Base64Decode("bmlnZ2VyCmhvbW8KYmliYQpwaWNoa3UKbmVncgpsZXNiYQpwZApqaWQKz4DOv8+Nz4PPhM63CmphcMOzCmNoZWNjCuyVoOyekAptYXJpY2EKY2lwCmZ1ZmEKbXVpc3QKZmF4YQpvw6cK0LPQtdC5CsSRxKk="),"\n")
local is_steam_filtering_chat=nil

 function EasyChat.IsSteamFilteringChat()
if is_steam_filtering_chat~=nil then return is_steam_filtering_chat end



 for filter_mode=TEXT_FILTER_UNKNOWN,TEXT_FILTER_NAME do
 for _,racial_slur_test in pairs(racial_slur_testers)do
 local filtered=util.FilterText(racial_slur_test,filter_mode)

if filtered~=racial_slur_test then
 is_steam_filtering_chat=true

 return true
 end
 end
 end

 is_steam_filtering_chat=false

 return false
 end

 local broken_filtering=nil

 function EasyChat.IsFilteringBroken()

if broken_filtering~=nil then return broken_filtering end
 local broken="\xe2\x96\x88"
local broken_result=util.FilterText(broken,TEXT_FILTER_UNKNOWN)
broken_filtering=broken~=broken_result

 return broken_filtering
 end

 function EasyChat.FilterString(str)
local original_str=str
 local base_str=ec_markup.GetText(str)
if EasyChat.IsFilteringBroken()&&EasyChat.IsSteamFilteringChat()then




 str=util.FilterText(base_str)
end

 for _,blocked_str in ipairs(EasyChat.BlockedStrings)do
 local content=blocked_str.Content
 if!blocked_str.IsPattern then
 content=string.PatternSafe(blocked_str.Content)
end

 str=string.gsub(str,content,function(match)
return string.rep("*",#match)
end)
end

 if base_str~=str then
 return str
 end

 return original_str
 end

 function EasyChat.ReceiveGlobalMessage(ply,msg,is_dead,is_team,is_local)
if IsValid(ply)&&EasyChat.IsBlockedPlayer(ply)then return end


 if is_local&&is_team then
 is_team=false
 end

 local only_local=GetConVar("easychat_only_local")
if only_local&&only_local:GetBool()&&!is_local then return end

 msg=EasyChat.FilterString(msg)

local source_lang,target_lang=
EC_TRANSLATE_INC_SRC_LANG:GetString(),
EC_TRANSLATE_INC_TARGET_LANG:GetString()

if EC_TRANSLATE_INC_MSG:GetBool()&&source_lang~=target_lang&&ply~=LocalPlayer()&&target_lang~="auto"then
 EasyChat.Translator:Translate(msg,source_lang,target_lang,function(success,_,translation)
local datapack={msg}
if EasyChat.SafeHookRun("OnPlayerChatTransform",ply,datapack,is_team,is_local)==false then return end

 msg=datapack[1]
if!msg then return end


 local suppress=hook.Call("OnPlayerChat",nil,ply,msg,is_team,is_dead,is_local)
if!suppress then

 GAMEMODE:OnPlayerChat(ply,msg,is_team,is_dead,is_local)
if translation&&msg~=translation then
 chat.AddText(ply,string.format("▲ %s ▲",translation))
end


 hook.Run("player_say",{
priority=1,
userid=IsValid(ply)&&ply:UserID()||0,
text=msg,
teamonly=is_team&&1||0,
is_local=is_local&&1||0
})
end
 end)
else
 hook.Run("OnPlayerChat",ply,msg,is_team,is_dead,is_local)


hook.Run("player_say",{
priority=1,
userid=IsValid(ply)&&ply:UserID()||0,
text=msg,
teamonly=is_team&&1||0,
is_local=is_local&&1||0
})
end
 end

 local MAX_RETRIES=40
 local RETRY_DELAY=0.25
 local DISCONNECTED_COLOR=Color(110,247,177)
net.Receive(NET_BROADCAST_MSG,function()
local user_id=net.ReadUInt(16)
local user_name=net.ReadString()
local msg=net.ReadString()
local is_dead=net.ReadBool()
local is_team=net.ReadBool()
local is_local=net.ReadBool()

local function receive(retries)
retries=retries||0

 local ply=user_id_to_ply(user_id)
if!IsValid(ply)then
 if retries>MAX_RETRIES then
 chat.AddText(
DISCONNECTED_COLOR,
"[ОТКЛЮЧЕН] ",
COLOR_PRINT_CHAT_MSG,
user_name,
COLOR_PRINT_CHAT_MSG,
string.format(": %s",msg)
)

return
 end

 timer.Simple(RETRY_DELAY,function()
receive(retries+1)
end)

return
 end

 EasyChat.ReceiveGlobalMessage(ply,msg,is_dead,is_team,is_local)
end

 receive()
end)

net.Receive(NET_ADD_TEXT,function()
local args=net.ReadTable()
chat.AddText(unpack(args))
end)

function EasyChat.SendGlobalMessage(msg,is_team,is_local,no_translate)
if string.find(msg,"\0",1,true)then
 ErrorNoHalt("Null byte on chat message, unhandled!")
end

 msg=EasyChat.MacroProcessor:ProcessString(msg)

local ply=LocalPlayer()


local datapack={msg}
if EasyChat.SafeHookRun("PlayerSayTransform",ply,datapack,is_team,is_local)==false then return false end

 msg=EasyChat.ExtendedStringTrim(datapack[1])
if#msg==0 then return false end


 native=false
 local result=EasyChat.SafeHookRun("PlayerSay",ply,msg,is_team,is_local)
native=true

 if result==true then
 return false
 elseif result==false then
 elseif type(result)=="string"then
 msg=EasyChat.ExtendedStringTrim(result)
end

 if#msg==0 then return false end


 datapack={msg}
if EasyChat.SafeHookRun("PlayerSayPostTransform",ply,datapack,is_team,is_local)==false then return false end

 msg=EasyChat.ExtendedStringTrim(datapack[1])
if#msg==0 then return false end

 local result=EasyChat.SafeHookRun("SendChatMessage",msg,is_team,is_local)
if result==false then return false end

 local source_lang,target_lang=
EC_TRANSLATE_OUT_SRC_LANG:GetString(),
EC_TRANSLATE_OUT_TARGET_LANG:GetString()

if!no_translate&&EC_TRANSLATE_OUT_MSG:GetBool()&&source_lang~=target_lang&&target_lang~="auto"then
 EasyChat.Translator:Translate(msg,source_lang,target_lang,function(success,_,translation)
net.Start(NET_SEND_MSG)
net.WriteString(success&&translation||msg)
net.WriteBool(is_team)
net.WriteBool(is_local)
net.SendToServer()
end)
else
 net.Start(NET_SEND_MSG)
net.WriteString(msg)
net.WriteBool(is_team)
net.WriteBool(is_local)
net.SendToServer()
end
 end

 function EasyChat.LoadBlockedPlayers()
local BLOCKED_PLAYERS=file.Read(BLOCKED_PLAYERS_PATH,"DATA")||""
EasyChat.BlockedPlayers=util.JSONToTable(BLOCKED_PLAYERS)||{}

local lookup={}

if GetConVar("easychat_sync_steam_blocks"):GetBool()then
 for _,ply in player.Iterator()do
 if ply:GetFriendStatus()=="blocked"then
 table.insert(lookup,ply:SteamID())
end
 end
 end

 for steam_id,_ in pairs(EasyChat.BlockedPlayers)do
 table.insert(lookup,steam_id)
end

 EasyChat.RunOnNextFrame(function()
net.Start(NET_SYNC_BLOCKED)
net.WriteBool(false)
net.WriteTable(lookup)
net.SendToServer()
end)
end

 hook.Add("Initialize","EasyChatBlockListInit",EasyChat.LoadBlockedPlayers)

function EasyChat.BlockPlayer(steam_id)
EasyChat.BlockedPlayers[steam_id]=true
 file.Write(BLOCKED_PLAYERS_PATH,util.TableToJSON(EasyChat.BlockedPlayers))
notification.AddLegacy("Blocked user: ".. steam_id,NOTIFY_GENERIC,5)

net.Start(NET_SYNC_BLOCKED)
net.WriteBool(true)
net.WriteString(steam_id)
net.WriteBool(true)
net.SendToServer()

EasyChat.SafeHookRun("ECBlockedPlayer",steam_id)
end

 function EasyChat.UnblockPlayer(steam_id)
EasyChat.BlockedPlayers[steam_id]=nil
 file.Write(BLOCKED_PLAYERS_PATH,util.TableToJSON(EasyChat.BlockedPlayers))
notification.AddLegacy("Unblocked user: ".. steam_id,NOTIFY_UNDO,5)

net.Start(NET_SYNC_BLOCKED)
net.WriteBool(true)
net.WriteString(steam_id)
net.WriteBool(false)
net.SendToServer()

EasyChat.SafeHookRun("ECUnblockedPlayer")
end

 function EasyChat.IsBlockedPlayer(ply)
if cvars.Bool("easychat_sync_steam_blocks")&&ply:GetFriendStatus()=="blocked"then
 return true
 end

 local steam_id=ply:SteamID()
if LocalPlayer():SteamID()==steam_id then return false end

 return EasyChat.BlockedPlayers[steam_id]&&true||false
 end


 gameevent.Listen("player_spawn")
hook.Add("player_spawn",TAG,function(data)
if!GetConVar("easychat_sync_steam_blocks"):GetBool()then return end

 timer.Simple(10,function()
local ply=Player(data.userid)
if!IsValid(ply)then return end
 if ply:GetFriendStatus()~="blocked"then return end

 net.Start(NET_SYNC_BLOCKED)
net.WriteBool(true)
net.WriteString(ply:SteamID())
net.WriteBool(true)
net.SendToServer()
end)
end)
end

local old_IsTyping=PLY.old_IsTyping||PLY.IsTyping
PLY.old_IsTyping=old_IsTyping

if PLY.GetCBVar then
 function PLY:IsTyping()
local is_typing=PLY.GetCBVar(self,"ec_is_typing")

if is_typing==nil then
 return old_IsTyping(self)
end

 return is_typing
 end
else
 function PLY:IsTyping()
return self:GetNWBool("ec_is_typing")||old_IsTyping(self)
end
end

local function say_override(ply,msg,is_team,is_local)
if!msg then return end

 msg=EasyChat.ExtendedStringTrim(msg)
if#msg==0 then return end










 do
 if ply~=LocalPlayer()then return end

 local should_send=EasyChat.SafeHookRun("ECShouldSendMessage",msg)
if should_send==false then return end

 EasyChat.SendGlobalMessage(msg,is_team||false,is_local||false)
end
end

PLY.old_Say=PLY.old_Say||PLY.Say
function PLY:Say(msg,is_team,is_local)
say_override(self,msg,is_team,is_local)
end
