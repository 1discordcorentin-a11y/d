-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/cl_blindfold.lua
local KEY, GAG = "PP.Blindfold", "PP.Gag"
local START = "PP.Blindfold.Start"
local nextProbe, candidate, contact = 0
local blackFrame
local DURATION = 2

local function blind(ply)
	return IsValid(ply) and ply:GetNW2Bool(KEY, false) and ply:Alive()
end

local function status(ply, eyes)
	local ui = PP and PP.UI and (PP.UI.Modern or PP.UI)
	if not ui or not ui.Text then return end
	local gag = ply:GetNW2Bool(GAG, false)
	if eyes then
		local text = gag and "Vous avez les yeux bandés et la bouche bâillonnée." or "Vous avez les yeux bandés."
		ui.Text(text, "body", ScrW() / 2, ScrH() * (ply:Alive() and .52 or .12), "text", TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif gag and ui.HUD and ui.HUD.Text then
		ui.HUD.Text("Vous êtes bâillonné.", "body", ScrW() / 2, ScrH() * .85, "text", TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, true)
	end
end

local function blackout(ply)
	blackFrame = FrameNumber()
	render.Clear(0, 0, 0, 255, true, true)
	cam.Start2D()
	status(ply, true)
	cam.End2D()
end

hook.Add("RenderScene", "pp/police/blackout", function()
	local ply = LocalPlayer()
	if not blind(ply) or render.GetRenderTarget() then return end
	blackout(ply)
	return true
end)

-- Pendant l'inconscience médicale, conserver le décompte et les options
-- de réanimation du HUD sans laisser apparaître la scène derrière.
hook.Add("PreDrawHUD", "pp/police/blackout-medical", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:Alive() or not ply:GetNW2Bool(KEY, false) or render.GetRenderTarget() then return end
	blackFrame = FrameNumber()
	render.Clear(0, 0, 0, 255, true, true)
end)

-- Certaines caméras remplacent la scène principale. La passe HUD couvre aussi ces vues.
hook.Add("PostDrawHUD", "pp/police/blackout-hud", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or render.GetRenderTarget() then return end
	if not ply:Alive() then
		if ply:GetNW2Bool(KEY, false) or ply:GetNW2Bool(GAG, false) then status(ply, ply:GetNW2Bool(KEY, false)) end
		return
	end
	if not blind(ply) then return end
	blackFrame = FrameNumber()
	surface.SetDrawColor(0, 0, 0, 255)
	surface.DrawRect(0, 0, ScrW(), ScrH())
	status(ply, true)
end)

-- Une vue de remplacement peut court-circuiter à la fois RenderScene et le
-- HUD. Ne recouvrir ni les menus ni le décompte déjà dessinés sur fond noir.
hook.Add("PostRender", "pp/police/blackout-fallback", function()
	if blackFrame == FrameNumber() then return end
	local ply = LocalPlayer()
	if IsValid(ply) and ply:GetNW2Bool(KEY, false) and not render.GetRenderTarget() then blackout(ply) end
end)

hook.Add("HUDPaint", "pp/police/untie-hint", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() or blind(ply) then return end
	if ply:GetNW2Bool(GAG, false) then status(ply, false) end
	if ply:InVehicle() then return end
	local police = ProjetPatatePolice
	local now = CurTime()
	if now >= nextProbe then
		candidate, contact = police.BlindfoldTarget(ply)
		nextProbe = now + .08
	end
	if not IsValid(candidate) or candidate == ply or not IsValid(contact) then return end
	local eyes, gag = contact:GetNW2Bool(KEY, false), contact:GetNW2Bool(GAG, false)
	if not eyes and not gag or PPLimbo and PPLimbo.IsSeparated(ply, candidate) then return end
	if police.IsCuffed(ply) or police.IsImmobilized(ply) or police.IsStunned(ply) or ply:IsFrozen() then return end
	if ply:GetNW2Float("PP.LastStand.End", 0) > 0 or ply:GetNW2Bool("PP.Takedown", false) then return end
	local ui = PP and PP.UI and (PP.UI.Modern or PP.UI)
	if not ui or not ui.HoldPrompt then return end
	local started = ply:GetNW2Float(START, 0)
	local progress = started > 0 and math.Clamp((CurTime() - started) / DURATION, 0, 1) or 0
	local label = eyes and (gag and "Retirer le bandeau et le bâillon" or "Retirer le bandeau") or "Retirer le bâillon"
	ui.HoldPrompt(string.upper(input.LookupBinding("+use") or "E"), label .. " · 2 s", progress)
end)

