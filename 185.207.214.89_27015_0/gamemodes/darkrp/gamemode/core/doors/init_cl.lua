-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/doors/init_cl.lua
local IsValid 		= IsValid
local ipairs 		= ipairs
local LocalPlayer 	= LocalPlayer
local Angle 		= Angle

local ents_FindInSphere 		= ents.FindInSphere
local util_TraceLine 			= util.TraceLine
local surface_SetFont 			= surface.SetFont
local surface_GetTextSize 		= surface.GetTextSize
local surface_SetTextColor 		= surface.SetTextColor
local surface_SetTextPos 		= surface.SetTextPos
local surface_DrawText 			= surface.DrawText
local math_ceil 				= math.ceil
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

local off_ang 		= Angle(0,90,90)

local doorcache = {}
local door_teamown = {}

timer.Create('rp.RefreshDoorCache', 0.5, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local count = 0
	door_teamown = {}
	for _, ent in ipairs(ents_FindInSphere(ply:GetPos(), 350)) do
		if IsValid(ent) and ent:IsDoor() and ent:GetPropertyInfo() then
			ent.PressKeyText = 'Открыть/Закрыть'
			count = count + 1
			doorcache[count] = ent

			door_teamown[ent] = ent:IsPropertyTeamOwned()
		end
	end
	for i = count + 1, #doorcache do doorcache[i] = nil end
end)

local OUTLINE = {}
do
	local steps = ( 2 * 2 ) / 3
	if ( steps < 1 ) then steps = 1 end
	for _x = -2, 2, steps do
		for _y = -2, 2, steps do
			OUTLINE[#OUTLINE + 1] = { _x, _y }
		end
	end
end
local OUTLINE_COUNT = #OUTLINE

local metrics, metrics_count = {}, 0
local function Measure(text)
	local m = metrics[text]
	if m then return m[1], m[2] end

	surface_SetFont('3d2d')
	local w, th = surface_GetTextSize(text)
	if metrics_count >= 512 then
		metrics, metrics_count = {}, 0
	end
	metrics_count = metrics_count + 1
	metrics[text] = { w, th }
	return w, th
end

local h = 0
local a = 255
local function drawtext(text, color)
	text = tostring(text)

	local w, th = Measure(text)
	local hw = w / 2

	surface_SetFont('3d2d')
	surface_SetTextColor(color_black.r, color_black.g, color_black.b, a)
	for i = 1, OUTLINE_COUNT do
		local o = OUTLINE[i]
		surface_SetTextPos(math_ceil(o[1] - hw), math_ceil(h + o[2]))
		surface_DrawText(text)
	end

	surface_SetTextColor(color.r, color.g, color.b, a)
	surface_SetTextPos(math_ceil(0 - hw), math_ceil(h))
	surface_DrawText(text)

	h = h + th
end

local prices, priceCount = {}, 0
local function formatPrice(value)
	local text = prices[value]
	if text then return text end

	text = tostring(rp.FormatMoney(value))
	if priceCount >= 256 then
		prices, priceCount = {}, 0
	end
	priceCount = priceCount + 1
	prices[value] = text
	return text
end

local material_locked = WebMaterial('sup/gui/generic/locked.png')
local material_unlocked = WebMaterial('sup/gui/generic/unlocked.png')

local function drawLockedInfo(isLocked)

	draw.RoundedBox(20, -42, -89, 84, 84, isLocked and ui.col.DarkRed or ui.col.DarkGreen)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(isLocked and material_locked or material_unlocked)
	surface_DrawTexturedRect(-32, -79, 64, 64)
end

local flagURLs = {}
local function flagURL(flag)
	local url = flagURLs[flag]
	if not url then
		url = "https://i.imgur.com/" .. flag .. ".png"
		flagURLs[flag] = url
	end
	return url
end

local function drawCoOwners(coowners, suffix)
	if not coowners then return end
	for i, co in ipairs(coowners) do
		if IsValid(co) then
			drawtext(co:Name(), co:GetJobColor())
		end
		if i >= 4 then
			drawtext('еще ' .. (#coowners - 4) .. suffix, color_white)
			break
		end
	end
end

local trace = {}
hook('PostDrawTranslucentRenderables', 'rp.doors.PostDrawTranslucentRenderables', function(depth, sky, sky3d)
	if depth or sky or sky3d or #doorcache == 0 then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local pos = ply:GetPos()
	trace.start = EyePos()
	trace.filter = ply

	for _, ent in ipairs(doorcache) do
		local property = IsValid(ent) and ent:GetPropertyInfo()
		if not property then continue end

		local dist = ent:GetPos():DistToSqr(pos)
		if dist >= 122500 then continue end
		h = 0
		a = math.Clamp((122500 - dist) / 350, 0, 255)

		local center = ent:OBBCenter()
		if ent:GetModel() == 'models/props_c17/door02_double.mdl' then center.y = center.y * 0.625 end
		local world = ent:LocalToWorld(center)
		world.z = world.z + 17.5
		trace.endpos = world
		local tr = util_TraceLine(trace)
		if tr.Entity ~= ent then continue end

		cam_Start3D2D(tr.HitPos + tr.HitNormal, tr.HitNormal:Angle() + off_ang, .03)
			local name = ent:GetPropertyName()
			local named = name ~= nil and name ~= ''
			if named then
				drawtext(name, ent:GetPropertyColor() or color_white)
				drawLockedInfo(ent:IsDoorLocked())
			end

			if ent:IsPropertyHotelOwned() then
				drawtext("Жильцы:", color_white)
				drawCoOwners(ent:DoorGetCoOwners(), ' жильцов.')
			else
				local ownable = ent:DoorIsOwnable()
				if ownable and not door_teamown[ent] then
					if not named then drawLockedInfo(ent:IsDoorLocked()) end
					local price = ply:Wealth(rp.cfg.DoorCostMin, rp.cfg.DoorCostMax) * property.DoorCount
					drawtext(formatPrice(price), color_green)
					drawtext('Нажмите F2 для аренды', color_white)
				elseif not ownable then
					local group = ent:DoorGetGroup()
					if group then
						drawtext(group, rp.teamDoors[group].Color)
					end

					local doorTeam = ent:DoorGetTeam()
					if doorTeam then
						drawtext(team_GetName(doorTeam), team_GetColor(doorTeam))
					end

					local owner = ent:DoorGetOwner()
					if IsValid(owner) then
						drawtext(owner:Name(), owner:GetJobColor())
						local org = owner.GetOrg and owner.GetOrgData and owner:GetOrg() and owner:GetOrgData()
						local flag = type(org) == 'table' and type(org.Flag) == 'string' and org.Flag
						if flag and flag ~= '' then
							local material = surface.GetWeb(flagURL(flag))
							if material and not material:IsError() then
								surface_SetDrawColor(color_white.r, color_white.g, color_white.b, a)
								surface_SetMaterial(material)
								surface_DrawTexturedRect(-256, -660, 512, 512)
							end
						end
					end
					drawCoOwners(ent:DoorGetCoOwners(), ' совладельцев.')
				end
			end
		cam_End3D2D()
	end
end)

