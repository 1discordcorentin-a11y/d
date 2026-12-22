-- oink.industries
-- lua source: lua/autorun/spawnmenu.lua

-----------------------------------------------------
if CLIENT then
	surface.CreateFont ('AntiCrash.Font', {
		font = 'roboto',
		size = 30,
		weight = 300,
		extended = true
	})

	local color_white = Color(255,255,255)
	local color_red = Color(190,214,229)
	local color_black = Color(0,0,0,50)

	local delta = 0
	local status = false
	local aliveserver = false
	local planned
	local restartChannel = 'GmodRP.GracefulRestart'
	local crashmenu = {NextRecTimeCheck = 25}

	crashmenu.returns = function()
		if delta <= 0 then
			crashmenu.rectime = CurTime() + crashmenu.NextRecTimeCheck

			http.Fetch("https://api.steampowered.com/ISteamApps/GetServersAtAddress/v0001?addr=" .. game.GetIPAddress() .. "&format=json", function(a)
				local t = util.JSONToTable(a or "")
				if t and t.response.servers and t.response.servers[1] then aliveserver = true print("steam says alive") end
			end)

			if aliveserver then print("retry") RunConsoleCommand('retry') end
		end
	end

	crashmenu.Menu = function()
		if IsValid(crashmenu.Frame) then return end
		crashmenu.rectime = CurTime() + crashmenu.NextRecTimeCheck

		crashmenu.Frame = ui.Create('DFrame')
		crashmenu.Frame:SetSize(475, 125)
		crashmenu.Frame:SetPos(ScrW(), ScrH())
		crashmenu.Frame:MoveTo(0, 0, 0.3, 0, 1)
		crashmenu.Frame:SetTitle('')
		crashmenu.Frame:ShowCloseButton(false)
		crashmenu.Frame.btnMinim:SetVisible(false)
		crashmenu.Frame.btnMaxim:SetVisible(false)

		function crashmenu.Frame:Paint(w, h)
			local title = 'Проверка доступности сервера через'
			local seconds
			if planned then
				local now = RealTime()
				if planned.reconnectAt then
					title = 'Переподключение к серверу'
				elseif now < planned.deadline then
					title = 'Перезапуск сервера через'
					seconds = planned.deadline - now
				else
					seconds = math.max(0, planned.nextProbe - now)
				end
			else
				delta = math.Clamp(crashmenu.rectime - CurTime(), 0, 25)
				seconds = delta
			end
			local pulse = (seconds or 0) % 1 < 0.2 and color_red or color_white
			draw.OutlinedBox(0, 0,w, h , color_black, pulse)
			draw.SimpleText(title, 'AntiCrash.Font', w/2, 10, color_white, TEXT_ALIGN_CENTER)
			if seconds then draw.SimpleText(math.ceil(seconds), 'AntiCrash.Font', w*0.5, 75, pulse, TEXT_ALIGN_CENTER) end
		end
	end

	local function clearRestart()
		if not planned then return end
		planned = nil
		status = false
		if IsValid(crashmenu.Frame) then crashmenu.Frame:Remove() end
	end

	local function reconnect(current)
		current.reconnectAt = RealTime()
		RunConsoleCommand('retry')
	end

	local function probe(current)
		current.checking = true
		local queued = HTTP({
			url = current.url,
			method = 'GET',
			timeout = 4,
			headers = {['Cache-Control'] = 'no-cache'},
			success = function(code, body)
				current.checking = false
				if planned == current and not current.reconnectAt and code == 200 and body == 'ready\n' then
					reconnect(current)
				end
			end,
			failed = function() current.checking = false end,
		})
		if not queued then current.checking = false end
	end

	net.Receive(restartChannel, function(bits)
		local seconds = net.ReadUInt(8)
		if seconds == 0 then
			clearRestart()
			return
		end

		local url = bits > 8 and net.ReadString() or ''
		local token = url:match('^https://media%.gmodrp%.shop/loading%-assets/restart/([0-9a-f]+)%.txt$')
		if not token or #token ~= 32 then url = nil end
		if not planned or planned.url ~= url then planned = {url = url} end
		if planned.reconnectAt then return end

		planned.deadline = RealTime() + seconds
		planned.nextProbe = planned.deadline + (url and 0 or 8)
	end)

	hook.Add('StartCommand', restartChannel, function(ply, command)
		if not planned or ply ~= LocalPlayer() then return end
		command:ClearMovement()
		command:ClearButtons()
		command:SetImpulse(0)
	end)

	hook.Add('Think', restartChannel, function()
		local current = planned
		if not current then return end
		if ui and IsValid(LocalPlayer()) then crashmenu.Menu() end

		local now = RealTime()
		if current.reconnectAt then
			if now - current.reconnectAt >= 8 then clearRestart() end
			return
		end

		local elapsed = now - current.deadline
		if elapsed < 0 then return end
		if not GetTimeoutInfo() then
			if elapsed >= 12 then clearRestart() end
			return
		end

		local fallbackDelay = current.url and 75 or 8
		if elapsed >= fallbackDelay then
			reconnect(current)
		elseif current.url and not current.checking and now >= current.nextProbe then
			current.nextProbe = now + 2.5
			probe(current)
		end
	end)

	timer.Create("crashscreencheck", 1, 0, function()
		if planned then return end
		local istimeout, time = GetTimeoutInfo()
		if status then
			if istimeout and time > 5 then
				crashmenu.returns()
			elseif not istimeout then
				crashmenu.Frame:Remove()
				status = false
			end
		elseif not status and istimeout and time > 5 then
			status = istimeout
			crashmenu.Menu()
			print"open crash"
		end
	end)

	hook.Add('InitPostEntity', 'AntiCrash.InitPostEntity', function()
		RunConsoleCommand('cl_timeout', 9999)
	end)
end


local PREFIX = {Color(255, 178, 75), "[GmodRP] "}

local text = Color(255, 255, 255)
local lime = Color(0, 255, 100)
local orange = Color(255, 180, 10)

local MESSAGES = {
	{text, "Написать жалобу на игрока ", orange, "/report <Сообщение> "},
}

if (SERVER) then
	local CYCLE_TIME = 360

	util.AddNetworkString("AutoChatMessage")
	local curmsg = 1

	timer.Create("AutoChatMessages", CYCLE_TIME, 0, function()
		net.Start("AutoChatMessage")
			net.WriteUInt(curmsg, 16)
		net.Broadcast()

		curmsg = curmsg + 1
		if (curmsg > #MESSAGES) then
			curmsg = 1
		end
	end)
else
	net.Receive("AutoChatMessage", function()
		local t = {}
		table.Add(t, PREFIX)
		table.Add(t, MESSAGES[net.ReadUInt(16)])

		chat.AddText(unpack(t))
	end)
end

--[[
addons/small-shit/lua/autorun/sh_thirdperson.lua
--]]
local third_person_state = false

hook.Add( "HUDShouldDraw", "ThirdPerson.HUDShouldDraw", function( name )
	if name == "CHudCrosshair" then return !third_person_state end
end )

local function check_player_valid()
	local ply = LocalPlayer()
	if not ply:Alive() or ply:IsRagdoll() or ply:InVehicle() then
		return false
	else
		return true
	end
end

hook.Add("CalcView", "ThirdPerson.CalcView", function(ply, pos, angles, fov)
	if ply:GetNWBool("wOS.Fortnite.EmoteEnabled", false) then return end

	if third_person_state and ply:Alive() and not IsValid(ply:GetNWEntity("ScriptedVehicle")) then
		local view = {}
		view.origin = pos-(angles:Forward()*50)-(angles:Right()*-22)-(angles:Up()*5)
		view.angles = angles
		view.fov = fov

		local traceData = {}
		traceData.start = pos
		traceData.endpos = traceData.start + angles:Forward() * -72
		traceData.endpos = traceData.endpos + angles:Right() * 24
		traceData.endpos = traceData.endpos + angles:Up() * 5
		traceData.filter = ply

		local trace = util.TraceLine(traceData)

		pos = trace.HitPos

		if trace.Fraction < 1.0 then
			pos = pos + trace.HitNormal * 5
		end

		view.origin = pos

 		return view

	end
end)

hook.Add("ShouldDrawLocalPlayer", "ThirdPerson.ShouldDrawLocalPlayer", function()
		if third_person_state then return true end
end)

if SERVER then
	util.AddNetworkString("ThirdPerson.Toggle")
else
	net.Receive("ThirdPerson.Toggle", function()
		if not third_person_state then
			third_person_state = true
		else
			third_person_state = false
		end
	end)
end

if(CLIENT) then
	local init = CurTime() or 0
	local key = KEY_F1 // Можно поменять на любую другую кнопку (Ссылка с наименованиями: https://wiki.facepunch.com/gmod/Enums/KEY)

	hook.Add("Think","ThirdPerson_Bind",function()
		if(CurTime() > init + .2 and input.IsKeyDown(key) == true) then
			init = CurTime()
			if not third_person_state then
				third_person_state = true
			else
				third_person_state = false
			end

			LocalPlayer().third_person_state = third_person_state

			hook.Run("ThirdPersonChanged", third_person_state)
		end
	end)
end

--[[
if SERVER then

	hook.Add("ShowHelp", "ThirdPerson.ShowHelp", function(ply)
		net.Start("ThirdPerson.Toggle")
	    net.Send(ply)
	end)
end
]]

PropWhiteList = {
	["Пропы"] = {
		"models/props_wasteland/laundry_dryer002.mdl",

		"models/balloons/balloon_classicheart.mdl",
		"models/balloons/balloon_dog.mdl",
		"models/balloons/balloon_star.mdl",
		"models/hunter/blocks/cube025x025x025.mdl",
		"models/hunter/blocks/cube025x05x025.mdl",
		"models/hunter/blocks/cube025x075x025.mdl",
		"models/hunter/blocks/cube025x125x025.mdl",
		"models/hunter/blocks/cube025x150x025.mdl",
		"models/hunter/blocks/cube025x1x025.mdl",
		"models/hunter/blocks/cube025x2x025.mdl",
		"models/hunter/blocks/cube025x3x025.mdl",
		"models/hunter/blocks/cube025x4x025.mdl",
		"models/hunter/blocks/cube025x5x025.mdl",
		"models/hunter/blocks/cube025x6x025.mdl",
		"models/hunter/blocks/cube025x7x025.mdl",
		"models/hunter/blocks/cube025x8x025.mdl",
		"models/hunter/blocks/cube05x05x025.mdl",
		"models/hunter/blocks/cube05x05x05.mdl",
		"models/hunter/blocks/cube05x075x025.mdl",
		"models/hunter/blocks/cube05x105x05.mdl",
		"models/hunter/blocks/cube05x1x025.mdl",
		"models/hunter/blocks/cube05x1x05.mdl",
		"models/hunter/blocks/cube05x2x025.mdl",
		"models/hunter/blocks/cube05x2x05.mdl",
		"models/hunter/blocks/cube05x3x025.mdl",
		"models/hunter/blocks/cube05x3x05.mdl",
		"models/hunter/blocks/cube05x4x025.mdl",
		"models/hunter/blocks/cube05x4x05.mdl",
		"models/hunter/blocks/cube05x5x025.mdl",
		"models/hunter/blocks/cube05x5x05.mdl",
		"models/hunter/blocks/cube05x6x025.mdl",
		"models/hunter/blocks/cube05x6x05.mdl",
		"models/hunter/blocks/cube05x7x025.mdl",
		"models/hunter/blocks/cube05x7x05.mdl",
		"models/hunter/blocks/cube05x8x025.mdl",
		"models/hunter/blocks/cube05x8x05.mdl",
		"models/hunter/blocks/cube075x075x025.mdl",
		"models/hunter/blocks/cube075x075x075.mdl",
		"models/hunter/blocks/cube075x1x025.mdl",
		"models/hunter/blocks/cube075x2x025.mdl",
		"models/hunter/blocks/cube075x2x075.mdl",
		"models/hunter/blocks/cube075x3x025.mdl",
		"models/hunter/blocks/cube075x4x025.mdl",
		"models/hunter/blocks/cube075x6x025.mdl",
		"models/hunter/blocks/cube075x8x025.mdl",
		"models/hunter/blocks/cube1x150x1.mdl",
		"models/hunter/blocks/cube1x1x025.mdl",
		"models/hunter/blocks/cube1x1x05.mdl",
		"models/hunter/blocks/cube1x1x1.mdl",
		"models/hunter/blocks/cube1x2x025.mdl",
		"models/hunter/blocks/cube1x2x05.mdl",
		"models/hunter/blocks/cube1x3x025.mdl",
		"models/hunter/blocks/cube1x4x025.mdl",
		"models/hunter/blocks/cube1x5x025.mdl",
		"models/hunter/blocks/cube1x6x025.mdl",
		"models/hunter/blocks/cube1x7x025.mdl",
		"models/hunter/blocks/cube1x8x025.mdl",
		"models/hunter/blocks/cube2x2x025.mdl",
		"models/hunter/blocks/cube2x2x05.mdl",
		"models/hunter/blocks/cube2x3x025.mdl",
		"models/hunter/blocks/cube2x4x025.mdl",
		"models/hunter/blocks/cube2x4x05.mdl",
		"models/hunter/blocks/cube2x6x025.mdl",
		"models/hunter/blocks/cube2x8x025.mdl",
		"models/hunter/blocks/cube3x4x025.mdl",
		"models/hunter/blocks/cube3x6x025.mdl",
		"models/hunter/blocks/cube3x8x025.mdl",
		"models/hunter/blocks/cube4x4x025.mdl",
		"models/hunter/geometric/hex025x1.mdl",
		"models/hunter/geometric/hex1x1.mdl",
		"models/hunter/geometric/pent1x1.mdl",
		"models/hunter/geometric/tri1x1eq.mdl",
		"models/hunter/misc/platehole1x1a.mdl",
		"models/hunter/misc/platehole4x4.mdl",
		"models/hunter/misc/shell2x2a.mdl",
		"models/hunter/misc/shell2x2b.mdl",
		"models/hunter/misc/shell2x2c.mdl",
		"models/hunter/misc/shell2x2d.mdl",
		"models/hunter/misc/stair1x1.mdl",
		"models/hunter/plates/plate.mdl",
		"models/hunter/plates/plate025.mdl",
		"models/hunter/plates/plate025x025.mdl",
		"models/hunter/plates/plate025x05.mdl",
		"models/hunter/plates/plate025x075.mdl",
		"models/hunter/plates/plate025x1.mdl",
		"models/hunter/plates/plate025x125.mdl",
		"models/hunter/plates/plate05.mdl",
		"models/hunter/plates/plate05x05.mdl",
		"models/hunter/plates/plate05x075.mdl",
		"models/hunter/plates/plate05x1.mdl",
		"models/hunter/plates/plate05x2.mdl",
		"models/hunter/plates/plate05x3.mdl",
		"models/hunter/plates/plate075.mdl",
		"models/hunter/plates/plate075x075.mdl",
		"models/hunter/plates/plate075x1.mdl",
		"models/hunter/plates/plate075x105.mdl",
		"models/hunter/plates/plate075x2.mdl",
		"models/hunter/plates/plate1.mdl",
		"models/hunter/plates/plate1x1.mdl",
		"models/hunter/plates/plate1x2.mdl",
		"models/hunter/plates/plate1x3.mdl",
		"models/hunter/plates/plate1x4.mdl",
		"models/hunter/plates/plate1x5.mdl",
		"models/hunter/plates/plate1x6.mdl",
		"models/hunter/plates/plate1x7.mdl",
		"models/hunter/plates/plate1x8.mdl",
		"models/hunter/plates/plate2x2.mdl",
		"models/hunter/plates/plate2x3.mdl",
		"models/hunter/plates/plate2x4.mdl",
		"models/hunter/plates/plate2x5.mdl",
		"models/hunter/plates/plate2x6.mdl",
		"models/hunter/plates/plate2x7.mdl",
		"models/hunter/plates/plate2x8.mdl",
		"models/hunter/plates/plate3x3.mdl",
		"models/hunter/plates/plate3x4.mdl",
		"models/hunter/plates/plate3x5.mdl",
		"models/hunter/plates/plate3x6.mdl",
		"models/hunter/plates/plate3x7.mdl",
		"models/hunter/plates/plate3x8.mdl",
		"models/hunter/plates/plate4x4.mdl",
		"models/hunter/plates/plate4x5.mdl",
		"models/props_phx/construct/metal_wire_angle180x2.mdl",
		"models/hunter/plates/plate5x5.mdl",
		"models/hunter/plates/platehole1x1.mdl",
		"models/hunter/plates/platehole1x2.mdl",
		"models/hunter/plates/platehole2x2.mdl",
		"models/hunter/plates/platehole3.mdl",
		"models/hunter/triangles/025x025.mdl",
		"models/hunter/triangles/025x025mirrored.mdl",
		"models/hunter/triangles/05x05.mdl",
		"models/hunter/triangles/05x05mirrored.mdl",
		"models/hunter/triangles/05x05x05.mdl",
		"models/hunter/triangles/075x075.mdl",
		"models/hunter/triangles/075x075mirrored.mdl",
		"models/hunter/triangles/1x05x1.mdl",
		"models/hunter/triangles/1x1.mdl",
		"models/hunter/triangles/1x1mirrored.mdl",
		"models/hunter/triangles/1x1x1.mdl",
		"models/hunter/triangles/1x1x5.mdl",
		"models/hunter/triangles/2x2.mdl",
		"models/hunter/triangles/2x2mirrored.mdl",
		"models/hunter/triangles/3x3.mdl",
		"models/hunter/triangles/3x3mirrored.mdl",
		"models/hunter/triangles/4x4.mdl",
		"models/hunter/triangles/4x4mirrored.mdl",
		"models/hunter/triangles/5x5.mdl",
		"models/hunter/triangles/6x6.mdl",
		"models/hunter/tubes/circle2x2.mdl",
		"models/hunter/tubes/circle2x2b.mdl",
		"models/hunter/tubes/circle2x2c.mdl",
		"models/hunter/tubes/circle2x2d.mdl",
		"models/hunter/tubes/circle4x4.mdl",
		"models/hunter/tubes/circle4x4b.mdl",
		"models/hunter/tubes/circle4x4c.mdl",
		"models/hunter/tubes/circle4x4d.mdl",
		"models/hunter/tubes/tube1x1x1b.mdl",
		"models/hunter/tubes/tube1x1x1c.mdl",
		"models/hunter/tubes/tube1x1x2.mdl",
		"models/hunter/tubes/tube1x1x2b.mdl",
		"models/hunter/tubes/tube1x1x2c.mdl",
		"models/hunter/tubes/tube1x1x3.mdl",
		"models/hunter/tubes/tube1x1x3c.mdl",
		"models/hunter/tubes/tube1x1x4.mdl",
		"models/hunter/tubes/tube1x1x4c.mdl",
		"models/hunter/tubes/tube1x1x4d.mdl",
		"models/hunter/tubes/tube1x1x5.mdl",
		"models/hunter/tubes/tube1x1x5b.mdl",
		"models/hunter/tubes/tube1x1x5c.mdl",
		"models/hunter/tubes/tube1x1x5d.mdl",
		"models/hunter/tubes/tube1x1x6.mdl",
		"models/hunter/tubes/tube1x1x6b.mdl",
		"models/hunter/tubes/tube1x1x6c.mdl",
		"models/hunter/tubes/tube1x1x6d.mdl",
		"models/hunter/tubes/tube1x1x8.mdl",
		"models/hunter/tubes/tube1x1x8b.mdl",
		"models/hunter/tubes/tube1x1x8c.mdl",
		"models/hunter/tubes/tube1x1x8d.mdl",
		"models/hunter/tubes/tube2x2x+.mdl",
		"models/hunter/tubes/tube2x2x025.mdl",
		"models/hunter/tubes/tube2x2x025c.mdl",
		"models/hunter/tubes/tube2x2x05.mdl",
		"models/hunter/tubes/tube2x2x05b.mdl",
		"models/hunter/tubes/tube2x2x05c.mdl",
		"models/hunter/tubes/tube2x2x05d.mdl",
		"models/hunter/tubes/tube2x2x1b.mdl",
		"models/hunter/tubes/tube2x2x1c.mdl",
		"models/hunter/tubes/tube2x2x1d.mdl",
		"models/hunter/tubes/tube2x2x2b.mdl",
		"models/hunter/tubes/tube2x2x2c.mdl",
		"models/hunter/tubes/tube2x2x2d.mdl",
		"models/hunter/tubes/tube2x2x4b.mdl",
		"models/hunter/tubes/tube2x2x4d.mdl",
		"models/hunter/tubes/tube2x2x8b.mdl",
		"models/hunter/tubes/tube2x2x8c.mdl",
		"models/hunter/tubes/tube2x2x8d.mdl",
		"models/hunter/tubes/tube2x2xt.mdl",
		"models/hunter/tubes/tube2x2xta.mdl",
		"models/hunter/tubes/tube2x2xtb.mdl",
		"models/hunter/tubes/tube4x4x05.mdl",
		"models/hunter/tubes/tube4x4x05b.mdl",
		"models/hunter/tubes/tube4x4x05c.mdl",
		"models/hunter/tubes/tube4x4x1.mdl",
		"models/hunter/tubes/tube4x4x1b.mdl",
		"models/hunter/tubes/tube4x4x1c.mdl",
		"models/hunter/tubes/tube4x4x1d.mdl",
		"models/hunter/tubes/tube4x4x1to2x2.mdl",
		"models/hunter/tubes/tube4x4x2b.mdl",
		"models/hunter/tubes/tube4x4x2c.mdl",
		"models/hunter/tubes/tube4x4x2d.mdl",
		"models/hunter/tubes/tubebend1x1x90.mdl",
		"models/hunter/tubes/tubebend1x2x90.mdl",
		"models/hunter/tubes/tubebend1x2x90a.mdl",
		"models/hunter/tubes/tubebend1x2x90b.mdl",
		"models/hunter/tubes/tubebend2x2x90.mdl",
		"models/hunter/tubes/tubebend2x2x90outer.mdl",
		"models/hunter/tubes/tubebend2x2x90square.mdl",
		"models/hunter/tubes/tubebendinsidesquare2.mdl",
		"models/hunter/tubes/tubebendoutsidesquare.mdl",
		"models/hunter/tubes/tubebendoutsidesquare2.mdl",
		"models/items/cs_gift.mdl",
		"models/maxofs2d/camera.mdl",
		"models/maxofs2d/companion_doll.mdl",
		"models/maxofs2d/gm_painting.mdl",
		"models/maxofs2d/hover_propeller.mdl",
		"models/maxofs2d/hover_rings.mdl",
		"models/maxofs2d/motion_sensor.mdl",
		"models/mechanics/articulating/stand.mdl",
		"models/mechanics/gears/gear12x12.mdl",
		"models/mechanics/gears/gear12x12_large.mdl",
		"models/mechanics/gears/gear12x12_small.mdl",
		"models/mechanics/gears/gear12x6.mdl",
		"models/mechanics/gears/gear12x6_large.mdl",
		"models/mechanics/gears/gear12x6_small.mdl",
		"models/mechanics/gears2/pinion_20t1.mdl",
		"models/mechanics/gears2/pinion_20t2.mdl",
		"models/mechanics/gears2/pinion_20t3.mdl",
		"models/mechanics/robotics/d3.mdl",
		"models/mechanics/robotics/i1.mdl",
		"models/mechanics/robotics/stand.mdl",
		"models/mechanics/solid_steel/box_beam_4.mdl",
		"models/mechanics/solid_steel/i_beam_4.mdl",
		"models/mechanics/solid_steel/type_b_2_2.mdl",
		"models/mechanics/solid_steel/type_f_6_4.mdl",
		"models/mechanics/wheels/wheel_speed_72.mdl",
		"models/noesis/donut.mdl",
		-- "models/props_phx/misc/soccerball.mdl",
		"models/phxtended/tri1x1x1.mdl",
		"models/phxtended/tri1x1x1solid.mdl",
		"models/phxtended/tri2x1x2solid.mdl",
		"models/phxtended/tri2x2x2solid.mdl",
		"models/props/cs_assault/acunit02.mdl",
		"models/props/cs_assault/barrelwarning.mdl",
		"models/props/cs_assault/camera.mdl",
		"models/props/cs_assault/chaintrainstationsign.mdl",
		"models/props/cs_assault/dryer_box.mdl",
		"models/props/cs_assault/dryer_box2.mdl",
		"models/props/cs_assault/firehydrant.mdl",
		"models/props/cs_assault/handtruck.mdl",
		"models/props/cs_assault/meter.mdl",
		"models/props/cs_assault/moneypallet.mdl",
		"models/props/cs_assault/moneypallet02.mdl",
		"models/props/cs_assault/noparking.mdl",
		"models/props/cs_assault/nostopssign.mdl",
		"models/props/cs_assault/pylon.mdl",
		"models/props/cs_assault/streetsign01.mdl",
		"models/props/cs_assault/streetsign02.mdl",
		"models/props/cs_assault/trainstationsign.mdl",
		"models/props/cs_assault/ventilationduct01.mdl",
		"models/props/cs_assault/wall_vent.mdl",
		"models/props/cs_havana/gazebo.mdl",
		"models/props/cs_italy/it_mkt_table1.mdl",
		"models/props/cs_italy/it_mkt_table2.mdl",
		"models/props/cs_militia/axe.mdl",
		"models/props/cs_militia/bar01.mdl",
		"models/props/cs_militia/barstool01.mdl",
		"models/props/cs_militia/boxes_frontroom.mdl",
		"models/props/cs_militia/boxes_garage_lower.mdl",
		"models/props/cs_militia/bunkbed.mdl",
		"models/props/cs_militia/caseofbeer01.mdl",
		"models/props/cs_militia/crate_extrasmallmill.mdl",
		"models/props/cs_militia/dryer.mdl",
		"models/props/cs_militia/fencewoodlog01_short.mdl",
		"models/props/cs_militia/fencewoodlog02_short.mdl",
		"models/props/cs_militia/fencewoodlog03_long.mdl",
		"models/props/cs_militia/fertilizer.mdl",
		"models/props/cs_militia/food_stack.mdl",
		"models/props/cs_militia/footlocker01_closed.mdl",
		"models/props/cs_militia/footlocker01_open.mdl",
		"models/props/cs_militia/furnace01.mdl",
		"models/props/cs_militia/furniture_shelf01a.mdl",
		"models/props/cs_militia/gun_cabinet.mdl",
		"models/props/cs_militia/haybale_target.mdl",
		"models/props/cs_militia/haybale_target_02.mdl",
		"models/props/cs_militia/haybale_target_03.mdl",
		"models/props/cs_militia/ladderwood.mdl",
		"models/props/cs_militia/lightfixture01.mdl",
		"models/props/cs_militia/light_shop2.mdl",
		"models/props/cs_militia/mailbox01.mdl",
		"models/props/cs_militia/microwave01.mdl",
		"models/props/cs_militia/militiawindow01.mdl",
		"models/props/cs_militia/militiawindow02_breakable.mdl",
		"models/props/cs_militia/militiawindow02_breakable_frame.mdl",
		"models/props/cs_militia/newspaperstack01.mdl",
		"models/props/cs_militia/oldphone01.mdl",
		"models/props/cs_militia/reloadingpress01.mdl",
		"models/props/cs_militia/reload_scale.mdl",
		"models/props/cs_militia/sawhorse.mdl",
		"models/props/cs_militia/shelves.mdl",
		"models/props/cs_militia/shelves_wood.mdl",
		"models/props/cs_militia/table_kitchen.mdl",
		"models/props/cs_militia/table_shed.mdl",
		"models/props/cs_militia/toilet.mdl",
		"models/props/cs_militia/toothbrushset01.mdl",
		"models/props/cs_militia/urine_trough.mdl",
		"models/props/cs_militia/vent01.mdl",
		"models/props/cs_militia/wndw01.mdl",
		"models/props/cs_militia/wood_bench.mdl",
		"models/props/cs_militia/wood_table.mdl",
		"models/props/cs_office/bookshelf1.mdl",
		"models/props/cs_office/bookshelf2.mdl",
		"models/props/cs_office/bookshelf3.mdl",
		"models/props/cs_office/chair_office.mdl",
		"models/props/cs_office/coffee_mug2.mdl",
		"models/props/cs_office/coffee_mug3.mdl",
		"models/props/cs_office/computer.mdl",
		"models/props/cs_office/computer_case.mdl",
		"models/props/cs_office/computer_mouse.mdl",
		"models/props/cs_office/exit_ceiling.mdl",
		"models/props/cs_office/exit_wall.mdl",
		"models/props/cs_office/file_cabinet1.mdl",
		"models/props/cs_office/file_cabinet1_group.mdl",
		"models/props/cs_office/file_cabinet2.mdl",
		"models/props/cs_office/file_cabinet3.mdl",
		"models/props/cs_office/fire_extinguisher.mdl",
		"models/props/cs_office/offcertificatea.mdl",
		"models/props/cs_office/offcorkboarda.mdl",
		"models/props/cs_office/offinspa.mdl",
		"models/props/cs_office/offinspb.mdl",
		"models/props/cs_office/offinspc.mdl",
		"models/props/cs_office/offinspd.mdl",
		"models/props/cs_office/offinspf.mdl",
		"models/props/cs_office/offinspg.mdl",
		"models/props/cs_office/offpaintinga.mdl",
		"models/props/cs_office/offpaintingb.mdl",
		"models/props/cs_office/offpaintingd.mdl",
		"models/props/cs_office/offpaintinge.mdl",
		"models/props/cs_office/offpaintingf.mdl",
		"models/props/cs_office/offpaintingg.mdl",
		"models/props/cs_office/offpaintingh.mdl",
		"models/props/cs_office/offpaintingi.mdl",
		"models/props/cs_office/offpaintingj.mdl",
		"models/props/cs_office/offpaintingk.mdl",
		"models/props/cs_office/offpaintingl.mdl",
		"models/props/cs_office/offpaintingm.mdl",
		"models/props/cs_office/offpaintingo.mdl",
		"models/props/cs_office/paper_towels.mdl",
		"models/props/cs_office/phone_p1.mdl",
		"models/props/cs_office/phone_p2.mdl",
		"models/props/cs_office/plant01.mdl",
		"models/props/cs_office/plant01_p1.mdl",
		"models/props/cs_office/radio.mdl",
		"models/props/cs_office/shelves_metal.mdl",
		"models/props/cs_office/shelves_metal1.mdl",
		"models/props/cs_office/shelves_metal2.mdl",
		"models/props/cs_office/shelves_metal3.mdl",
		"models/props/cs_office/snowman_body.mdl",
		"models/props/cs_office/snowman_face.mdl",
		"models/props/cs_office/snowman_hat.mdl",
		"models/props/cs_office/snowman_head.mdl",
		"models/props/cs_office/snowman_nose.mdl",
		"models/props/cs_office/sofa.mdl",
		"models/props/cs_office/sofa_chair.mdl",
		"models/props/cs_office/table_coffee.mdl",
		"models/props/cs_office/table_meeting.mdl",
		"models/props/cs_office/trash_can_p.mdl",
		"models/props/cs_office/tv_plasma.mdl",
		"models/props/de_cbble/cb_wndsng16.mdl",
		"models/props/de_chateau/light_chandelier02.mdl",
		"models/props/de_dust/grainbasket01a.mdl",
		"models/props/de_dust/grainbasket01b.mdl",
		"models/props/de_dust/stoneblocks48.mdl",
		"models/props/de_dust/wagon.mdl",
		"models/props/de_inferno/bed.mdl",
		"models/props/de_inferno/bell_large.mdl",
		"models/props/de_inferno/bench_wood.mdl",
		"models/props/de_inferno/churchprop01.mdl",
		"models/props/de_inferno/churchprop02.mdl",
		"models/props/de_inferno/churchprop03.mdl",
		"models/props/de_inferno/churchprop04.mdl",
		"models/props/de_inferno/churchprop05.mdl",
		"models/props/de_inferno/crate_fruit_break.mdl",
		"models/props/de_inferno/crate_fruit_break_p1.mdl",
		"models/props/de_inferno/flower_barrel.mdl",
		"models/props/de_inferno/furniturecouch001a.mdl",
		"models/props/de_inferno/furniture_couch02a.mdl",
		"models/props/de_inferno/hay_bails.mdl",
		"models/props/de_inferno/largebush04.mdl",
		"models/props/de_inferno/largebush06.mdl",
		"models/props/de_inferno/light_fixture.mdl",
		"models/props/de_inferno/light_streetlight.mdl",
		"models/props/de_inferno/picture1.mdl",
		"models/props/de_inferno/picture2.mdl",
		"models/props/de_inferno/picture3.mdl",
		"models/props/de_inferno/potted_plant1.mdl",
		"models/props/de_inferno/potted_plant2.mdl",
		"models/props/de_inferno/pot_big.mdl",
		"models/props/de_inferno/tableantique.mdl",
		"models/props/de_inferno/tv_monitor01.mdl",
		"models/props/de_inferno/wagon.mdl",
		"models/props/de_nuke/cinderblock_stack.mdl",
		"models/props/de_nuke/crate_extrasmall.mdl",
		"models/props/de_nuke/crate_large.mdl",
		"models/props/de_nuke/crate_small.mdl",
		"models/props/de_nuke/emergency_lighta.mdl",
		"models/props/de_nuke/equipment1.mdl",
		"models/props/de_nuke/equipment3a.mdl",
		"models/props/de_nuke/handtruck.mdl",
		"models/props/de_nuke/industriallight01.mdl",
		"models/props/de_nuke/lifepreserver.mdl",
		"models/props/de_nuke/light_red1.mdl",
		"models/props/de_nuke/light_red2.mdl",
		"models/props/de_nuke/nucleartestcabinet.mdl",
		"models/props/de_piranesi/pi_bench.mdl",
		"models/props/de_piranesi/pi_bucket.mdl",
		"models/props/de_piranesi/pi_orrery.mdl",
		"models/props/de_piranesi/pi_sundial.mdl",
		"models/props/de_prodigy/ammo_can_01.mdl",
		"models/props/de_prodigy/ammo_can_02.mdl",
		"models/props/de_prodigy/ammo_can_03.mdl",
		"models/props/de_prodigy/pushcart.mdl",
		"models/props/de_tides/lights_studio.mdl",
		"models/props/de_tides/patio_chair.mdl",
		"models/props/de_tides/patio_chair2.mdl",
		"models/props/de_tides/restaurant_table.mdl",
		"models/props/de_tides/vending_cart.mdl",
		"models/props/de_tides/vending_cart_base.mdl",
		"models/props/de_tides/vending_hat.mdl",
		"models/props/de_tides/vending_tshirt.mdl",
		"models/props/de_tides/vending_turtle.mdl",
		"models/props/de_train/processor_nobase.mdl",
		"models/props_borealis/bluebarrel001.mdl",
		"models/props_borealis/borealis_door001a.mdl",
		"models/props_borealis/door_wheel001a.mdl",
		"models/props_borealis/mooring_cleat01.mdl",
		"models/props_building_details/courtyard_template001c_bars.mdl",
		"models/props_building_details/courtyard_template002c_bars.mdl",
		"models/props_c17/awning001a.mdl",
		"models/props_c17/awning002a.mdl",
		"models/props_c17/bench01a.mdl",
		"models/props_c17/briefcase001a.mdl",
		"models/props_c17/canister01a.mdl",
		"models/props_c17/canister02a.mdl",
		"models/props_c17/cashregister01a.mdl",
		"models/props_c17/chair02a.mdl",
		"models/props_c17/chair_kleiner03a.mdl",
		"models/props_c17/chair_office01a.mdl",
		"models/props_c17/chair_stool01a.mdl",
		"models/props_c17/clock01.mdl",
		"models/props_c17/computer01_keyboard.mdl",
		"models/props_c17/concrete_barrier001a.mdl",
		"models/props_c17/display_cooler01a.mdl",
		"models/props_c17/doll01.mdl",
		"models/props_c17/door01_left.mdl",
		"models/props_c17/door02_double.mdl",
		"models/props_c17/fence01a.mdl",
		"models/props_c17/fence01b.mdl",
		"models/props_c17/fence02a.mdl",
		"models/props_c17/fence02b.mdl",
		"models/props_c17/fence03a.mdl",
		"models/props_c17/frame002a.mdl",
		"models/props_c17/furniturebathtub001a.mdl",
		"models/props_c17/furniturebed001a.mdl",
		"models/props_c17/furniturechair001a.mdl",
		"models/props_c17/furniturecouch001a.mdl",
		"models/props_c17/furniturecouch002a.mdl",
		"models/props_c17/furniturecupboard001a.mdl",
		"models/props_c17/furnituredrawer001a.mdl",
		"models/props_c17/furnituredrawer001a_chunk01.mdl",
		"models/props_c17/furnituredrawer001a_chunk02.mdl",
		"models/props_c17/furnituredrawer001a_chunk03.mdl",
		"models/props_c17/furnituredrawer001a_chunk05.mdl",
		"models/props_c17/furnituredrawer001a_chunk06.mdl",
		"models/props_c17/furnituredrawer002a.mdl",
		"models/props_c17/furnituredrawer003a.mdl",
		"models/props_c17/furnituredresser001a.mdl",
		"models/props_c17/furniturefireplace001a.mdl",
		"models/props_c17/furniturefridge001a.mdl",
		"models/props_c17/furnitureradiator001a.mdl",
		"models/props_c17/furnitureshelf001a.mdl",
		"models/props_c17/furnitureshelf001b.mdl",
		"models/props_c17/furnitureshelf002a.mdl",
		"models/props_c17/furnituresink001a.mdl",
		"models/props_c17/furniturestove001a.mdl",
		"models/props_c17/furnituretable001a.mdl",
		"models/props_c17/furnituretable002a.mdl",
		"models/props_c17/furnituretable003a.mdl",
		"models/props_c17/furnituretoilet001a.mdl",
		"models/props_c17/furniturewashingmachine001a.mdl",
		"models/props_c17/gaspipes006a.mdl",
		"models/props_c17/gate_door01a.mdl",
		"models/props_c17/gate_door02a.mdl",
		"models/props_c17/gravestone_cross001b.mdl",
		"models/props_c17/gravestone_statue001a.mdl",
		"models/props_c17/lamp001a.mdl",
		"models/props_c17/lampshade001a.mdl",
		"models/props_c17/light_cagelight02_on.mdl",
		"models/props_c17/light_floodlight02_off.mdl",
		"models/props_c17/light_magnifyinglamp02.mdl",
		"models/props_c17/lockers001a.mdl",
		"models/props_c17/metalladder001.mdl",
		"models/props_c17/metalladder002.mdl",
		"models/props_c17/metalpot001a.mdl",
		"models/props_c17/metalpot002a.mdl",
		"models/props_c17/oildrum001.mdl",
		"models/props_c17/playgroundslide01.mdl",
		"models/props_c17/playgroundtick-tack-toe_block01a.mdl",
		"models/props_c17/playgroundtick-tack-toe_post01.mdl",
		"models/props_c17/playground_carousel01.mdl",
		"models/props_c17/playground_jungle_gym01a.mdl",
		"models/props_c17/playground_jungle_gym01b.mdl",
		"models/props_c17/playground_teetertoter_seat.mdl",
		"models/props_c17/playground_teetertoter_stan.mdl",
		"models/props_c17/pottery01a.mdl",
		"models/props_c17/pottery02a.mdl",
		"models/props_c17/pottery03a.mdl",
		"models/props_c17/pottery04a.mdl",
		"models/props_c17/pottery05a.mdl",
		"models/props_c17/pottery06a.mdl",
		"models/props_c17/pottery07a.mdl",
		"models/props_c17/pottery08a.mdl",
		"models/props_c17/pottery09a.mdl",
		"models/props_c17/pottery_large01a.mdl",
		"models/props_c17/pulleyhook01.mdl",
		"models/props_c17/shelfunit01a.mdl",
		"models/props_c17/signpole001.mdl",
		"models/props_c17/streetsign001c.mdl",
		"models/props_c17/streetsign002b.mdl",
		"models/props_c17/streetsign003b.mdl",
		"models/props_c17/streetsign004e.mdl",
		"models/props_c17/streetsign004f.mdl",
		"models/props_c17/streetsign005b.mdl",
		"models/props_c17/streetsign005c.mdl",
		"models/props_c17/streetsign005d.mdl",
		"models/props_c17/suitcase001a.mdl",
		"models/props_c17/traffic_light001a.mdl",
		"models/props_c17/trappropeller_lever.mdl",
		"models/props_c17/truss02g.mdl",
		"models/props_c17/truss02h.mdl",
		"models/props_c17/truss03b.mdl",
		"models/props_c17/tv_monitor01.mdl",
		"models/props_c17/utilityconnecter006.mdl",
		"models/props_c17/utilityconnecter006c.mdl",
		"models/props_c17/utilitypole01a.mdl",
		"models/props_c17/woodbarrel001.mdl",
		"models/props_canal/mattpipe.mdl",
		"models/props_combine/breenbust.mdl",
		"models/props_combine/breenchair.mdl",
		"models/props_combine/breenclock.mdl",
		"models/props_combine/breenconsole.mdl",
		"models/props_combine/breendesk.mdl",
		"models/props_combine/breenglobe.mdl",
		"models/props_combine/breenpod.mdl",
		"models/props_combine/breenpod_inner.mdl",
		"models/props_combine/bunker_gun01.mdl",
		"models/props_combine/cell_01_pod.mdl",
		"models/props_combine/cell_01_pod_cheap.mdl",
		"models/props_combine/combinebutton.mdl",
		"models/props_combine/combine_barricade_med01a.mdl",
		"models/props_combine/combine_barricade_med01b.mdl",
		"models/props_combine/combine_barricade_med02a.mdl",
		"models/props_combine/combine_barricade_med02b.mdl",
		"models/props_combine/combine_barricade_med02c.mdl",
		"models/props_combine/combine_barricade_med03b.mdl",
		"models/props_combine/combine_barricade_med04b.mdl",
		"models/props_combine/combine_barricade_short01a.mdl",
		"models/props_combine/combine_barricade_short02a.mdl",
		"models/props_combine/combine_barricade_short03a.mdl",
		"models/props_combine/combine_barricade_tall01a.mdl",
		"models/props_combine/combine_barricade_tall01b.mdl",
		"models/props_combine/combine_barricade_tall03a.mdl",
		"models/props_combine/combine_barricade_tall03b.mdl",
		"models/props_combine/combine_barricade_tall04a.mdl",
		"models/props_combine/combine_barricade_tall04b.mdl",
		"models/props_combine/combine_booth_med01a.mdl",
		"models/props_combine/combine_booth_short01a.mdl",
		"models/props_combine/combine_emitter01.mdl",
		"models/props_combine/combine_fence01a.mdl",
		"models/props_combine/combine_fence01b.mdl",
		"models/props_combine/combine_interface001.mdl",
		"models/props_combine/combine_interface002.mdl",
		"models/props_combine/combine_interface003.mdl",
		"models/props_combine/weaponstripper.mdl",
		"models/props_debris/metal_panel01a.mdl",
		"models/props_debris/metal_panel02a.mdl",
		"models/props_debris/wall001a_base.mdl",
		"models/props_docks/dock01_cleat01a.mdl",
		"models/props_docks/dock01_pole01a_128.mdl",
		"models/props_docks/dock01_pole01a_256.mdl",
		"models/props_industrial/bridge_deck.mdl",
		"models/props_industrial/winch_stern.mdl",
		"models/props_interiors/bathtub01a.mdl",
		"models/props_interiors/furniture_chair01a.mdl",
		"models/props_interiors/furniture_chair03a.mdl",
		"models/props_interiors/furniture_couch01a.mdl",
		"models/props_interiors/furniture_couch02a.mdl",
		"models/props_interiors/furniture_desk01a.mdl",
		"models/props_interiors/furniture_lamp01a.mdl",
		"models/props_interiors/furniture_shelf01a.mdl",
		"models/props_interiors/furniture_vanity01a.mdl",
		"models/props_interiors/pot01a.mdl",
		"models/props_interiors/pot02a.mdl",
		"models/props_interiors/radiator01a.mdl",
		"models/props_interiors/refrigerator01a.mdl",
		"models/props_interiors/refrigeratordoor01a.mdl",
		"models/props_interiors/refrigeratordoor02a.mdl",
		"models/props_interiors/sinkkitchen01a.mdl",
		"models/props_junk/bicycle01a.mdl",
		"models/props_junk/cardboard_box001a.mdl",
		"models/props_junk/cardboard_box001a_gib01.mdl",
		"models/props_junk/cardboard_box001b.mdl",
		"models/props_junk/cardboard_box002a.mdl",
		"models/props_junk/cardboard_box002a_gib01.mdl",
		"models/props_junk/cardboard_box002b.mdl",
		"models/props_junk/cardboard_box003a.mdl",
		"models/props_junk/cardboard_box003a_gib01.mdl",
		"models/props_junk/cardboard_box003b.mdl",
		"models/props_junk/cardboard_box003b_gib01.mdl",
		"models/props_junk/cinderblock01a.mdl",
		"models/props_junk/garbage128_composite001a.mdl",
		"models/props_junk/garbage128_composite001b.mdl",
		"models/props_junk/garbage128_composite001c.mdl",
		"models/props_junk/garbage128_composite001d.mdl",
		"models/props_junk/garbage256_composite001a.mdl",
		"models/props_junk/garbage256_composite001b.mdl",
		"models/props_junk/garbage256_composite002a.mdl",
		"models/props_junk/garbage256_composite002b.mdl",
		"models/props_junk/garbage_bag001a.mdl",
		"models/props_junk/garbage_carboard002a.mdl",
		"models/props_junk/garbage_coffeemug001a.mdl",
		"models/props_junk/garbage_newspaper001a.mdl",
		"models/props_junk/glassjug01.mdl",
		"models/props_junk/harpoon002a.mdl",
		"models/props_junk/metalbucket01a.mdl",
		"models/props_junk/metalbucket02a.mdl",
		"models/props_junk/metalgascan.mdl",
		"models/props_junk/plasticbucket001a.mdl",
		"models/props_junk/pushcart01a.mdl",
		"models/props_junk/ravenholmsign.mdl",
		"models/props_junk/shoe001a.mdl",
		"models/props_junk/shovel01a.mdl",
		"models/props_junk/terracotta01.mdl",
		"models/props_junk/trafficcone001a.mdl",
		"models/props_junk/trashbin01a.mdl",
		"models/props_junk/trashdumpster01a.mdl",
		"models/props_junk/trashdumpster02b.mdl",
		"models/props_junk/wheebarrow01a.mdl",
		"models/props_junk/wood_crate001a.mdl",
		"models/props_junk/wood_crate001a_damaged.mdl",
		"models/props_junk/wood_crate002a.mdl",
		"models/props_junk/wood_pallet001a.mdl",
		"models/props_lab/bewaredog.mdl",
		"models/props_lab/binderblue.mdl",
		"models/props_lab/binderbluelabel.mdl",
		"models/props_lab/bindergraylabel01a.mdl",
		"models/props_lab/bindergraylabel01b.mdl",
		"models/props_lab/bindergreen.mdl",
		"models/props_lab/bindergreenlabel.mdl",
		"models/props_lab/binderredlabel.mdl",
		"models/props_lab/blastdoor001a.mdl",
		"models/props_lab/blastdoor001b.mdl",
		"models/props_lab/blastdoor001c.mdl",
		"models/props_lab/cactus.mdl",
		"models/props_lab/clipboard.mdl",
		"models/props_lab/cornerunit2.mdl",
		"models/props_lab/desklamp01.mdl",
		"models/props_lab/filecabinet02.mdl",
		"models/props_lab/frame002a.mdl",
		"models/props_lab/generatorconsole.mdl",
		"models/props_lab/harddrive01.mdl",
		"models/props_lab/hevplate.mdl",
		"models/props_lab/huladoll.mdl",
		"models/props_lab/kennel_physics.mdl",
		"models/props_lab/lockerdoorleft.mdl",
		"models/props_lab/miniteleport.mdl",
		"models/props_lab/monitor01a.mdl",
		"models/props_lab/monitor01b.mdl",
		"models/props_lab/monitor02.mdl",
		"models/props_lab/partsbin01.mdl",
		"models/props_lab/powerbox02d.mdl",
		"models/props_lab/reciever01a.mdl",
		"models/props_lab/reciever01b.mdl",
		"models/props_lab/reciever_cart.mdl",
		"models/props_lab/securitybank.mdl",
		"models/props_lab/servers.mdl",
		"models/props_lab/teleplatform.mdl",
		"models/props_lab/tpplugholder_single.mdl",
		"models/props_lab/workspace001.mdl",
		"models/props_lab/workspace002.mdl",
		"models/props_lab/workspace003.mdl",
		"models/props_lab/workspace004.mdl",
		"models/props_phx/construct/concrete_barrier00.mdl",
		"models/props_phx/construct/concrete_barrier01.mdl",
		"models/props_phx/construct/glass/glass_angle180.mdl",
		"models/props_phx/construct/glass/glass_angle360.mdl",
		"models/props_phx/construct/glass/glass_angle90.mdl",
		"models/props_phx/construct/glass/glass_curve180x1.mdl",
		"models/props_phx/construct/glass/glass_curve180x2.mdl",
		"models/props_phx/construct/glass/glass_curve90x1.mdl",
		"models/props_phx/construct/glass/glass_curve90x2.mdl",
		"models/props_phx/construct/glass/glass_dome180.mdl",
		"models/props_phx/construct/glass/glass_dome90.mdl",
		"models/props_phx/construct/glass/glass_plate1x1.mdl",
		"models/props_phx/construct/glass/glass_plate1x2.mdl",
		"models/props_phx/construct/glass/glass_plate2x2.mdl",
		"models/props_phx/construct/glass/glass_plate2x4.mdl",
		"models/props_phx/construct/glass/glass_plate4x4.mdl",
		"models/props_phx/construct/metal_angle180.mdl",
		"models/props_phx/construct/metal_angle360.mdl",
		"models/props_phx/construct/metal_angle90.mdl",
		"models/props_phx/construct/metal_dome180.mdl",
		"models/props_phx/construct/metal_dome360.mdl",
		"models/props_phx/construct/metal_dome90.mdl",
		"models/props_phx/construct/metal_plate1.mdl",
		"models/props_phx/construct/metal_plate1x2.mdl",
		"models/props_phx/construct/metal_plate1x2_tri.mdl",
		"models/props_phx/construct/metal_plate1_tri.mdl",
		"models/props_phx/construct/metal_plate2x2.mdl",
		"models/props_phx/construct/metal_plate2x2_tri.mdl",
		"models/props_phx/construct/metal_plate2x4.mdl",
		"models/props_phx/construct/metal_plate2x4_tri.mdl",
		"models/props_phx/construct/metal_plate4x4.mdl",
		"models/props_phx/construct/metal_plate4x4_tri.mdl",
		"models/props_phx/construct/metal_plate_curve.mdl",
		"models/props_phx/construct/metal_plate_curve180.mdl",
		"models/props_phx/construct/metal_plate_curve180x2.mdl",
		"models/props_phx/construct/metal_plate_curve2.mdl",
		"models/props_phx/construct/metal_plate_curve2x2.mdl",
		"models/props_phx/construct/metal_tube.mdl",
		"models/props_phx/construct/metal_tubex2.mdl",
		"models/props_phx/construct/metal_wire1x1.mdl",
		"models/props_phx/construct/metal_wire1x1x1.mdl",
		"models/props_phx/construct/metal_wire1x1x2.mdl",
		"models/props_phx/construct/metal_wire1x1x2b.mdl",
		"models/props_phx/construct/metal_wire1x2.mdl",
		"models/props_phx/construct/metal_wire1x2b.mdl",
		"models/props_phx/construct/metal_wire1x2x2b.mdl",
		"models/props_phx/construct/metal_wire2x2.mdl",
		"models/props_phx/construct/metal_wire2x2b.mdl",
		"models/props_phx/construct/metal_wire2x2x2b.mdl",
		"models/props_phx/construct/metal_wire_angle180x1.mdl",
		"models/props_phx/construct/metal_wire_angle180x2.mdl",
		"models/props_phx/construct/metal_wire_angle90x1.mdl",
		"models/props_phx/construct/metal_wire_angle90x2.mdl",
		"models/props_phx/construct/plastic/plastic_angle_360.mdl",
		"models/props_phx/construct/plastic/plastic_panel1x1.mdl",
		"models/props_phx/construct/plastic/plastic_panel1x2.mdl",
		"models/props_phx/construct/windows/window1x1.mdl",
		"models/props_phx/construct/windows/window1x2.mdl",
		"models/props_phx/construct/windows/window2x2.mdl",
		"models/props_phx/construct/windows/window2x4.mdl",
		"models/props_phx/construct/windows/window4x4.mdl",
		"models/props_phx/construct/windows/window_angle180.mdl",
		"models/props_phx/construct/windows/window_angle360.mdl",
		"models/props_phx/construct/windows/window_angle90.mdl",
		"models/props_phx/construct/windows/window_curve180x1.mdl",
		"models/props_phx/construct/windows/window_curve180x2.mdl",
		"models/props_phx/construct/windows/window_curve90x1.mdl",
		"models/props_phx/construct/windows/window_curve90x2.mdl",
		"models/props_phx/empty_barrel.mdl",
		"models/props_phx/games/chess/board.mdl",
		"models/props_phx/games/chess/black_bishop.mdl",
		"models/props_phx/games/chess/black_dama.mdl",
		"models/props_phx/games/chess/black_king.mdl",
		"models/props_phx/games/chess/black_knight.mdl",
		"models/props_phx/games/chess/black_pawn.mdl",
		"models/props_phx/games/chess/black_queen.mdl",
		"models/props_phx/games/chess/black_rook.mdl",
		"models/props_phx/games/chess/white_bishop.mdl",
		"models/props_phx/games/chess/white_dama.mdl",
		"models/props_phx/games/chess/white_king.mdl",
		"models/props_phx/games/chess/white_knight.mdl",
		"models/props_phx/games/chess/white_pawn.mdl",
		"models/props_phx/games/chess/white_queen.mdl",
		"models/props_phx/games/chess/white_rook.mdl",
		"models/props_phx/misc/fender.mdl",
		"models/props_phx/misc/t_light_head.mdl",
		"models/props_phx/rt_screen.mdl",
		"models/props_rooftop/satellitedish02.mdl",
		"models/props_rooftop/sign_letter02_e002.mdl",
		"models/props_rooftop/sign_letter02_k002.mdl",
		"models/props_rooftop/sign_letter02_rus1002.mdl",
		"models/props_rooftop/sign_letter_f001b.mdl",
		"models/props_rooftop/sign_letter_h001.mdl",
		"models/props_rooftop/sign_letter_m001.mdl",
		"models/props_rooftop/sign_letter_t001.mdl",
		"models/props_rooftop/sign_letter_u001b.mdl",
		"models/props_trainstation/benchoutdoor01a.mdl",
		"models/props_trainstation/bench_indoor001a.mdl",
		"models/props_trainstation/payphone001a.mdl",
		"models/props_trainstation/tracksign02.mdl",
		"models/props_trainstation/tracksign07.mdl",
		"models/props_trainstation/tracksign08.mdl",
		"models/props_trainstation/tracksign09.mdl",
		"models/props_trainstation/tracksign10.mdl",
		"models/props_trainstation/traincar_seats001.mdl",
		"models/props_trainstation/trainstation_arch001.mdl",
		"models/props_trainstation/trainstation_clock001.mdl",
		"models/props_trainstation/trainstation_post001.mdl",
		"models/props_trainstation/trashcan_indoor001a.mdl",
		"models/props_trainstation/trashcan_indoor001b.mdl",
		"models/props_vehicles/carparts_door01a.mdl",
		"models/props_vehicles/carparts_tire01a.mdl",
		"models/props_wasteland/barricade001a.mdl",
		"models/props_wasteland/barricade002a.mdl",
		"models/props_wasteland/buoy01.mdl",
		"models/props_wasteland/cafeteria_table001a.mdl",
		"models/props_wasteland/controlroom_chair001a.mdl",
		"models/props_wasteland/controlroom_desk001a.mdl",
		"models/props_wasteland/controlroom_desk001b.mdl",
		"models/props_wasteland/controlroom_filecabinet001a.mdl",
		"models/props_wasteland/controlroom_filecabinet002a.mdl",
		"models/props_wasteland/controlroom_monitor001a.mdl",
		"models/props_wasteland/dockplank01b.mdl",
		"models/props_wasteland/exterior_fence001a.mdl",
		"models/props_wasteland/exterior_fence001b.mdl",
		"models/props_wasteland/exterior_fence002a.mdl",
		"models/props_wasteland/exterior_fence002b.mdl",
		"models/props_wasteland/exterior_fence002c.mdl",
		"models/props_wasteland/exterior_fence002d.mdl",
		"models/props_wasteland/exterior_fence003a.mdl",
		"models/props_wasteland/exterior_fence003b.mdl",
		"models/props_wasteland/interior_fence001a.mdl",
		"models/props_wasteland/interior_fence001b.mdl",
		"models/props_wasteland/interior_fence001c.mdl",
		"models/props_wasteland/interior_fence001d.mdl",
		"models/props_wasteland/interior_fence001e.mdl",
		"models/props_wasteland/interior_fence001g.mdl",
		"models/props_wasteland/interior_fence002a.mdl",
		"models/props_wasteland/interior_fence002b.mdl",
		"models/props_wasteland/interior_fence002c.mdl",
		"models/props_wasteland/interior_fence002d.mdl",
		"models/props_wasteland/interior_fence002e.mdl",
		"models/props_wasteland/interior_fence002f.mdl",
		"models/props_wasteland/interior_fence003a.mdl",
		"models/props_wasteland/interior_fence003b.mdl",
		"models/props_wasteland/interior_fence003d.mdl",
		"models/props_wasteland/interior_fence003e.mdl",
		"models/props_wasteland/interior_fence003f.mdl",
		"models/props_wasteland/kitchen_counter001a.mdl",
		"models/props_wasteland/kitchen_counter001b.mdl",
		"models/props_wasteland/kitchen_counter001c.mdl",
		"models/props_wasteland/kitchen_counter001d.mdl",
		"models/props_wasteland/kitchen_shelf001a.mdl",
		"models/props_wasteland/kitchen_shelf002a.mdl",
		"models/props_wasteland/laundry_basket001.mdl",
		"models/props_wasteland/laundry_cart001.mdl",
		"models/props_wasteland/laundry_cart002.mdl",
		"models/props_wasteland/laundry_washer003.mdl",
		"models/props_wasteland/light_spotlight01_lamp.mdl",
		"models/props_wasteland/prison_bedframe001b.mdl",
		"models/props_wasteland/prison_celldoor001a.mdl",
		"models/props_wasteland/prison_celldoor001b.mdl",
		"models/props_wasteland/prison_cellwindow002a.mdl",
		"models/props_wasteland/prison_heater001a.mdl",
		"models/props_wasteland/prison_lamp001c.mdl",
		"models/props_wasteland/prison_shelf002a.mdl",
		"models/props_wasteland/prison_sink001a.mdl",
		"models/props_wasteland/prison_toilet01.mdl",
		"models/props_wasteland/speakercluster01a.mdl",
		"models/props_wasteland/wood_fence01a.mdl",
		"models/props_wasteland/wood_fence02a.mdl",
		"models/gibs/hgibs.mdl",
		"models/hunter/blocks/cube1x4x05.mdl",
		"models/hunter/blocks/cube1x6x05.mdl",
		"models/hunter/blocks/cube2x6x05.mdl",
		"models/hunter/blocks/cube3x3x025.mdl",
		"models/hunter/blocks/cube3x3x05.mdl",
		"models/hunter/blocks/cube4x4x05.mdl",
		"models/hunter/blocks/cube4x6x025.mdl",
		"models/hunter/blocks/cube4x6x05.mdl",
		"models/hunter/blocks/cube6x6x05.mdl",
		"models/hunter/misc/stair1x1outside.mdl",
		"models/hunter/plates/plate4x6.mdl",
		"models/hunter/plates/plate4x7.mdl",
		"models/hunter/plates/plate4x8.mdl",
		"models/hunter/plates/plate5x8.mdl",
		"models/hunter/plates/plate7x7.mdl",
		"models/hunter/plates/plate7x8.mdl",
		"models/hunter/plates/plate8x8.mdl",
		"models/hunter/plates/tri2x1.mdl",
		"models/hunter/triangles/1x05x05.mdl",
		"models/hunter/triangles/1x1x1carved025.mdl",
		"models/hunter/triangles/1x1x2.mdl",
		"models/hunter/triangles/1x1x3.mdl",
		"models/hunter/triangles/1x1x4.mdl",
		"models/hunter/triangles/2x2x2.mdl",
		"models/hunter/triangles/3x2x2.mdl",
		"models/maxofs2d/light_tubular.mdl",
		"models/mechanics/gears2/pinion_40t3.mdl",
		"models/mechanics/gears2/pinion_80t3.mdl",
		"models/mechanics/robotics/a2.mdl",
		"models/mechanics/robotics/a3.mdl",
		"models/mechanics/robotics/a4.mdl",
		"models/phxtended/bar1x.mdl",
		"models/phxtended/bar2x.mdl",
		"models/phxtended/tri1x1x2solid.mdl",
		"models/phxtended/trieq1x1x2solid.mdl",
		"models/props/cs_assault/duct.mdl",
		"models/props/cs_assault/floodlight01.mdl",
		"models/props/cs_assault/stoplight.mdl",
		"models/props/cs_assault/wirespout.mdl",
		"models/props/cs_militia/couch.mdl",
		"models/props/cs_militia/refrigerator01.mdl",
		"models/props/cs_militia/sheetrock_leaning.mdl",
		"models/props/cs_militia/stove01.mdl",
		"models/props/cs_militia/television_console01.mdl",
		"models/props/cs_office/coffee_mug.mdl",
		"models/props/cs_office/computer_caseb.mdl",
		"models/props/cs_office/computer_keyboard.mdl",
		"models/props/cs_office/crates_indoor.mdl",
		"models/props/cs_office/crates_outdoor.mdl",
		"models/props/cs_office/trash_can.mdl",
		"models/props_c17/pulleywheels_small01.mdl",
		"models/props_c17/tools_wrench01a.mdl",
		"models/props_c17/trappropeller_engine.mdl",
		"models/props_docks/channelmarker_gib01.mdl",
		"models/props_interiors/elevatorshaft_door01a.mdl",
		"models/props_junk/ibeam01a.mdl",
		"models/props_junk/metal_paintcan001a.mdl",
		"models/props_junk/propanecanister001a.mdl",
		"models/props_junk/sawblade001a.mdl",
		"models/props_lab/harddrive02.mdl",
		"models/props_lab/keypad.mdl",
		"models/props_phx/construct/plastic/plastic_panel1x3.mdl",
		"models/props_phx/construct/plastic/plastic_panel1x4.mdl",
		"models/props_phx/construct/plastic/plastic_panel2x2.mdl",
		"models/props_phx/construct/plastic/plastic_panel4x4.mdl",
		"models/props_trainstation/ceiling_arch001a.mdl",
		"models/props_trainstation/mount_connection001a.mdl",
		"models/props_vehicles/carparts_wheel01a.mdl",
		"models/props_vehicles/tire001a_tractor.mdl",
		"models/props_wasteland/controlroom_storagecloset001a.mdl",
		"models/props_wasteland/panel_leverhandle001a.mdl",
		"models/xqm/panel360.mdl"
	}
}

if SERVER then
	hook.Add("PlayerSpawnProp","PropList", function( ply, mdl)
		if ply:IsBanned() or ply:IsArrested() then return false end
		if ply:IsSuperAdmin() then return true end
		if not rp.CheckPropLimit(ply) then return false end
		//if !ply:HasAccess("q") then
		if ply:HasConfigAccess("event_props") or ( eventmenu and eventmenu.IsEventer( ply ) ) or ( ply:GetNetVar( 'mb_products' ) or {} )['propexpand'] then return true end
			for k, v in pairs( PropWhiteList ) do
				if istable( v ) and table.HasValue( v, mdl ) then
					return true
				end
			end
			ply:ChatPrint( "Этого пропа нет в списке разрешенных!" )
			return false
		//end
	end)
end

