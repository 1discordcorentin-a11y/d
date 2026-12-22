-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/tags/tags_cl.lua
function chat.RequestChatTag(id)
    net.Start 'badmin.chat.SetTag'
        net.WriteString(id)
    net.SendToServer()
end

function chat.RequestClearChatTag()
    net.Start 'badmin.chat.ClearTag'
    net.SendToServer()
end
