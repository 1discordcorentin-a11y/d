-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/turfs/cl_turfs.lua
local scores, contested
local id
local time
local zone, custom // area name 
local red = table.Copy(DankUI.Red)
local blue = Color(50, 50, 149)
local get_team, get_color
local nlr_enabled = true

function Turfs.HasActive() 
	return zone
end

function Turfs.IsTurfNLRCountdownVisible()
	return scores != nil && nlr_enabled && (NLR.Time - CurTime()) > 0
end

local function FindLeadingGang(gang_scores)
    local highest = 0
    local top_gang
    for k, v in pairs(gang_scores) do
        if v >= highest then
            top_gang = k
            highest = v
        end
    end
    return top_gang, highest
end

local function FindGangThatsSecond(leader)
    local scores2 = table.Copy(scores)
    scores2[leader] = nil
    return FindLeadingGang(scores2)
end

local function TurfTypeLabel()
	if !id then return nil end
	local reg = Turfs.Registered[id]
	if reg && reg.display_name && reg.display_name != "" then
		return reg.display_name
	end
	return id
end

local function AddHUDHook()
    hook.Add("HUDPaint", "Turf.Scores", function()
		local top = 0
		local typeLbl = TurfTypeLabel()
		if typeLbl then
			surface.SetFont("dank_ui.small")
			local _, labelH = surface.GetTextSize(typeLbl)
			draw.SimpleTextOutlined(typeLbl, "dank_ui.small", ScrW() * 0.5, 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
			top = 2 + labelH + 8
		end
        if contested then
            draw.RoundedBox(0, ScrW() * 0.25, top, ScrW() * 0.5, 25, red)
            draw.SimpleTextOutlined("CONTESTED", "dank_ui.small", ScrW() * 0.25 + ScrW() * 0.25, top + 2.5, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)           
        else 
            local gang, score = FindLeadingGang(scores)
			if !gang then return end
            draw.RoundedBox(0, ScrW() * 0.25, top, ScrW() * 0.5, 25, get_color(gang))
            draw.SimpleTextOutlined(gang .. ": " .. score, "dank_ui.small", ScrW() * 0.25 + ScrW() * 0.25, top + 2.5, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)

            if table.Count(scores) < 2 then return end

			local t = get_team(LocalPlayer())
            if gang != t and scores[t] then
                local your_score = scores[t]
                draw.RoundedBox(0, ScrW() * 0.3, top + 25, ScrW() * 0.4, 25, get_color(t))
                draw.SimpleTextOutlined(t .. ": " .. your_score, "dank_ui.small", ScrW() * 0.25 + ScrW() * 0.25, top + 27.5, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
            end
            
            if gang == t then
                local gang_2nd, score_2nd = FindGangThatsSecond(gang)
                draw.RoundedBox(0, ScrW() * 0.3, top + 25, ScrW() * 0.4, 25, get_color(gang_2nd))
                draw.SimpleTextOutlined(gang_2nd .. ": " .. score_2nd, "dank_ui.small", ScrW() * 0.25 + ScrW() * 0.25, top + 27.5, color_white, TEXT_ALIGN_CENTER, nil, 1, color_black)
            end
        end

		if !nlr_enabled || (NLR.Time - CurTime()) <= 0 then return end
        draw.SimpleTextOutlined("NLR: " .. math.Round(NLR.Time - CurTime()), "dank_ui.small", ScrW() / 2, ScrH(), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, Color(200, 50, 50))
    end)
end
hook.Remove("HUDPaint", "Turf.Scores")

local function Notify(msg)
    local pnl = vgui.Create("DPanel")
    pnl:SetSkin("material_dark")
    local lbl = DankUI.CreateLabel(pnl, msg, "dank_ui.medium")
    pnl:SetSize(lbl:GetWide() + 60, 75)
    lbl:Center()
    pnl:SetAlpha(245)

    pnl:MoveTo(ScrW() / 2 - pnl:GetWide() / 2, 0, 0.25, 0, -1, function()
        pnl:MoveTo(ScrW() + pnl:GetWide(), 0, 0.25, 6, -1, function()
            pnl:Remove()
        end)   
    end)
end

net.Receive("Turf.End", function()
	local winner = net.ReadString()
	if winner != "" then
		Notify(winner .. " have won the turf war!")
	else
		Notify("There is no winner due to not enough participation!")
	end
    hook.Remove("HUDPaint", "Turf.Scores")
    timer.Remove("Camo.Remove")
    scores = nil
	id = nil
	zone = nil
	time = nil
	custom = nil
end)

net.Receive("Turf.Scores", function()
	local new_id = net.ReadString()
    if !scores then
        AddHUDHook()
        timer.Create("Camo.Remove", 2, 0, function()
            if Camo.IsEnabled(LocalPlayer()) then
                RunConsoleCommand("_disable_camo")
            end
        end)
    end
	if new_id != id then
		get_team = Turfs.Registered[new_id].get_team
		get_color = Turfs.Registered[new_id].get_color
		id = new_id
	end
    scores = net.ReadTable()
    contested = net.ReadBool()
    if Cloud.DevMode then
        -- scores["fake gang"] = 29
    end
end)

net.Receive("Turf.Notify", function()
    local msg = net.ReadString()
    Notify(msg)
end)

net.Receive("Turf.Start", function()
	zone = net.ReadString()
	if net.ReadBit() == 1 then
		if LocalPlayer():isTerrorist() || LocalPlayer():isCP() then
			Notify("Terrorists are taking over " .. zone .. "!")
		end
	else
		nlr_enabled = net.ReadBool()
		if nlr_enabled then
			Notify("Gang turf battle started at " .. zone .. "!")
		else
			Notify("[No NLR] Gang turf battle started at " .. zone .. "!")
		end
	end
	custom = net.ReadBool()
	time = CurTime()
end)

local red = Color(255, 0, 0, 50) 
local cache = {}
local dist_cache = {}
hook.Add( "PostDrawTranslucentRenderables", "Turf.Zone", function( bDepth, bSkybox )
	if ( bSkybox ) then return end

	if !zone then return end

	local cache_id = custom && (zone .. time) || zone

	local zone_pos = (!custom && Turfs.Spots[zone] && Turfs.Spots[zone][zone] && Turfs.Spots[zone][zone].enclosed) || Cloud.Zone.MapAreas[zone]
	if !dist_cache[cache_id] then
		dist_cache[cache_id] = Vector(zone_pos.x1 + (zone_pos.x2 - zone_pos.x1) / 2, zone_pos.y1 + (zone_pos.y2 - zone_pos.y1) / 2, zone_pos.z1 + 50)
	end
	//render.DrawSphere(dist_cache[zone], 500, 30, 30, red)

	if LocalPlayer():GetPos():DistToSqr(dist_cache[cache_id]) > 20000000 then return end

	if Cloud.DevMode then
		cache[cache_id] = nil
	end

	local is_cached = custom && cache[cache_id] || !custom && cache[cache_id]

	if !is_cached then
		cache[cache_id] = {}
		local z = !custom && Turfs.Spots[zone] && Turfs.Spots[zone][zone] && Turfs.Spots[zone][zone].line_z 
			|| custom && Turfs.Spots[zone] && Turfs.Spots[zone].line_z 
			|| zone_pos.z1 + 50

		local vector1 = Vector(zone_pos.x1, zone_pos.y1, z)
		local vector2 = Vector(zone_pos.x2, zone_pos.y1, vector1.z)
		table.insert(cache[cache_id], {vector1, vector2})

		vector1 = Vector(zone_pos.x1, zone_pos.y1, z)
		vector2 = Vector(zone_pos.x1, zone_pos.y2, vector1.z)
		table.insert(cache[cache_id], {vector1, vector2})

		vector1 = Vector(zone_pos.x2, zone_pos.y1, z)
		vector2 = Vector(zone_pos.x1 + (zone_pos.x2 - zone_pos.x1), zone_pos.y2, vector1.z)
		table.insert(cache[cache_id], {vector1, vector2})

		vector1 = Vector(zone_pos.x1, zone_pos.y2, z)
		vector2 = Vector(zone_pos.x2, zone_pos.y1 + (zone_pos.y2 - zone_pos.y1), vector1.z)
		table.insert(cache[cache_id], {vector1, vector2})
	end

	local positions = cache[cache_id]

	render.SetColorMaterial()
	for k, v in ipairs(positions) do
		local vector1, vector2 = unpack(v)
		render.DrawBeam(vector1, vector2, 10,0, 0, red)
	end
end )
