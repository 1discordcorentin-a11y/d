-- oink.industries
-- lua source: addons/easychat/lua/easychat/modules/client/starfall_compat.lua




local function is_starfall()
return SF~=nil&&SF.runningOps~=nil&&SF.SafeStringLib~=nil
end

local previous_ops_state=false

hook.Add("ECPreAddText","EasyChatModuleSFCompat",function()
if!is_starfall()then return end
 previous_ops_state=SF.runningOps
 SF.runningOps=false
end)

hook.Add("ECPostAddText","EasyChatModuleSFCompat",function()
if!is_starfall()then return end
 SF.runningOps=previous_ops_state
end)

return "SF Compat"
