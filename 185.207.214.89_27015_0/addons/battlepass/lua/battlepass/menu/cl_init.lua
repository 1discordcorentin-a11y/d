-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/menu/cl_init.lua
local frame
net.Receive("BATTLEPASS_OpenMenu", function()
	if IsValid(frame) then
		return
	end

	local generated = net.ReadTable()

	frame = vgui.Create("BATTLEPASS_Frame")
	frame:SetRewards(generated["rewards"])
	frame:SetDailyQuests(generated["quests_daily"])
	frame:SetSeasonalQuests(generated["quests_seasonal"])

	BATTLEPASS.Frame = frame
end)
