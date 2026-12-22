-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f4/jobs/jobslist_cl.lua
if vg and vg.addons.f4 then return end

function rp.GetJobModel(index)

	local job = rp.teams[index]



	if isstring(job.model) then

		return job.model

	end



	local index = cvar.GetValue('TeamModel' .. job.name)

	if isnumber(index) and job.model[index] then

		return job.model[index]

	end



	return job.model[1]

end



function rp.SetJobModel(index, modelIndex)

	local job = rp.teams[index]



	cvar.SetValue('TeamModel' .. job.name, modelIndex)

end



local PANEL = {}



function PANEL:Init()

	self.JobList = ui.Create('ui_listview', self)

	self.JobList:SetSpacing(10)


	self.JobPreview = ui.Create('rp_jobinfo', self)

	self.JobPreview:SetJob(LocalPlayer():Team())



	self:AddTeams()

end


function PANEL:AddTeams(ignoreCustomCheck, customteams)

	local teams = {}

	for k, v in ipairs(customteams or rp.teams) do

		if (ignoreCustomCheck or (not v.customCheck) or v.customCheck(LocalPlayer())) then

			local cat = v.category or 'Граждане/Другие'

			if (not teams[cat]) then teams[cat] = {} end

			teams[cat][#teams[cat] + 1] = v

		end

	end



	for cat, jobs in SortedPairs(teams) do

		self.JobList:AddSpacer(cat)



		local parent = ui.Create('Panel', self)

		function parent:PerformLayout(w, h)

			local x, y = 0, 1

			local jobW, jobH = w/3 - 1, 100

			local c = 0

			for k, v in ipairs(self:GetChildren()) do

				if (c >= 3) then

					x = 0

					y = y + jobH + 1

					c = 0

				end



				v:SetPos(x, y)

				v:SetSize(jobW, jobH)



				x = x + jobW + 1

				c = c + 1


			end

		end

		for _, job in ipairs(jobs) do

			self:AddJob(job, parent)

		end



		parent:SetTall(math.ceil(#jobs/3) * 101)



		self.JobList:AddItem(parent)

	end

end



local material_vip = WebMaterial('sup/gui/generic/vip.png', 'smooth')

local material_playtime = WebMaterial('sup/gui/generic/clock.png', 'smooth')


function PANEL:AddJob(job, parent)

	local btn = ui.Create('rp_modelbutton', parent)

	btn:SetModel(rp.GetJobModel(job.team))

	btn:SetTopText(job.name)

	if (job.team == LocalPlayer():Team()) then

		btn:SetBottomText('Текущая работа')

	else

		btn:SetBottomText(#team.GetPlayers(job.team) .. '/' .. (job.max == 0 and '∞' or job.max))

	end

	btn:SetHoverText('Выбрать')


	local color_job = job.color:Copy()

	color_job.a = 125

	btn:SetColor(color_job)



	local isTeam = job.team == LocalPlayer():Team()

	if isTeam then

		btn:SetActive(isTeam)

		self.Selected = btn

	end



	btn._PaintOver = btn.PaintOver

	btn.PaintOver = function(s, w, h)

		local isVip, playtime = LocalPlayer():IsVIP(), LocalPlayer():GetPlayTime()



		if job.vip and (not LocalPlayer():IsVIP()) then


			surface.SetMaterial(material_vip)

			surface.DrawTexturedRect(5, h * 0.5 - 16, 32, 32)

		end



		if job.playtime and (job.playtime > playtime) and (not isVip) then

			surface.SetDrawColor(255, 255, 255)

			surface.SetMaterial(material_playtime)

			surface.DrawTexturedRect(5, h * 0.5 - 16, 32, 32)

		end



		s._PaintOver(s, w, h)

	end



	btn.DoClick = function(s)

		if IsValid(self.Selected) then

			self.Selected:SetActive(false)

		end

		s:SetActive(true)

		self.Selected = s

		self.JobPreview:SetJob(job.team)

		if self.DoClick then

			self.JobPreview.DoClick = self.DoClick

		end

	end



	return btn

end



function PANEL:PerformLayout(w, h)

	self.JobList:SetPos(5, 5)

	self.JobList:SetSize(w * 0.5 - 7.5, h - 10)



	self.JobPreview:SetPos(w * 0.5 + 2.5, 5)

	self.JobPreview:SetSize(w * 0.5 - 7.5, h - 10)

end



vgui.Register('rp_jobslist', PANEL, 'Panel')


