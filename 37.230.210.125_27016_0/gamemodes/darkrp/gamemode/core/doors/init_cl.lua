-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/doors/init_cl.lua



local IsValid 		= IsValid
local ipairs 		= ipairs
local LocalPlayer 	= LocalPlayer
local Angle 		= Angle
local Vector 		= Vector

local ents_FindInSphere 		= ents.FindInSphere
local util_TraceLine 			= util.TraceLine
local draw_SimpleText 	= draw.SimpleText
local team_GetColor 			= team.GetColor
local team_GetName 				= team.GetName
local cam_Start3D2D 			= cam.Start3D2D
local cam_End3D2D 				= cam.End3D2D
local surface_SetDrawColor 		= surface.SetDrawColor
local surface_SetMaterial 		= surface.SetMaterial
local surface_DrawTexturedRect 	= surface.DrawTexturedRect

local color_white 	= ui.col.White:Copy()
local color_black 	= ui.col.Black:Copy()
local color_green 	= ui.col.Green:Copy()

local off_vec 		= Vector(0,0,17.5)
local off_ang 		= Angle(0,90,90)

local doorcache 	= {}

timer.Create('rp.RefreshDoorCache', 0.5, 0, function()
	if IsValid(LocalPlayer()) then
		local count = 0
		doorcache 	= {}
		for k, ent in ipairs(ents_FindInSphere(LocalPlayer():GetPos(), 350)) do
			if IsValid(ent) and ent:IsDoor() and (ent:IsPropertyOwnable() or ent:IsPropertyOwned() or ent:IsPropertyTeamOwned() or ent:IsPropertyHotelOwned()) then
				count = count + 1
				doorcache[count] = ent
			end
		end
	end
end)

local h = 0
local a = 255

-- [fastrp] Обводка 8 смещениями вместо SimpleTextOutlined(…, 2): тот рисует
-- текст 25 раз на строку. Выглядит так же.
local OUTLINE = {{-2,-2},{0,-2},{2,-2},{-2,0},{2,0},{-2,2},{0,2},{2,2}}
local function drawtext(text, color)
	color.a = a
	color_black.a = a
	for i = 1, 8 do
		local o = OUTLINE[i]
		draw_SimpleText(text, '3d2d', o[1], h + o[2], color_black, 1, 1)
	end
	local _, th = draw_SimpleText(text, '3d2d', 0, h, color, 1, 1)
	h = h + th
end

-- [fastrp] Командная/отельная дверь — из статичного rp.cfg.Doors, кэш по ID
-- (раньше два обхода конфига с table.HasValue на дверь каждый кадр).
local doorinfo = {}
local function doorInfo(ent)
	local id = ent:GetDoorID()
	local c = doorinfo[id]
	if not c then
		c = {team = false, hotel = false}
		for _, v in pairs(rp.cfg.Doors) do
			if table.HasValue(v.MapIDs, id) then
				c.team = v.Teams ~= nil
				c.hotel = (v.Hotel == true)
			end
		end
		doorinfo[id] = c
	end
	return c
end

local function drawCoOwners(ent, more)
	local co = ent:DoorGetCoOwners()
	if co == nil then return end
	for k, c in ipairs(co) do
		if IsValid(c) then
			drawtext(c:Name(), c:GetJobColor())
		end
		if k >= 4 then
			drawtext('еще ' .. (#co - 4) .. ' ' .. more, color_white)
			break
		end
	end
end

local trace = {}
hook('PostDrawTranslucentRenderables', 'rp.doors.PostDrawOpaqueRenderables', function(depth, sky)
	-- [fastrp] Проход 3D-неба и depth-проход: дверей там нет (было 2 вызова за кадр)
	if depth or sky then return end

	local lp = LocalPlayer()
	local lpos = lp:GetPos()
	for _, ent in ipairs(doorcache) do
		if IsValid(ent) and ent:InView() then
			h = 0
			a = (122500 - ent:GetPos():DistToSqr(lpos)) / 350

			local lw = ent:LocalToWorld(ent:OBBCenter())
			lw.z = lw.z + 17.5

			trace.start = lpos + lp:OBBCenter()
			trace.endpos = lw
			trace.filter = lp
			local tr = util_TraceLine(trace)

			if (tr.Entity == ent) and (lw:DistToSqr(tr.HitPos) < 65) then
				local info = doorInfo(ent)
				cam_Start3D2D(tr.HitPos + tr.HitNormal, tr.HitNormal:Angle() + off_ang, .03)
					if (ent:GetPropertyName() ~= nil) then
						drawtext(ent:GetPropertyName(), ent:GetPropertyColor() or color_white)
					end

					if not info.hotel then
						if ent:DoorIsOwnable() and not info.team then
							drawtext('F2 - Арендовать', color_white)
							drawtext('' .. rp.FormatMoney(lp:Wealth(rp.cfg.DoorCostMin, rp.cfg.DoorCostMax) * ent:GetNWInt("PriceMultiplier")), color_green)
						elseif (not ent:DoorIsOwnable()) then
							-- Group Own
							if (ent:DoorGetGroup() ~= nil) then
								drawtext(ent:DoorGetGroup(), rp.teamDoors[ent:DoorGetGroup()].Color)
							end

							local owner = ent:DoorGetOwner()
							-- Org
							if ent:IsPropertyOrgOwned() and IsValid(owner) and (owner:GetOrg() ~= nil) then
								local org = owner:GetOrg()
								local banner = rp.orgs.GetBanner(org)
								if banner then
									surface_SetDrawColor(255,255,255)
									surface_SetMaterial(banner)
									surface_DrawTexturedRect(-320,-720,640,640)
								end
								drawtext(org, owner:GetOrgColor())
							end

							-- Team Own
							if (ent:DoorGetTeam() ~= nil) then
								drawtext(team_GetName(ent:DoorGetTeam()), team_GetColor(ent:DoorGetTeam()))
							end
							-- Owner
							if IsValid(owner) then
								drawtext(owner:Name(), owner:GetJobColor())
							end
							-- Co-Owners
							drawCoOwners(ent, 'совладельцев.')
						end
					else
						drawtext("Жильцы:", color_white)
						drawCoOwners(ent, 'жильцов.')
					end
				cam_End3D2D()
			end
		end
	end
end)

