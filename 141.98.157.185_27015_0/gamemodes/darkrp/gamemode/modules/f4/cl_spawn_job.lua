-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/f4/cl_spawn_job.lua
local APPLY_DELAY = 3

local spawn_job = CreateClientConVar("cg_spawn_job", "", true, false)

local function CanSpawnAs(job_id)
	local job = RPExtraTeams[job_id]
	return job and job_id != GAMEMODE.DefaultTeam and !DarkRP.IsStaffJob(job_id) and !job.mayor
		and !GAMEMODE.CivilProtection[job_id] and job_id != TEAM_PHARMACIST and !GAMEMODE.Terrorist[job_id]
end

local function SavedJob()
	local command = spawn_job:GetString()
	if command == "" then return end

	for job_id, job in pairs(RPExtraTeams) do
		if job.command == command and CanSpawnAs(job_id) then return job_id end
	end
end

local function SavedText(job_id)
	return "Saved: " .. (job_id and team.GetName(job_id) or "None")
end

hook.Add("Cloud.PlayerDataLoaded", "F4.SpawnJob.Apply", function()
	timer.Simple(APPLY_DELAY, function()
		local job_id = SavedJob()
		if !job_id or LocalPlayer():Team() != GAMEMODE.DefaultTeam then return end

		RunConsoleCommand("darkrp", RPExtraTeams[job_id].command)
	end)
end)

function F4.AddSpawnJobSettings(scroll)
	local saved = DankUI.CreateLabel(scroll, SavedText(SavedJob()), "dank_ui.small")
	saved:SetTall(30)
	saved:SetContentAlignment(5)
	scroll:AddItem(saved)

	local use = vgui.Create("DButton", scroll)
	use:SetSize(scroll:GetWide(), 30)
	use:SetText("Use current job")
	use.noHighlight = true
	use.DoClick = function()
		local job_id = LocalPlayer():Team()
		if !CanSpawnAs(job_id) then
			DarkRP.NotifyWithID("You can't save " .. team.GetName(job_id) .. " as your spawn job.")
			return
		end

		RunConsoleCommand("cg_spawn_job", RPExtraTeams[job_id].command)
		saved:SetText(SavedText(job_id))
	end
	scroll:AddItem(use)

	local reset = vgui.Create("DButton", scroll)
	reset:SetSize(scroll:GetWide(), 30)
	reset:SetText("Reset")
	reset.noHighlight = true
	reset.DoClick = function()
		RunConsoleCommand("cg_spawn_job", "")
		saved:SetText(SavedText())
	end
	scroll:AddItem(reset)
end

