-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_disguise/cl_init.lua
plib.IncludeSH 'shared.lua'

function ENT:Draw()
	self:DrawModel()
end

function rp.DisguiseMenu(ent)

	local fr = ui.Create('ui_frame', function(self, p)
		self:SetSize(ScrW() * 0.75, ScrH() * 0.7)
		self:SetTitle('Маскировка')
		self:Center()
		self:MakePopup()
	end)

	ui.Create(vg and vg.addons.f4 and 'vg.f4.jobslist' or 'rp_jobslist', function(self, p)
local x, y = fr:GetDockPos()
		x, y = x - 5, y - 5
		self:SetPos(x, y)
		self:SetSize(p:GetWide() - x, p:GetTall() - y)
		self.JobPreview.SelectionText = 'Замаскироваться'
		self.DoClick = function(s)
			if IsValid(ent) then
				net.Start('DisguiseToServer')
				net.WriteEntity(ent)
				net.WriteUInt(s.Job.team, 16)
				net.SendToServer()
			else
				net.Start('PlayerDisguise')
				net.WriteUInt(s.Job.team, 16)
				net.SendToServer()
			end
			fr:Close()
		end
		self.JobPreview.DoClick = self.DoClick
	end, fr)
end

net.Receive('DisguiseMenu', function() rp.DisguiseMenu(net.ReadEntity()) end)
