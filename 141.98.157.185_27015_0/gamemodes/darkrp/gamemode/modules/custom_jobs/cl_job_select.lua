-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/cl_job_select.lua
function Jobs.GetCustomJobId(team, team_index)
	if !team then return end
	if team.id then return team.id end
	if team.cj_id then return team.cj_id end
	if team_index && Jobs.TeamToJobID then
		return Jobs.TeamToJobID[team_index]
	end
end

function Jobs.GetAllCustomJobs()
	local jobs = {}
	for team_index, team in pairs(RPExtraTeams) do
		if team.category == "Custom" && team.owner_steamid then
			local job_id = Jobs.GetCustomJobId(team, team_index)
			if job_id then
				jobs[team.name] = {
					name = team.name,
					color = team.color,
					model = team.model,
					owner_steamid = team.owner_steamid,
					id = job_id,
				}
			end
		end
	end
	return jobs
end

function Jobs.ListCustomJobsForGrant(exclude_own_jobs)
	local jobs = {}
	local my_steamid = LocalPlayer():SteamID()
	for _, job in pairs(Jobs.GetAllCustomJobs()) do
		if exclude_own_jobs && job.owner_steamid == my_steamid then
			continue
		end
		table.insert(jobs, {
			job_id = job.id,
			name = job.name,
			owner_steamid = job.owner_steamid,
			model = job.model,
			color = job.color or Color(255, 255, 255),
		})
	end
	table.sort(jobs, function(a, b)
		return a.name < b.name
	end)
	return jobs
end

function Jobs.SelectMenu(cback)
	local all_jobs = Jobs.GetAllCustomJobs()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(500, (64 * 8) + 30)
	fr:SetTitle("Select another job to continue...")
	fr:Center()
	local scroll = vgui.Create("dank_ui.searchable_list", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	for k, v in pairs(all_jobs) do
		local pnl = vgui.Create("DPanel", scroll)
		pnl:SetHeight(64)
		pnl.ID = v.name
		local search_ids = {v.name, tostring(v.id), v.owner_steamid}
		local owner_steamid64 = util.SteamIDTo64(v.owner_steamid)
		if owner_steamid64 != "0" then
			table.insert(search_ids, owner_steamid64)
		end
		pnl.IDs = search_ids
		scroll:AddItem(pnl)
		local iconPanel = vgui.Create("DPanel", pnl)
		iconPanel:SetSize(64, 64)
		iconPanel:SetPos(0, 0)
		iconPanel.Paint = function(self, w, h)
			draw.RoundedBox(0, 0, 0, w, h, v.color)
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawLine(w - 1, 0, w - 1, h)
		end
		local icon = vgui.Create("SpawnIcon", iconPanel)
		icon:SetSize(64, 64)
		icon:SetPos(0, 0)
		icon:SetModel(v.model)
		icon:SetMouseInputEnabled(false)

		local jobName = vgui.Create("DLabel", pnl)
		jobName:SetText(v.name)
		jobName:SetFont("dank_ui.small")
		jobName:SizeToContents()
		jobName:SetWide(jobName:GetWide() + 1)
		jobName:SetPos(iconPanel:GetWide() + 5, iconPanel:GetTall() / 2 - jobName:GetTall() / 2)

		pnl:SetCursor("hand")
		pnl.OnMousePressed = function()
			cback(k, v, fr, pnl, scroll)
		end
	end
end
