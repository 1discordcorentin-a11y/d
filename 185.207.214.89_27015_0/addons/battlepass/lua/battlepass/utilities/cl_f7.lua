-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/cl_f7.lua
local delay = 0

hook.Add("PreRender", "BATTLEPASS_F7", function()
	local votings = rp.Votings
	if votings and (table.Count(votings) > 0) and (not IsValid(BATTLEPASS.Frame)) then
		delay = CurTime() + 0.25
		return
	end

	if not input.IsKeyDown(KEY_F7) then
		return
	end

	if CurTime() < delay then
		return
	end

	RunConsoleCommand("battlepass")

	delay = CurTime() + 0.25
end)
