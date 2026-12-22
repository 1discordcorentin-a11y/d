-- oink.industries
-- lua source: addons/script_badmin/lua/ba/plugins/managment.lua
term.Add('AdminFrozePlayer', '# заморозил #.')
term.Add('AdminUnfrozePlayer', '# разморозил #.')
term.Add('AdminUnmutedPlayer', '# снял затычку с #.')
term.Add('AdminUnmutedYou', '# снял с вас затычку.')
term.Add('YouAreUnmuted', 'С вас сняли затычку.')
term.Add('AdminMutedPlayer', '# выдал затычку # на #.')
term.Add('AdminMutedYou', '# выдал вам затычку на #.')
term.Add('MuteMissingTime', 'Ошибка: укажите правильно время.')
term.Add('AdminUnmutedPlayerChat', '# снял затычку чата с #.')
term.Add('AdminUnmutedYouChat', '# снял с вас затычку чата.')
term.Add('YouAreUnmutedChat', 'Вам снова доступен чат.')
term.Add('AdminMutedPlayerChat', '# выдал затычку чата # на #.')
term.Add('AdminMutedYouChat', '# выдал вам затычку чата на #.')
term.Add('AdminUnmutedPlayerVoice', '# снял затычку микрофона с #.')
term.Add('AdminUnmutedYouVoice', '# снял с вас затычку микрофона.')
term.Add('YouAreUnmutedVoice', 'Вам снова доступен микрофон.')
term.Add('AdminMutedPlayerVoice', '# выдал затычку микрофона # на #.')
term.Add('AdminMutedYouVoice', '# выдал вам затычку микрофона на #.')
term.Add('AdminIsSpectating', '# находится в режиме наблюдения!')
term.Add('SpectateTargInvalid', 'Выберите доступного игрока!')

-------------------------------------------------
-- Freeze
-------------------------------------------------
ba.cmd.Create('Freeze', function(pl, args)
	if not args.target:Alive() then
		args.target:Spawn()
	end

	if args.target:InVehicle() then
		args.target:ExitVehicle()
	end

	if not args.target:IsFrozen() then
		args.target:Freeze(true)
		ba.notify_staff(term.Get('AdminFrozePlayer'), pl, args.target)
	else
		args.target:Freeze(false)
		ba.notify_staff(term.Get('AdminUnfrozePlayer'), pl, args.target)
	end
end)
:AddParam('player_entity', 'target')
:SetFlag('M')
:SetHelp('Замораживает/Размораживает игрока. Пример: /freeze (ник)')
:SetIcon('icon16/lock.png')

-------------------------------------------------
-- Mute
-------------------------------------------------
ba.cmd.Create('Mute', function(pl, args)
	if (not args.time) and args.target:IsChatMuted() or args.target:IsVoiceMuted() then
		args.target:UnChatMute()
		args.target:UnVoiceMute()
		ba.notify_staff(term.Get('AdminUnmutedPlayer'), pl, args.target)
		ba.notify(args.target, term.Get('AdminUnmutedYou'), pl)
	elseif args.time and (not args.target:IsChatMuted() or not args.target:IsVoiceMuted()) then
		args.target:ChatMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmuted'))
		end)
		args.target:VoiceMute(args.time)
		ba.notify_staff(term.Get('AdminMutedPlayer'), pl, args.target, args.raw.time)
		ba.notify(args.target, term.Get('AdminMutedYou'), pl, args.raw.time)
	else
		ba.notify_err(pl, term.Get('MuteMissingTime'))
	end
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time', 'optional')
:SetFlag('M')
:SetHelp('Затыкает игроку чат и микрофон. Пример: /mute (ник) (срок)')
:SetIcon('icon16/sound.png')

-------------------------------------------------
-- Mute Chat
-------------------------------------------------
ba.cmd.Create('MuteChat', function(pl, args)
	if (not args.time) and args.target:IsChatMuted() then
		args.target:UnChatMute()
		ba.notify_staff(term.Get('AdminUnmutedPlayerChat'), pl, args.target)
		ba.notify(args.target, term.Get('AdminUnmutedYouChat'), pl)
	elseif args.time and (not args.target:IsChatMuted()) then
		args.target:ChatMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmutedChat'))
		end)
		ba.notify_staff(term.Get('AdminMutedPlayerChat'), pl, args.target, args.raw.time)
		ba.notify(args.target, term.Get('AdminMutedYouChat'), pl, args.raw.time)
	else
		ba.notify_err(pl, term.Get('MuteMissingTime'))
	end
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time', 'optional')
:SetFlag('M')
:SetHelp('Затыкает игроку чат. Пример: /mutechat (ник) (срок)')
:SetIcon('icon16/sound.png')

-------------------------------------------------
-- Mute Voice
-------------------------------------------------
ba.cmd.Create('MuteVoice', function(pl, args)
	if (not args.time) and args.target:IsVoiceMuted() then
		args.target:UnVoiceMute()
		ba.notify_staff(term.Get('AdminUnmutedPlayerVoice'), pl, args.target)
		ba.notify(args.target, term.Get('AdminUnmutedYouVoice'), pl)
	elseif args.time and (not args.target:IsVoiceMuted()) then
		args.target:VoiceMute(args.time, function()
			ba.notify(args.target, term.Get('YouAreUnmutedVoice'))
		end)
		ba.notify_staff(term.Get('AdminMutedPlayerVoice'), pl, args.target, args.raw.time)
		ba.notify(args.target, term.Get('AdminMutedYouVoice'), pl, args.raw.time)
	else
		ba.notify_err(pl, term.Get('MuteMissingTime'))
	end
end)
:AddParam('player_entity', 'target')
:AddParam('time', 'time', 'optional')
:SetFlag('M')
:SetHelp('Затыкает игроку микрофон. Пример: /mutevoice (ник) (срок)')
:SetIcon('icon16/sound.png')

-------------------------------------------------
-- Spectate
-------------------------------------------------
term.Add('AdminIsSpectating', '# в настоящее время наблюдает за кем-то!')
term.Add('SpectateTargInvalid', 'Необходимо выбрать действительную цель!')

local specPlayers = {}
local handleSpectate;

-- clientside FAdmin
if CLIENT then
	FSpectate = {}

	local stopSpectating, startFreeRoam
	FSpectate.isSpectating = false
	local specEnt
	local thirdperson = true
	local isRoaming = false
	local roamPos
	local roamVelocity = Vector(0)
	local thirdPersonDistance = 100

	function FSpectate.getSpecEnt()
		if FSpectate.isSpectating and not isRoaming then
			return IsValid(specEnt) and specEnt or nil
		else
			return nil
		end
	end
	surface.CreateFont("UiBold", {
		size = 16,
		weight = 800,
		antialias = true,
		shadow = false,
		font = "Verdana"
	})

	local function getThirdPersonPos(ent)
		local aimvector = LocalPlayer():GetAimVector()
		local startPos = ent:IsPlayer() and ent:GetShootPos() or ent:LocalToWorld(ent:OBBCenter())
		local endpos = startPos - aimvector * thirdPersonDistance

		local tracer = {
			start = startPos,
			endpos = endpos,
			filter = specEnt
		}

		local trace = util.TraceLine(tracer)

		return trace.HitPos + trace.HitNormal * 10
	end

	local view = {}
	local function getCalcView()
		if not isRoaming then
			if thirdperson then
				view.origin = getThirdPersonPos(specEnt)
				view.angles = LocalPlayer():EyeAngles()
			else
				view.origin = specEnt:IsPlayer() and specEnt:GetShootPos() or specEnt:LocalToWorld(specEnt:OBBCenter())
				view.angles = specEnt:IsPlayer() and specEnt:EyeAngles() or specEnt:GetAngles()
			end

			roamPos = view.origin
			view.drawviewer = false

			return view
		end

		view.origin = roamPos
		view.angles = LocalPlayer():EyeAngles()
		view.drawviewer = true

		return view
	end

	local function specCalcView(ply, origin, angles, fov)
		if not IsValid(specEnt) and not isRoaming then
			startFreeRoam()
			return
		end
		view = getCalcView()
		if IsValid(specEnt) then
			if specEnt:GetNoDraw() then
				specEnt.isNoDrawed = true
			end
			specEnt:SetNoDraw(not thirdperson)
		end
		return view
	end

	local function findNearestObject()
		local aimvec = LocalPlayer():GetAimVector()
		local fromPos = not isRoaming and IsValid(specEnt) and specEnt:EyePos() or roamPos
		local lookingAt = util.QuickTrace(fromPos, aimvec * 5000, LocalPlayer())
		local ent = lookingAt.Entity
		if IsValid(ent) then return ent end
		local foundPly, foundDot = nil, 0
		for _, ply in ipairs(player.GetAll()) do
			if not IsValid(ply) or ply == LocalPlayer() then continue end
			local pos = ply:GetShootPos()
			local dot = (pos - fromPos):GetNormalized():Dot(aimvec)
			if dot < 0.97 then continue end
			if dot < foundDot then continue end

			local trace = util.QuickTrace(fromPos, pos - fromPos, ply)

			if trace.Hit then continue end

			foundPly, foundDot = ply, dot
		end

		return foundPly
	end

	local function spectateLookingAt()
		local obj = findNearestObject()

		if not IsValid(obj) then return end

		isRoaming = false
		specEnt = obj

		net.Start("FSpectateTarget")
			net.WriteEntity(obj)
		net.SendToServer()
	end

	local keysDown = {}
	local function specBinds(ply, bind, pressed)
		local key = input.LookupBinding(bind)

		if bind == "+jump" then
			stopSpectating()
			return true
		elseif bind == "+reload" and pressed then
			local pos = getCalcView().origin - Vector(0, 0, 64)
			RunConsoleCommand("FTPToPos", string.format("%d, %d, %d", pos.x, pos.y, pos.z),
				string.format("%d, %d, %d", roamVelocity.x, roamVelocity.y, roamVelocity.z))
			stopSpectating()
		elseif bind == "+attack" and pressed then
			if not isRoaming then
				startFreeRoam()
			else
				spectateLookingAt()
			end
			return true
		elseif bind == "+attack2" and pressed then
			if isRoaming then
				roamPos = roamPos + LocalPlayer():GetAimVector() * 500
				return true
			end
			thirdperson = not thirdperson

			return true
		elseif isRoaming and not LocalPlayer():KeyDown(IN_USE) then
			local keybind = string.lower(string.match(bind, "+([a-z A-Z 0-9]+)") or "")
			if not keybind or keybind == "use" or keybind == "showscores" or string.find(bind, "messagemode") then return end

			keysDown[keybind:upper()] = pressed

			return true
		elseif not isRoaming and thirdperson and (key == "MWHEELDOWN" or key == "MWHEELUP") then
			thirdPersonDistance = thirdPersonDistance + 10 * (key == "MWHEELDOWN" and 1 or -1)
		end
	end

	local function fadminmenushow()
		if isRoaming then
			FAdmin.ScoreBoard.ChangeView("Main")
		elseif IsValid(specEnt) and specEnt:IsPlayer() then
			FAdmin.ScoreBoard.ChangeView("Main")
			FAdmin.ScoreBoard.ChangeView("Player", specEnt)
		end
	end


	local LineMat = Material("cable/new_cable_lit")
	local linesToDraw = {}
	local function lookingLines()
		if not linesToDraw[0] then return end
		render.SetMaterial(LineMat)
		cam.Start3D(view.origin, view.angles)
			for i = 0, #linesToDraw, 3 do
				render.DrawBeam(linesToDraw[i], linesToDraw[i + 1], 4, 0.01, 10, linesToDraw[i + 2])
			end
		cam.End3D()
	end
	local function gunpos(ply)
		local wep = ply:GetActiveWeapon()
		if not IsValid(wep) then return ply:EyePos() end
		local att = wep:GetAttachment(1)
		if not att then return ply:EyePos() end
		return att.Pos
	end

	local function specThink()
		local ply = LocalPlayer()

		local pls = player.GetAll()
		local lastPly = 0
		local skip = 0
		for i = 0, #pls - 1 do
			local p = pls[i + 1]
			if not IsValid(p) then continue end
			if not isRoaming and p == specEnt and not thirdperson then skip = skip + 3 continue end

			local tr = p:GetEyeTrace()
			local sp = gunpos(p)

			local pos = i * 3 - skip

			linesToDraw[pos] = tr.HitPos
			linesToDraw[pos + 1] = sp
			linesToDraw[pos + 2] = team.GetColor(p:Team())
			lastPly = i
		end

		for i = #linesToDraw, lastPly * 3 + 3, -1 do linesToDraw[i] = nil end

		if not isRoaming or keysDown["USE"] then return end

		local roamSpeed = 1000
		local aimVec = ply:GetAimVector()
		local direction
		local frametime = RealFrameTime()

		if keysDown["FORWARD"] then
			direction = aimVec
		elseif keysDown["BACK"] then
			direction = -aimVec
		end

		if keysDown["MOVELEFT"] then
			local right = aimVec:Angle():Right()
			direction = direction and (direction - right):GetNormalized() or -right
		elseif keysDown["MOVERIGHT"] then
			local right = aimVec:Angle():Right()
			direction = direction and (direction + right):GetNormalized() or right
		end

		if keysDown["SPEED"] then
			roamSpeed = 2500
		elseif keysDown["WALK"] or keysDown["DUCK"] then
			roamSpeed = 300
		end

		roamVelocity = (direction or Vector(0, 0, 0)) * roamSpeed

		roamPos = roamPos + roamVelocity * frametime
	end

	local uiForeground, uiBackground = Color(240, 240, 255, 255), Color(20, 20, 20, 120)
	local red = Color(255, 0, 0, 255)
	local function drawHelp()
		local scrHalfH = math.floor(ScrH() / 2)
		draw.WordBox(2, 10, scrHalfH, "Left click: (Un)select player to spectate", "UiBold", uiBackground, uiForeground)
		draw.WordBox(2, 10, scrHalfH + 20, isRoaming and "Right click: quickly move forwards" or "Right click: toggle thirdperson", "UiBold", uiBackground, uiForeground)
		draw.WordBox(2, 10, scrHalfH + 40, "Jump: Stop spectating", "UiBold", uiBackground, uiForeground)
		draw.WordBox(2, 10, scrHalfH + 60, "Reload: Stop spectating and teleport", "UiBold", uiBackground, uiForeground)

		if FAdmin then
			draw.WordBox(2, 10, scrHalfH + 80, "Opening FAdmin's menu while spectating a player", "UiBold", uiBackground, uiForeground)
			draw.WordBox(2, 10, scrHalfH + 100, "\twill open their page!", "UiBold", uiBackground, uiForeground)
		end


		local target = findNearestObject()
		local pls = player.GetAll()
		for i = 1, #pls do
			local ply = pls[i]
			if not IsValid(ply) then continue end
			if not isRoaming and ply == specEnt then continue end

			local pos = ply:GetShootPos():ToScreen()
			if not pos.visible then continue end

			local x, y = pos.x, pos.y

			draw.RoundedBox(2, x, y - 6, 12, 12, team.GetColor(ply:Team()))
			draw.WordBox(2, x, y - 66, ply:Nick(), "UiBold", uiBackground, uiForeground)
			draw.WordBox(2, x, y - 46, "Health: " .. ply:Health(), "UiBold", uiBackground, uiForeground)
			draw.WordBox(2, x, y - 26, ply:GetUserGroup(), "UiBold", uiBackground, uiForeground)
		end

		if not isRoaming then return end

		if not IsValid(target) then return end

		local center = target:LocalToWorld(target:OBBCenter())
		local eyeAng = EyeAngles()
		local rightUp = eyeAng:Right() * 16 + eyeAng:Up() * 36
		local topRight = (center + rightUp):ToScreen()
		local bottomLeft = (center - rightUp):ToScreen()

		draw.RoundedBox(12, bottomLeft.x, bottomLeft.y, math.max(20, topRight.x - bottomLeft.x), topRight.y - bottomLeft.y, red)
		draw.WordBox(2, bottomLeft.x, bottomLeft.y + 12, "Left click to spectate!", "UiBold", uiBackground, uiForeground)
	end

	startFreeRoam = function()
		roamPos = FSpectate.isSpectating and roamPos or LocalPlayer():GetShootPos()

		if IsValid(specEnt) then
			if specEnt:IsPlayer() then
				roamPos = thirdperson and getThirdPersonPos(specEnt) or specEnt:GetShootPos()
			end
			if specEnt:GetNoDraw() then
				specEnt:SetNoDraw(false)
				specEnt.isNoDrawed = true
			end
			
		end

		specEnt = nil
		isRoaming = true
		keysDown = {}
	end

	local function startSpectate(um)
		isRoaming = net.ReadBool()
		specEnt = net.ReadEntity()
		specEnt = IsValid(specEnt) and specEnt or nil

		if isRoaming then
			startFreeRoam()
		end

		FSpectate.isSpectating = true
		keysDown = {}

		hook.Add("CalcView", "FSpectate", specCalcView)
		hook.Add("PlayerBindPress", "FSpectate", specBinds)
		hook.Add("ShouldDrawLocalPlayer", "FSpectate", function() return isRoaming or thirdperson end)
		hook.Add("Think", "FSpectate", specThink)
		hook.Add("HUDPaint", "FSpectate", drawHelp)
		hook.Add("FAdmin_ShowFAdminMenu", "FSpectate", fadminmenushow)
		hook.Add("RenderScreenspaceEffects", "FSpectate", lookingLines)

		timer.Create("FSpectatePosUpdate", 0.5, 0, function()
			if not isRoaming then return end

			--[[ local rank = LocalPlayer( ):GetRankTable( )
			if !rank:HasAdminModeImmunity( ) and LocalPlayer( ):Team( ) != TEAM_ADMIN then
				stopSpectating( )
				return
			end--]]

			RunConsoleCommand("_FSpectatePosUpdate", roamPos.x, roamPos.y, roamPos.z)
		end)
	end
	net.Receive("FSpectate", startSpectate)

	stopSpectating = function()
		if !FSpectate.isSpectating then return end

		hook.Remove("CalcView", "FSpectate")
		hook.Remove("PlayerBindPress", "FSpectate")
		hook.Remove("ShouldDrawLocalPlayer", "FSpectate")
		hook.Remove("Think", "FSpectate")
		hook.Remove("HUDPaint", "FSpectate")
		hook.Remove("FAdmin_ShowFAdminMenu", "FSpectate")
		hook.Remove("RenderScreenspaceEffects", "FSpectate")

		timer.Remove("FSpectatePosUpdate")

		if IsValid(specEnt) then
			specEnt:SetNoDraw(false)
			if specEnt.isNoDrawed then
				specEnt:SetNoDraw(true)
			end
		end

		RunConsoleCommand("FSpectate_StopSpectating")
		FSpectate.isSpectating = false
	end
	concommand.Add("_fspectate_stop", stopSpectating)
else -- serverside FAdmin
	util.AddNetworkString("FSpectate")
	util.AddNetworkString("FSpectateTarget")

	FSpectate = {}

	local FSpectating = {}
	for _, ply in ipairs(player.GetHumans()) do
		FSpectating[ply] = ply.FSpectating
	end

	local function clearInvalidSpectators()
		for ply, _ in pairs(FSpectating) do
			if not IsValid(ply) then
				FSpectating[ply] = nil
			end
		end
	end

	local function startSpectating(ply, target)
		if not ply:HasFlag( "p" ) then return end
		clearInvalidSpectators()

		ply.FSpectatingEnt = target
		ply.FSpectating = true
		FSpectating[ply] = true

		ply:ExitVehicle()

		net.Start("FSpectate")
			net.WriteBool(target == nil)
			if IsValid(ply.FSpectatingEnt) then
				net.WriteEntity(ply.FSpectatingEnt)
			end
		net.Send(ply)

		local targetText = IsValid(target) and target:IsPlayer() and (target:Nick() .. " (" .. target:SteamID() .. ")") or IsValid(target) and "an entity" or ""
		ply:ChatPrint("You are now spectating " .. targetText)
		hook.Call("FSpectate_start", nil, ply, target)
	end
	FSpectate.startSpectating = startSpectating

	net.Receive("FSpectateTarget", function(_, ply)
		if not ply:HasFlag( "p" ) then return end
		if not ply.FSpectating then return end

		startSpectating(ply, net.ReadEntity())
	end)

	local function TPToPos(ply, cmd, args)
		if not ply:HasFlag( "p" ) then return end
		if not ply.FSpectating then return end

		local x, y, z = string.match(args[1] or "", "([-0-9\\.]+),%s?([-0-9\\.]+),%s?([-0-9\\.]+)")
		local vx, vy, vz = string.match(args[2] or "", "([-0-9\\.]+),%s?([-0-9\\.]+),%s?([-0-9\\.]+)")
		local pos = Vector(tonumber(x), tonumber(y), tonumber(z))
		local vel = Vector(tonumber(vx or 0), tonumber(vy or 0), tonumber(vz or 0))

		if not args[1] or not x or not y or not z then return end

		ply:SetPos(pos)

		if vx and vy and vz then ply:SetVelocity(vel) end
		hook.Call("FTPToPos", nil, ply, pos)
	end
	concommand.Add("FTPToPos", TPToPos)

	local function SpectateVisibility(ply, viewEnt)
		if not ply.FSpectating then return end

		if IsValid(ply.FSpectatingEnt) then
			AddOriginToPVS(ply.FSpectatingEnt:IsPlayer() and ply.FSpectatingEnt:GetShootPos() or ply.FSpectatingEnt:GetPos())
		end

		if ply.FSpectatePos then
			AddOriginToPVS(ply.FSpectatePos)
		end
	end
	hook.Add("SetupPlayerVisibility", "FSpectate", SpectateVisibility)

	local function setSpectatePos(ply, cmd, args)
		if not ply:HasFlag( "p" ) then return end
		if not ply.FSpectating or not args[3] then return end

		local x, y, z = tonumber(args[1] or 0), tonumber(args[2] or 0), tonumber(args[3] or 0)

		ply.FSpectatePos = Vector(x, y, z)

		ply.FSpectatingEnt = nil
	end
	concommand.Add("_FSpectatePosUpdate", setSpectatePos)

	local function endSpectate(ply, cmd, args)
		if not ply:HasFlag( "p" ) then return end
		if not ply.FSpectating then return end

		ply.FSpectatingEnt = nil
		ply.FSpectating = nil
		ply.FSpectatePos = nil
		FSpectating[ply] = nil
		hook.Call("FSpectate_stop", nil, ply)
	end
	concommand.Add("FSpectate_StopSpectating", endSpectate)

	hook.Add( "OnAdminModeToggled", "FSpectate", function( ply, mode )
		if !mode then
			endSpectate( ply )
			ply:ConCommand( "_fspectate_stop" )
		end
	end )

	hook.Add( "OnPlayerChangedTeam", "FSpectate", function( ply, last )
		if ply.FSpectating then
			endSpectate( ply )
			ply:ConCommand( "_fspectate_stop" )
		end
	end )

	local voiceDistance = 302500
	local function playerVoice(listener, talker)
		if not FSpectating[listener] then return end

		local canHearLocal, surround = GAMEMODE:PlayerCanHearPlayersVoice(listener, talker)

		if canHearLocal then
			return canHearLocal, surround
		end

		local FSpectatingEnt = listener.FSpectatingEnt
		if not IsValid(FSpectatingEnt) or not FSpectatingEnt:IsPlayer() then
			local spectatePos = IsValid(FSpectatingEnt) and FSpectatingEnt:GetPos() or listener.FSpectatePos
			if not spectatePos then return end

			return spectatePos:DistToSqr(talker:GetPos()) < voiceDistance, surround
		end

		if FSpectatingEnt == talker then
			return true, surround
		end

		local canHear = GAMEMODE:PlayerCanHearPlayersVoice(FSpectatingEnt, talker)

		return canHear, surround
	end
	hook.Add("PlayerCanHearPlayersVoice", "FSpectate", playerVoice)

	local function playerSay(talker, message)
		local talkerName = talker:Nick()
		local msg = string.sub( message, 1, 120 )

		for _, ply in ipairs(player.GetAll()) do
			if ply == talker or not ply.FSpectating then continue end

			local shootPos = talker:GetShootPos()
			local FSpectatingEnt = ply.FSpectatingEnt
			if
				ply:GetShootPos():DistToSqr(shootPos) > 62500 and
				(
					ply.FSpectatePos and shootPos:DistToSqr(ply.FSpectatePos) <= 360000 or

					(IsValid(FSpectatingEnt) and FSpectatingEnt:IsPlayer() and
					shootPos:DistToSqr(FSpectatingEnt:GetShootPos()) <= 90000) or

					(IsValid(FSpectatingEnt) and not FSpectatingEnt:IsPlayer() and
					talker:GetPos():DistToSqr(FSpectatingEnt:GetPos()) <= 90000
					)
				) then

				net.Start( "chat_Local" )
					net.WritePlayer( talker )
					net.WriteString( msg )
				net.Send( ply )
				return
			end
		end
	end
	hook.Add("PlayerSay", "FSpectate", playerSay)
end

ba.cmd.Create('Spectate', function(pl, args)
	if not pl:IsServerStaff() and pl:GetImmunity() < 19 and pl:Team() ~= TEAM_ADMIN then
		pl:ChatPrint("В РП професси можно следить только с ранга stcurator")
		return
	end

	if FSpectate and FSpectate.startSpectating then
		FSpectate.startSpectating( pl, args.target )
	else

		if (not pl:Alive()) then
			pl:Spawn()
		end

		if pl:InVehicle() then
			pl:ExitVehicle()
		end

		if (args.target ~= nil) and args.target:GetBVar('Spectating') then
			ba.notify_err(pl, term.Get('AdminIsSpectating'), args.target)
		elseif (args.target ~= nil) then
			if (!pl:GetBVar('Spectating')) then
				pl:SetBVar('PreSpectatePos', pl:GetPos())
				local preSpecWeapons = {}

				for _, wep in ipairs(pl:GetWeapons()) do
					preSpecWeapons[#preSpecWeapons + 1] = wep:GetClass()
				end
				pl:SetBVar('PreSpectateWeapons', preSpecWeapons)

				pl:StripWeapons()
				pl:Flashlight(false)
				pl:Spectate(OBS_MODE_IN_EYE)

				pl:SetBVar('Spectating', true)
				pl:SetNetVar('Spectating', true)

				specPlayers[#specPlayers + 1] = {pl = pl, targ = args.target}
			else
				local patchedtable = false
				for k, v in ipairs(specPlayers) do
					if (v.pl == pl) then
						v.targ = args.target
						patchedtable = true
						break
					end
				end

				if (!patchedtable) then
					ErrorNoHalt("Couldn't find the admin's spectate table. This SHOULD NOT HAPPEN.")
					ba.notify_err(pl, "Случилось что-то необычное. Попробуй еще раз.")
					pl:SetBVar('Spectating', nil)
					return
				end
			end

			pl:SpectateEntity(args.target)
		elseif pl:GetBVar('Spectating') then
			pl:SetBVar('Spectating', nil)
		else
			ba.notify_err(pl, term.Get('SpectateTargInvalid'))
		end
	end
end)
:AddParam('player_entity_silent', 'target', 'optional')
:SetFlag('p')
:SetHelp('Следить')
:AddAlias('spec')
:SetIcon('icon16/eye.png')

hook.Add('PlayerDeath', 'UnSpectateAdmin', function(pl)
	if pl:GetBVar('Spectating') then
		pl:SetBVar('Spectating', nil)
	end
end)

if (CLIENT) then
	hook.Add('HUDShouldDraw', 'ba.HUDShouldDraw', function(name, pl)
		if (name == 'PlayerDisplay') and IsValid(pl) and pl:GetNetVar('Spectating') then return false end -- Use this for your gamemode or whatever.
	end)
else
	handleSpectate = function()
		for i=#specPlayers, 1, -1 do
			local v = specPlayers[i]
			if not v.pl:IsValid() or not v.targ:IsValid() or not v.pl:GetBVar('Spectating') then
				table.remove(specPlayers, i)
				if not v.pl:IsValid() then return end

				local pos = util.FindEmptyPos(v.pl:GetBVar('PreSpectatePos'))

				v.pl:SetNetVar('Spectating', nil)
				v.pl:SetBVar('Spectating', nil)
				v.pl:UnSpectate()
				v.pl:Spawn()
				v.pl:SetPos(pos)

				for _, wep in ipairs(v.pl:GetBVar('PreSpectateWeps') or {}) do
					v.pl:Give(wep)
				end
				continue
			end
			v.pl:SetPos(v.targ:EyePos())
		end
	end
	hook.Add('Think', 'ba.HandleSpectate', handleSpectate)
	hook.Add("canChangeJob","ba.Spectate", function( ply )
		if ply:GetBVar('Spectating') then
			return false
		end
	end)
	hook.Add("playerCanChangeTeam","ba.Spectate", function( ply )
		if ply:GetBVar('Spectating') then
			ply:ChatPrint( "Нельзя менять профессию пока вы следите за кем-то" )
			return false
		end
	end)

end

nw.Register 'Spectating'
	:Write(net.WriteBool)
	:Read(net.ReadBool)
	:SetPlayer()


