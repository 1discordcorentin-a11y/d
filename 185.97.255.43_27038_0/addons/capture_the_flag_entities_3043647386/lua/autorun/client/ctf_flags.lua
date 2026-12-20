-- oink.industries
-- lua source: addons/capture_the_flag_entities_3043647386/lua/autorun/client/ctf_flags.lua
local w,h=ScrW(),ScrH()

function ctf_flags_setupmenu(flag)

	local bg=vgui.Create("DFrame")
		bg:SetSize(w*.2, h*.34)
		bg:SetTitle("Настройки команд")
		bg:Center()
		bg:MakePopup()
		bg:SetBackgroundBlur(true)

	local scroll_for_small_screen_retards=vgui.Create("DScrollPanel",bg)
	scroll_for_small_screen_retards:Dock(FILL)

	local name_lbl=vgui.Create("DLabel", scroll_for_small_screen_retards)
	name_lbl:SetTextColor(Color(10,10,10))
	name_lbl:SetFont("ChatFont")
	name_lbl:SetText("Укажите имя команды")
	name_lbl:Dock(TOP)
	name_lbl:SetContentAlignment(5)

	local enter_name=vgui.Create("DTextEntry", scroll_for_small_screen_retards)
	enter_name:Dock(TOP)
	enter_name:SetPlaceholderText("Впишите...")
	enter_name:DockMargin(0,0,0,h*.01)

	local team_col_lbl=vgui.Create("DLabel", scroll_for_small_screen_retards)
	team_col_lbl:SetTextColor(Color(10,10,10))
	team_col_lbl:SetFont("ChatFont")
	team_col_lbl:SetText("Укажите цвет команды")
	team_col_lbl:Dock(TOP)
	team_col_lbl:SetContentAlignment(5)

	local enter_col=vgui.Create("DColorMixer", scroll_for_small_screen_retards)
	enter_col:Dock(TOP)
	enter_col:SetPalette(false)
	enter_col:SetAlphaBar(false)
	enter_col:DockMargin(0,0,0,h*.01)

	local accept=vgui.Create("DButton", scroll_for_small_screen_retards)
	accept:SetText("ПРИНЯТЬ")
	accept:Dock(TOP)

	accept.DoClick=function(s)
		if IsValid(flag) then
		net.Start("ctf_flags_setupteam")
			net.WriteEntity(flag)
			net.WriteString(enter_name:GetValue())
			net.WriteVector(enter_col:GetVector())
		net.SendToServer()
		end
		bg:Remove()
	end

end

net.Receive("ctf_flags_setupteam", function()
	local flag=net.ReadEntity()
	ctf_flags_setupmenu(flag)
end)

net.Receive("ctf_flags_jointeam", function()
	local ply=net.ReadEntity()
	local flag=net.ReadEntity()

	ply.ctf_team=flag
end)

net.Receive("ctf_flags_leaveteam", function()
	local ply=net.ReadEntity()

	ply.ctf_team=nil
end)

net.Receive("ctf_flags_capturedflag", function()

	local capturer = net.ReadEntity()
	local captured_flag = net.ReadEntity()

	if IsValid(capturer) then
		capturer.ctf_captured = captured_flag
	end

end)

net.Receive("ctf_flags_droppedflag", function()
	local capturer=net.ReadEntity()

	capturer.ctf_captured=nil
end)

net.Receive("ctf_flags_chatmsg", function()

	local count = net.ReadUInt(8)
	local data = {}

	for i=1,count do

		local t = net.ReadUInt(3)

		if t == 1 then
			table.insert(data, net.ReadColor())

		elseif t == 2 then
			table.insert(data, net.ReadString())

		elseif t == 3 then
			table.insert(data, net.ReadString())

		elseif t == 4 then
			table.insert(data, net.ReadString())
		end

	end

	if #data > 0 then
		chat.AddText(unpack(data))
		chat.PlaySound()
	end

end)

local ctf_global_msgs={}

net.Receive("ctf_flags_globalmsg", function()
	local col=net.ReadColor()
	local msg=net.ReadString()


	local ind=math.random(1,9999)
	ctf_global_msgs[ind]={col=col,msg=msg}
	surface.PlaySound("Friends/message.wav")

	timer.Simple(5, function()
		if ctf_global_msgs[ind]~=nil then
			ctf_global_msgs[ind]=nil
		end
	end)
end)

local w2=w/2
hook.Add("HUDPaint", "global_msgs_ctf", function()

	local ctf_global_msg_spacer=0
	surface.SetFont("CloseCaption_Bold")
	for k,v in pairs(ctf_global_msgs) do
		local tw=surface.GetTextSize(v.msg)
		draw.SimpleText(v.msg, "CloseCaption_Bold", w2-tw/2, h*.04+ctf_global_msg_spacer, v.col)
		ctf_global_msg_spacer=ctf_global_msg_spacer+h*.025
	end

end)

local teamCircleMat = Material("sprites/light_glow02_add")

hook.Add("PostDrawOpaqueRenderables", "ctf_team_circle", function()

	local localPly = LocalPlayer()

	-- 🔴 ЕСЛИ ТЫ НЕ В КОМАНДЕ — НЕ РИСУЕМ НИЧЕГО
	if not localPly.ctf_team then return end
	if not IsValid(localPly.ctf_team) then return end

	for _, v in ipairs(player.GetAll()) do

		if not IsValid(v) then continue end
		if not v:Alive() then continue end
		if not v.ctf_team then continue end
		if not IsValid(v.ctf_team) then continue end

		local teamVec = v.ctf_team:GetTeamColor()
		if not teamVec then continue end

		local col = teamVec:ToColor()
		local pos = v:GetPos() + Vector(0, 0, 2)

		render.SetMaterial(teamCircleMat)
		render.DrawQuadEasy(
			pos,
			Vector(0,0,1),
			250, 250,
			Color(col.r, col.g, col.b, 120),
			0
		)

	end

end)

hook.Add("HUDPaint", "ctf_scoreboard_hud", function()

	local localPly = LocalPlayer()

	-- ❌ если игрок не в команде — не показываем HUD
	if not localPly.ctf_team or not IsValid(localPly.ctf_team) then return end

	-- ❌ если вообще никто не играет — не показываем HUD
	local anyInTeam = false
	for _, ply in ipairs(player.GetAll()) do
		if ply.ctf_team and IsValid(ply.ctf_team) then
			anyInTeam = true
			break
		end
	end
	if not anyInTeam then return end

	-- ===== НАСТРОЙКИ РАСПОЛОЖЕНИЯ =====
	local startX = 30
	local startY = ScrH() * 0.18
	local panelWidth = 260
	local gapBetweenTeams = 12
	local yOffset = 0

	local myTeam = localPly.ctf_team

	-- ===== ПЕРЕБОР КОМАНД =====
	for _, flag in ipairs(ents.FindByClass("ctf_flag")) do
		if not flag:GetHasTeam() then continue end

		local teamColor = flag:GetTeamColor():ToColor()
		local teamName = flag:GetTeamName()
		local points = flag:GetPoints()

		-- ===== СПИСОК ИГРОКОВ =====
		local teamPlayers = {}
		for _, ply in ipairs(player.GetAll()) do
			if ply.ctf_team == flag then
				local txt = ply:Nick()
				if ply.ctf_captured then
					txt = txt .. "  🏳"
				end
				table.insert(teamPlayers, txt)
			end
		end

		-- ===== ВЫСОТА ПАНЕЛИ =====
		local panelHeight = 40 + (#teamPlayers * 18) + 10
		if flag == myTeam then
			panelHeight = panelHeight + 22
		end

		local px = startX
		local py = startY + yOffset

		-- ===== ФОН =====
		draw.RoundedBox(8, px, py, panelWidth, panelHeight, Color(20,20,25,220))
		draw.RoundedBox(0, px, py, 6, panelHeight, teamColor)

		-- ===== ЗАГОЛОВОК =====
		draw.SimpleText(teamName, "DermaLarge", px + 12, py + 8, teamColor)
		draw.SimpleText("Очки: "..points, "DermaDefaultBold",
			px + panelWidth - 12, py + 12, Color(230,230,230), TEXT_ALIGN_RIGHT)

		local contentY = py + 36

		-- ===== СТАТУС ФЛАГА (ТОЛЬКО СВОЕЙ КОМАНДЫ) =====
		if flag == myTeam then

			local status = "На базе"
			local statusCol = Color(120,255,140)

			if flag:GetCaptured() then
				status = "Флаг украден"
				statusCol = Color(255,120,120)
			end

			for _, ply in ipairs(player.GetAll()) do
				if ply.ctf_captured == flag then
					status = "Несёт: " .. ply:Nick()
					statusCol = Color(255,210,120)
					break
				end
			end

			draw.SimpleText(status, "DermaDefaultBold", px + 12, contentY, statusCol)
			contentY = contentY + 22
		end

		-- ===== ИГРОКИ =====
		for _, name in ipairs(teamPlayers) do
			draw.SimpleText("• "..name, "DermaDefault", px + 18, contentY, Color(240,240,240))
			contentY = contentY + 18
		end

		yOffset = yOffset + panelHeight + gapBetweenTeams
	end

end)
