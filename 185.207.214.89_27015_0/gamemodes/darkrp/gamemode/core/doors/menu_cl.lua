-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/doors/menu_cl.lua
local adminMenu
local fr
local ent
local doorOptions = {
	{
		Name 	= 'Продать',
		DoClick = function()
			cmd.Run('selldoor')
			fr:Close()
		end,
	},
	{
		Name 	= 'Добавить сожителя',
		Check 	= function()
			return (player.GetCount() > 1)
		end,
		DoClick = function()
			ui.PlayerRequest(function(pl)
				RunConsoleCommand("addcoowner",pl:SteamID())
			end)
		end,
	},
	{
		Name 	= 'Удалить сожителя',
		Check 	= function()
			return (ent:DoorGetCoOwners() ~= nil) and (#ent:DoorGetCoOwners() > 0)
		end,
		DoClick = function()
			ui.PlayerRequest(ent:DoorGetCoOwners(), function(pl)
				RunConsoleCommand('removecoowner', pl:SteamID())
			end)
		end,

},

	}

local hotelOwnerOptions = {
	{
		Name 	= 'Поселить',
		Check 	= function()
			return LocalPlayer():Team() == TEAM_HOTEL
		end,
		DoClick = function()
			local ent = fr.ent

			ui.PlayerRequest(table.Filter(player.GetAll(), function(v)
				return (v:GetPos():DistToSqr(ent:GetPos()) <= 40000) and (not v:GetTeamTable().CannotOwnDoors) and ( not ent:DoorCoOwnedBy(v) )
			end), function(pl)
				RunConsoleCommand("addtennant",pl:SteamID())
			end)
		end,
	},
	{
		Name 	= 'Выселить',
		Check 	= function()
			return LocalPlayer():Team() == TEAM_HOTEL
		end,
		DoClick = function()
			ui.PlayerRequest(table.Filter(player.GetAll(), function(v)
				return (true) and (not v:GetTeamTable().CannotOwnDoors) and ( ent:DoorCoOwnedBy(v) )
			end), function(pl)
				RunConsoleCommand("idi_nax",pl:SteamID())
			end)
		end,
	}
}

local hotelUserOptions = {
	{
		Name = "Съехать",
		Check = function() return ent:DoorCoOwnedBy( LocalPlayer() ) end,
		DoClick = function() RunConsoleCommand("sell_hotel") end
	}
}

local function makeFrame(ent, opts)
	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('Опции')
		self:Center()
		self:MakePopup()
		self.Think = function(self)
			ent = LocalPlayer():GetEyeTrace().Entity
			if not IsValid(ent) or (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) > 13225) then
				fr:Close()
			end
		end
	end)

	fr.ent = ent

	local count = -1
		local x, y = fr:GetDockPos()
		for k, v in ipairs(opts) do
			if (v.Check == nil) or (v.Check(ent) == true) then
				count = count + 1
				fr:SetSize(ScrW() * .125, ((count + 2) * 35))
				fr:Center()
				ui.Create('ui_button', function(self)
					self:SetPos(x, (count * 35) + y)
					self:SetSize(ScrW() * .125 - 10, 30)
					self:SetText(v.Name)
					self.DoClick = function()
						v.DoClick(v)
						fr:Close()
					end
				end, fr)
			end
		end

	return fr
end

local function showDeed(ent)

	fr = ui.Create('ui_frame', function(self)

		self:SetTitle(ent:GetPropertyName() .. ' Deed')

		self:SetSize(ScrW() * 0.2, ScrH() * 0.25)

		self:Center()

		self:MakePopup()



		self.Think = function(self)

			ent = LocalPlayer():GetEyeTrace().Entity

			if not IsValid(ent) or (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) > 13225) then

				fr:Close()

			end

		end

	end)

		fr.ent = ent



	ui.Create('ui_listview', function(self)

		self:DockToFrame()

		self:AddSpacer('Владелец')

		self:AddPlayer(ent:GetPropertyOwner())

		self:AddSpacer('Со жителей')

		for k, v in ipairs(ent:GetPropertyCoOwners()) do

			if IsValid(v) then

				self:AddPlayer(v)

			end

		end

	end, fr)

end

local function keysMenu()
	if IsValid(fr) then fr:Close() end

	ent = LocalPlayer():GetEyeTrace().Entity

	if IsValid(ent) and ent:IsDoor() and (ent:GetPos():DistToSqr(LocalPlayer():GetPos()) < 13225) then
		if ent:DoorOwnedBy(LocalPlayer()) then
			makeFrame(ent, doorOptions)
		elseif ent:IsPropertyOwnable() then
			cmd.Run('buydoor')
		elseif ent:DoorCoOwnedBy( LocalPlayer() ) then  
			makeFrame(ent,hotelUserOptions)
		elseif ent:IsPropertyHotelOwned() and LocalPlayer():GetTeamTable().HotelManager then
			makeFrame(ent, hotelOwnerOptions)
		end
	end
end

net('rp.keysMenu', keysMenu)
GM.ShowTeam = keysMenu
hook.Add('PlayerBindPress', 'rp.doors.ManagementHold', function(pl, bind, pressed)
	if string.lower(bind) ~= 'gm_showteam' or not pl:IsServerStaff() then return end
	if not pressed or rp.doors.BeginManagement(keysMenu) then return true end
end)

