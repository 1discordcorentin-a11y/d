-- oink.industries
-- lua source: addons/map_vote/lua/mapvote/client/modules/reopen_panel.lua
hook.Add("PlayerButtonDown","MapVote_ReopenMapvote",function(_,button)
if button~=KEY_F3 then return end
 if!IsValid(MapVote.Panel)then return end
 MapVote.Panel:SetVisible(true)
MapVote.Panel:SetMinimized(false)
end)
