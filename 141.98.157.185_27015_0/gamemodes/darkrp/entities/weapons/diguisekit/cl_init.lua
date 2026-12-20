-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/diguisekit/cl_init.lua
include('shared.lua')

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
end

function SWEP:GetViewModelPosition(position,angle)
	local owner = self.Owner
	if ( IsValid(owner) ) then
		position = position + owner:GetRight()*2 + owner:GetAimVector() * -1 - owner:GetUp()*0
	end
	return position,angle
end

local function Sort(a, b)
	if not IsValid(b) or not IsValid(a) then return false end

	if a:Team() == TEAM_CONNECTING then return false end
	if b:Team() == TEAM_CONNECTING then return true end

	if team.GetName(a:Team()) == team.GetName(b:Team()) then
		return team.GetName(a:Team()) < team.GetName(b:Team())
	end

	return team.GetName(a:Team()) < team.GetName(b:Team())
end

function SWEP:OpenMenu()
	if IsValid(self.Frame) then return end
	self.Frame = Cloud.CreateFrame(400, 500, "Disguise")
	local scroll = vgui.Create("DScrollPanel", self.Frame)
	scroll:SetSize(self.Frame:GetWide(), self.Frame:GetTall() - 30)
	scroll:SetPos(0, 29)
	local players = player.GetAll()
	table.sort(players, Sort)
	for _, v in ipairs(players) do
		if !IsValid(v) or !v:Alive() then continue end
		if v == LocalPlayer() or v.Disguise or v:Team() == TEAM_ADMIN or v:Team() == TEAM_MOD then continue end
		if !RPExtraTeams[v:Team()] then continue end

		local panel = scroll:Add("DPanel")
		panel:SetHeight(25)
		panel:Dock(TOP)
		panel:SetCursor("hand")
		panel.OnMousePressed = function()
			RunConsoleCommand("disguise", v:SteamID())
			if IsValid(self.Frame) then
				self.Frame:Close()
			end
		end
		panel.Paint = function(self, w, h)
			if IsValid(v) then
				draw.RoundedBox(0, 0, 0, w, h, team.GetColor(v:Team()))
			end
		end
		local name = vgui.Create("DLabel", panel)
		name:SetFont("cg.font.24")
		name:SetText(team.GetName(v:Team()) .. " | " .. v:Nick())
		name:SetColor(color_white)
		name:SizeToContents()
		name:SetPos(scroll:GetWide() / 2 - name:GetWide() / 2, 0)
	end
end

function SWEP:PrimaryAttack()
	if (self:GetNextPrimaryFire() > CurTime()) then return end
	self:OpenMenu()
	self:SetNextPrimaryFire(CurTime() + 5) 
end

function SWEP:PreDrawViewModel( vm, weapon, ply ) 
	if LocalPlayer().Disguise then
		vm:SetNoDraw(true)
	else
		vm:SetNoDraw(false)
	end
end
