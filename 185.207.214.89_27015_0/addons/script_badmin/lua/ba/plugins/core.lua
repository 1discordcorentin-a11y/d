-- oink.industries
-- lua source: addons/script_badmin/lua/ba/plugins/core.lua
-------------------------------------------------
-- Setid
-------------------------------------------------
term.Add('SerevrIDSet', 'Server ID set to #')

-------------------------------------------------
-- Set Group
-------------------------------------------------
term.Add('SetRank', '# установил #\' ранг # # #')

local allowed = (SERVER and GmodRPBridge.Config.List("setgroup") or {})

---@class Player
local PLAYER = FindMetaTable('Player')

local bones = {
	"ValveBiped.Bip01_R_Clavicle",
	"ValveBiped.Bip01_L_Clavicle",
	"ValveBiped.Bip01_R_Forearm",
	"ValveBiped.Bip01_L_Forearm",
	"ValveBiped.Bip01_R_Hand",
	"ValveBiped.Bip01_L_Hand"
}

--- Выполняет сброс костей модели
function PLAYER:ResetBonePositions()
	for _, bone in ipairs(bones) do 
		self:ManipulateBoneAngles(self:LookupBone(bone), Angle( 0, 0, 0 ))
	end
end

--- Сбрасывает бодигруппы и кости модели
function PLAYER:ResetModelState()
	for i = 0, self:GetNumBodyGroups() - 1 do
    	self:SetBodygroup(i, 0)
	end
	self:ResetBonePositions()
end

ba.cmd.Create('SetGroup', function(pl, args)
	if IsValid(pl) and not pl:IsServerStaff() and (not pl:HasConfigAccess("setgroup_override")) then
		if (args.rank == "*" or args.rank == "superadmin") and not pl:HasAccess("*") then
			pl:Kill()
			return
		end
		if not allowed[pl:SteamID()] then return end
	end

	if args.exp_time and (not args.exp_rank) then
		ba.notify_err(pl, term.Get('MissingArg'), 'exp_rank')
		return
	end
	ba.data.SetRank(args.target, args.rank, (args.exp_rank or args.rank),
		(args.exp_time and os.time() + args.exp_time or 0), function(data)
		ba.notify_all(term.Get('SetRank'), pl, args.target, args.rank,
			(args.exp_rank and 'expiring to ' .. args.exp_rank or ''),
			(args.exp_time and 'in ' .. args.raw.exp_time or ''))
	end)
end)
	:AddParam('player_steamid', 'target')
	:AddParam('rank', 'rank')
	:AddParam('time', 'exp_time', 'optional')
	:AddParam('rank', 'exp_rank', 'optional')
	:SetFlag('_')
	:SetHelp('Изменяет ранг игрока. Пример: /setgroup (ник) (ранг)')
	:SetIcon('icon16/group.png')

-------------------------------------------------
-- Set Model
-------------------------------------------------
ba.cmd.Create('SetModel', function(pl, args)
	args.target:ResetModelState()
	args.target:SetModel(args.model)
end)
	:AddParam('player_entity', 'target')
	:AddParam('string', 'model')
	:SetFlag('*')
	:SetHelp('Меняет модельку')
	:SetIcon('icon16/Heart.png')

-------------------------------------------------
-- Custom models
-------------------------------------------------
ba.cmd.Create('SetShisui', function(pl, args)
	args.target:SetModel('models/shisui/shisui.mdl')
end)
	:AddParam('player_entity', 'target')
	:SetFlag('*')
	:SetHelp('Шисуи')
	:SetIcon('icon16/Heart.png')

ba.cmd.Create('SetObito', function(pl, args)
	args.target:SetModel('models/obito_pm/obito_pm.mdl')
end)
	:AddParam('player_entity', 'target')
	:SetFlag('*')
	:SetHelp('Обито')
	:SetIcon('icon16/Heart.png')
-------------------------------------------------
-- Adminmode
-------------------------------------------------

term.Add('EnteredAdminmode', '# включил админ-мод.')
term.Add('ExitedAdminmode', '# выключил админ-мод.')

ba.cmd.Create('AdminMode', function(pl, args)
	if pl:HasAccess('Z') then
		if ! pl:GetBVar('adminmode') then
			pl:SetBVar('adminmode', not (pl:GetBVar('adminmode') or false))
			ba.notify_staff(term.Get('EnteredAdminmode'), pl)
		else
			pl:SetBVar('adminmode', not (pl:GetBVar('adminmode') or false))
			ba.notify_staff(term.Get('ExitedAdminmode'), pl)
		end

		return
	end

	if pl:GetBVar('adminmode') or pl:Team() == TEAM_ADMIN then
		ba.notify_staff(term.Get('ExitedAdminmode'), pl)
		if pl:Team() != TEAM_ADMIN then
			pl:SetBVar('adminmode', not (pl:GetBVar('adminmode') or false))
			return
		end
		pl:ChangeTeam(1, true)
	else
		ba.notify_staff(term.Get('EnteredAdminmode'), pl)
		pl:ChangeTeam(TEAM_ADMIN, true)
	end
end)
	:SetFlag('M')
	:SetHelp('Включает возможность летать и двигать предметы.')

-------------------------------------------------
-- Help
-------------------------------------------------
ba.cmd.Create('Help')
	:RunOnClient(function() -- ehhhhh
		local fr = ui.Create('ui_frame', function(self)
			self:SetSize(600, ScrH() * 0.5)
			self:SetTitle('Помощь по командам.')
			self:Center()
			self:MakePopup()
		end)

		local cont = ui.Create('ui_scrollpanel', function(self, p)
			self:SetPos(5, 32)
			self:SetSize(p:GetWide() - 10, p:GetTall() - 37)
			self:SetPadding(-1)
			self:SetScrollSize(4)
		end, fr)

		for k, v in pairs(ba.cmd.GetTable()) do
			if LocalPlayer():HasFlag(v:GetFlag()) then
				local p = ui.Create('ui_panel')

				local l = ba.ui.Label(v:GetNiceName() .. ':', p, { font = 'ui.22', color = ui.col.Close })
				l:SizeToContents()
				l:SetPos(26, 5)

				local h = l:GetTall()

				l = ba.ui.Label('Help: ' .. v:GetHelp(), p, { font = 'ui.22', color = ui.col.Close })
				l:SizeToContents()
				l:SetPos(50, 25)

				h = h + l:GetTall()

				local a = ''
				for k, arg in ipairs(v:GetArgs()) do
					a = a .. arg.Key .. (k == #v:GetArgs() and '' or ', ')
				end

				if (#v:GetArgs() < 1) then
					a = 'No Args'
				else
					a = 'Args: ' .. a
				end

				l = ba.ui.Label(a, p, { font = 'ui.22', color = ui.col.Close })
				l:SizeToContents()
				l:SetPos(50, 50)

				h = h + l:GetTall() + 10

				p:SetTall(h)

				local i = ui.Create('DImage', function(self)
					self:SetPos(5, 5)
					self:SetImage(v:GetIcon())
					self:SetSize(16, 16)
				end, p)

				cont:AddItem(p)
			end
		end
	end)
	:SetHelp('Помощь по командам')

-------------------------------------------------
-- Rules
-------------------------------------------------
ba.cmd.Create("rules"):RunOnClient(function(args)
	gui.OpenURL("https://docs.google.com/document/d/1g0s7M92wKzdItOEwfLC8S2wzlpGX4yvmdcKyIOg0ZZE/edit?clckid=cfbeddcf&tab=t.0")
	--[[local w, h = ScrW() * .65, ScrH() * .8

	local fr = ui.Create('ui_frame', function(self)
		self:SetTitle('Правила')
		self:SetSize(w, h)
		self:MakePopup()
		self:Center()
	end)

	ui.Create('HTML', function(self, p)
		self:SetPos(1, 31)
		self:SetSize(w - 1, h - 31)
		self:OpenURL('https://docs.google.com/document/d/1kIxw0ByM5pMRWhooT2CCN190Ohqpdm7Yzag_gYcVFOM/edit?usp=sharing')
		self.Paint = function(self, w, h)
			draw.RoundedBox( 0, 0, 0, w, h, Color(255, 255, 255) )
		end
	end, fr)]]
end)
	:SetHelp('Открыть правила сервера')
	:AddAlias('rules')

-------------------------------------------------
-- GiveWeapon
-------------------------------------------------

ba.cmd.Create("giveweapons", function(pl, args)
	pl:SendLua([[
		OpenGiveWeapon()
	]])
end)
	:SetFlag('i')
	:SetHelp('Выдача оружий')

if CLIENT then
	function OpenGiveWeapon()
		if ! (LocalPlayer():HasAccess("i") or (LocalPlayer():GetNetVar('mb_products') or {})['qmenu+'] or (LocalPlayer():GetNetVar('mb_extensions') or {})['qmenu+']) then
			LocalPlayer():ChatPrint(Color(255, 0, 0), "[GmodRP] ", Color(255, 255, 255), "Это только для qmenu+")
			return
		end

		if giveframe then giveframe:Remove() end

		giveframe = ui.Create("ui_frame")
		giveframe:SetSize(350, 400)
		giveframe:Center()
		giveframe:SetTitle("Выдача оружий для qmenu+")
		giveframe:MakePopup()

		--local frame = ui.Create("ui_panel", giveframe)
		--frame:SetSize(350, 370)
		--frame:SetPos(0, 30)

		local DScrollPanel = vgui.Create("DScrollPanel", giveframe)
		DScrollPanel:Dock(FILL)

		local weapon = list.Get("Weapon")

		local table = {
			["weapon_mad_2b"] = true,
			["deika_blundergat"] = true,
			["weapon_catgun"] = true,
			["weapon_shockrifle"] = true,
			["swb_357_a"] = true,
			['m9k_lugeradm'] = true,
			["weapon_c4"] = true,
			["weapon_doom3_bfg"] = true,
            ["weapon_ss2_beamgun"] = true
		}

		for k, v in pairs(weapon) do
			if table[k] then
				local wep = DScrollPanel:Add("ui_button")
				wep:Dock(TOP)
				wep:DockMargin(0, 3, 0, 0)
				wep:SetText(v.PrintName)
				wep.DoClick = function()
					net.Start("GiveWeapons_BA")
					net.WriteString(k)
					net.WriteString(v.PrintName)
					net.SendToServer()
				end
			end
		end

		local all = giveframe:Add("ui_button")
		all:Dock(BOTTOM)
		all:DockMargin(0, 3, 0, 0)
		all:SetText("Выдать всё оружие")
		all.DoClick = function()
			net.Start("GiveWeapons_BA_All")
			net.SendToServer()
		end
	end
end

if SERVER then
	util.AddNetworkString("GiveWeapons_BA")
	util.AddNetworkString("GiveWeapons_BA_All")

	local table = {
		["weapon_mad_2b"] = true,
		["deika_blundergat"] = true,
		["weapon_catgun"] = true,
		["weapon_shockrifle"] = true,
		["swb_357_a"] = true,
		['m9k_lugeradm'] = true,
		["weapon_c4"] = true,
		["weapon_doom3_bfg"] = true,
        ["weapon_ss2_beamgun"] = true
	}

	net.Receive("GiveWeapons_BA", function(len, pl)
		local wep = net.ReadString()
		local wepname = net.ReadString()

		if ! (pl:HasFlag("i") or (pl:GetNetVar("mb_products") or {})["qmenu+"] or (pl:GetNetVar("mb_extensions") or {})["qmenu+"]) then return end
		if pl:HasWeapon(wep) then return end
		if table[wep] then
			pl:Give(wep)
			ba.notify_all(pl:GetName() .. " выдал себе " .. wepname .. " с помощью qmenu+ ")
		end
	end)

	net.Receive("GiveWeapons_BA_All", function(len, pl)
		if !(pl:HasFlag("i") or (pl:GetNetVar("mb_products") or {})["qmenu+"] or (pl:GetNetVar("mb_extensions") or {})["qmenu+"]) then return end

		for class in pairs(table) do
			if pl:HasWeapon(class) then continue end
			pl:Give(class)
		end

		ba.notify_all(pl:GetName().." выдал себе всё оружие с помощью qmenu+ ")
	end)
end



