-- oink.industries
-- lua source: addons/easychat/lua/easychat/modules/client/global_msg_history.lua
local HISTORY_PATH="easychat/msg_history.txt"
local function save_history()
if!file.Exists("easychat","DATA")then
 file.CreateDir("easychat")
end

 if!IsValid(EasyChat.GUI.TextEntry)then return end

 local history_length=#EasyChat.GUI.TextEntry.History
 local start_pos=history_length>100&&history_length - 100||1
 local contents=table.concat(EasyChat.GUI.TextEntry.History,"\n",start_pos,history_length)
file.Write(HISTORY_PATH,contents)
end

hook.Add("ECPreDestroy","EasyChatModuleMsgHistory",save_history)
hook.Add("ShutDown","EasyChatModuleMsgHistory",save_history)

hook.Add("ECInitialized","EasyChatModuleMsgHistory",function()
if!IsValid(EasyChat.GUI.TextEntry)then return end
 local contents=file.Read(HISTORY_PATH,"DATA")||""
EasyChat.GUI.TextEntry.History=string.Split(contents,"\n")
EasyChat.GUI.TextEntry.HistoryPos=0
end)

return "Message History"
