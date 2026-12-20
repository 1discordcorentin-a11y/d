-- oink.industries
-- lua source: addons/orion_dispatch/lua/orion_dispatch/client/cl_ui.lua
-- Orion Dispatch - Chat commands

-- !911 → ouvre le menu d'urgence
net.Receive("OrionDispatch_Open", function()
	OrionDispatch.Open911()
end)

concommand.Add("orion_911", function() OrionDispatch.Open911() end)

