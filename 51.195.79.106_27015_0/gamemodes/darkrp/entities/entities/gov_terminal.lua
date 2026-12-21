-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/gov_terminal.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName = "Government Services Terminal"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.ToolgunDisabled = true

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/grinchfox/rp/terminal.mdl")
		self:SetBodygroup(1, 1)
		self:PhysicsInit(SOLID_VPHYSICS)

		self:SetUseType(SIMPLE_USE)

		self:SetSubMaterial(0, "models/grinchfox/rp/terminal_license_ru")
		self:SetSubMaterial(1, "!nx_gov_terminal_screen_rgb")
	end

	function ENT:Use(pl)
		DarkRP.OpenTrafficTerminal(pl, self)
	end

	hook.Add("MakeStaticEntities", "gov_terminal", function()
		local e = ents.Create("gov_terminal")
		e:SetPos(Vector(-4464, -5933, 96))
		e:SetAngles(Angle(0, -90, 0))
		e:Spawn()
		e:GetPhysicsObject():EnableMotion(false)
	end)
end

if CLIENT then
	local size = 512
	local screen = GetRenderTarget("nx_gov_terminal_rt", size, size)
	CreateMaterial("nx_gov_terminal_screen_rgb", "UnlitGeneric", {
		["$basetexture"] = screen:GetName(),
		["$model"] = 1,
		["$detail"] = "effects/rgb",
		["$detailscale"] = 128,
		["$envmap"] = "env_cubemap",
		["$envmaptint"] = "[0.2 0.25 0.3]",
	})
	surface.CreateFont("NxGovTerminalTitle", {font = "Roboto", size = 48, weight = 800, extended = true})
	surface.CreateFont("NxGovTerminalHint", {font = "Roboto", size = 32, weight = 600, extended = true})
	local paper, accent = Color(239, 245, 242), Color(85, 220, 192)
	local lastTitle, lastHint

	hook.Add("PreRender", "GovTerminalScreen", function()
		local title = DarkRP.getPhrase("traffic_screen_title")
		if not title then return end
		local key = input.LookupBinding("+use")
		local hint = key and DarkRP.getPhrase("traffic_screen_open", key:upper()) or DarkRP.getPhrase("traffic_list")
		if title == lastTitle and hint == lastHint then return end

		render.PushRenderTarget(screen)
		render.Clear(15, 34, 48, 255, false, false)
		cam.Start2D()
			-- A paper receipt with a perforated edge, like the ticket the driver receives.
			surface.SetDrawColor(paper)
			surface.DrawRect(201, 56, 110, 136)
			for x = 201, 301, 20 do surface.DrawRect(x, 192, 10, 8) end
			surface.SetDrawColor(34, 65, 79)
			surface.DrawRect(221, 84, 70, 10)
			surface.DrawRect(221, 111, 50, 8)
			surface.DrawRect(221, 153, 70, 8)
			draw.SimpleText(title, "NxGovTerminalTitle", size / 2, 278, paper, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(accent)
			surface.DrawRect(40, 359, size - 80, 3)
			draw.SimpleText(hint, "NxGovTerminalHint", size / 2, 418, accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End2D()
		render.PopRenderTarget()
		lastTitle, lastHint = title, hint
	end)

end

