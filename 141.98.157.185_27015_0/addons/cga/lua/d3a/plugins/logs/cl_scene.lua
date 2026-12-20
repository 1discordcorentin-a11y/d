-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/logs/cl_scene.lua
Logs.Scene = Logs.Scene || {Objects={}, Hooks={}, Data={}}

local surface_DrawTexturedRectRotated = surface.DrawTexturedRectRotated
local surface_SetTexture            = surface.SetTexture
local surface_SetDrawColor 			= surface.SetDrawColor
local surface_DrawTexturedRect 		= surface.DrawTexturedRect
local surface_GetTextSize 			= surface.GetTextSize
local surface_SetFont 				= surface.SetFont
local surface_SetMaterial 			= surface.SetMaterial
local surface_DrawOutlinedRect 		= surface.DrawOutlinedRect
local surface_SetTextPos			= surface.SetTextPos
local surface_SetTextColor 			= surface.SetTextColor
local surface_DrawText 				= surface.DrawText

local function DrawCenteredText(text, font, x, y, colour, xalign)
	surface_SetFont(font)
	local w, h = surface_GetTextSize(text)

	x = x - w * 0.5
	y = y + (h * (xalign - 1))
	
	surface_SetTextPos(x, y)
	surface_SetTextColor(colour)
	surface_DrawText(text)
	
	return w, h
end

local function DrawCenteredTextOutlined(text, font, x, y, colour, xalign, outlinewidth, outlinecolour)
	local steps = (outlinewidth * .75)
	if (steps < 1)  then steps = 1 end
	
	for _x=-outlinewidth, outlinewidth, steps do
		for _y=-outlinewidth, outlinewidth, steps do
			DrawCenteredText(text, font, x + (_x), y + (_y), outlinecolour, xalign)
		end
	end
	
	return DrawCenteredText(text, font, x, y, colour, xalign)
end

local btn
local function RemoveScene()
	for k, v in pairs(Logs.Scene.Objects) do
		v:Remove()
	end

	for k, event in pairs(Logs.Scene.Hooks) do
		hook.Remove(event, "Logs.Scene")
	end

	Logs.Scene.Objects = {}
	Logs.Scene.Hooks = {}
	if IsValid(btn) then
		btn:Remove()
	end
end
concommand.Add("_logs_remove_scene", RemoveScene)
RemoveScene()


local function DrawButton()
	btn = vgui.Create("DButton")
	btn:SetSize(150, 30)
	btn:SetSkin("material_dark")
	btn:SetPos(ScrW() / 2 - btn:GetWide() / 2, 0)
	btn:SetText("Remove Scene")
	btn.DoClick = RemoveScene
end

local function GetHoldType(wep)
    local hold = wep.HoldType or wep.NormalHoldType or "ar2"
    return hold == "smg" and "smg1" or hold
end

local function CreatePlayer(pos, ang, mdl, wep, id)
	local ent = ClientsideModel(mdl, RENDERGROUP_TRANSLUCENT)
	ent:SetPos(pos)
	ent:SetAngles(ang)
	ent:ResetSequence(10)
	table.insert(Logs.Scene.Objects, ent)
	if wep then
		local wep_data = weapons.GetStored(wep)
		if !wep_data then return ent end
		if !wep_data.WorldModel || wep_data.WorldModel == "" then return ent end
		local wep_mdl = ClientsideModel(wep_data.WorldModel, RENDERGROUP_TRANSLUCENT)
		table.insert(Logs.Scene.Objects, wep_mdl)
		wep_mdl:SetParent(ent)
		wep_mdl:SetPos(ent:GetPos())
		wep_mdl:SetAngles(ent:GetAngles())
		wep_mdl:AddEFlags(EFL_NO_PHYSCANNON_INTERACTION)
		wep_mdl:SetSolid(SOLID_NONE)
		wep_mdl:AddEffects(EF_BONEMERGE)
		ent:ResetSequence(ent:LookupSequence("idle_"..GetHoldType(wep_data)))
	end
	return ent
end

local red_laser = Material("cable/redlaser")
local green_laser = CreateMaterial("gas_logging_scene_greenlaser", "UnlitGeneric", {
	["$basetexture"] = "sprites/purplelaser1",
	["$translucent"] = "1",
	["$vertexcolor"] = "1",
	["$color"] = "5 1 1"
})

local green = Color(0,255,0)

local function DrawTrace()
	local attacker = Logs.Scene.Attacker
	local victim = Logs.Scene.Victim
	local victim_eyes = victim:LookupAttachment("eyes")
	local attacker_eyes = attacker:LookupAttachment("eyes")
	local attach = attacker:GetAttachment(attacker_eyes)
	local attach2 = victim:GetAttachment(victim_eyes)
	cam.IgnoreZ(true)

	render.SetMaterial(red_laser)
	render.DrawBeam(attach.Pos, Logs.Scene.Data.HitPos1, 4, 0, 12.5, color_white)

	render.SetMaterial(green_laser)
	render.DrawBeam(attach2.Pos, Logs.Scene.Data.HitPos2, 4, 0, 12.5, green)

	cam.IgnoreZ(false)
end

local red = Color(255, 0, 0)
local green= Color(0, 255, 0)

local function AboveHeadUI(pos, name, col)
	pos = pos + Vector(0, 0, 15)
	pos = pos:ToScreen()
	DrawCenteredTextOutlined(name, "lol", pos.x, pos.y, col, 1, 1, color_black)
end

local function DrawUI()
	local attacker = Logs.Scene.Attacker
	local victim = Logs.Scene.Victim
	local victim_eyes = victim:LookupAttachment("eyes")
	local attacker_eyes = attacker:LookupAttachment("eyes")
	local attach = attacker:GetAttachment(attacker_eyes)
	local attach2 = victim:GetAttachment(victim_eyes)
	AboveHeadUI(attach2.Pos, "Victim", green)
	AboveHeadUI(attach.Pos, "Attacker", red)
end

net.Receive("Logs.ViewScene", function()
	RemoveScene()
	local pos1, pos2 = net.ReadVector(), net.ReadVector()
	local hit_pos1, hit_pos2 = net.ReadVector(), net.ReadVector()
	local ang1, ang2 = net.ReadAngle(), net.ReadAngle()
	local mdl1, mdl2 = net.ReadString(), net.ReadString()
	local wep1, wep2  = net.ReadString(), net.ReadString()
	Logs.Scene.Data.HitPos1 = hit_pos1
	Logs.Scene.Data.HitPos2 = hit_pos2
	Logs.Scene.Attacker = CreatePlayer(pos1, ang1, mdl1, wep1, "attacker")
	Logs.Scene.Victim = CreatePlayer(pos2, ang2, mdl2, wep2, "victim")
	table.insert(Logs.Scene.Hooks, "PostDrawTranslucentRenderables")
	hook.Add("PostDrawTranslucentRenderables", "Logs.Scene", DrawTrace)
	table.insert(Logs.Scene.Hooks, "HUDPaint")
	hook.Add("HUDPaint", "Logs.Scene", DrawUI)
	DrawButton()
end)
