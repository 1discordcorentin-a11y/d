-- oink.industries
-- lua source: lua/autorun/client/hide_joinleave.lua
hook.Add("ChatText", "HideJoinLeave", function(index, name, text, msgtype)
    if msgtype == "joinleave" then return true end
end)
