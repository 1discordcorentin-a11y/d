-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/bombs/cl_bombs.lua
local B=PPTacticalBombs
local function ui()
    if not PP or not PP.UI or not PP.UI.ExtensionsLoaded then include("pp/interface/modules/panels/bootstrap.lua") end
    return PP.UI
end
function B.Configure(weapon)
    if not IsValid(weapon) then return end
    if IsValid(B.ConfigFrame) then B.ConfigFrame:Remove() end
    local U = ui()
    local title = weapon:GetClass() == B.TrainingClass and "C4 d’entraînement" or "C4"
    local f = U.Graphite.Frame(title .. " · Réglage du minuteur", 560, 320)
    B.ConfigFrame = f
    local content=U.Scroll(f) content:Dock(FILL)
    local seconds=weapon:GetNWInt("PPBomb.Seconds",30)
    local time=vgui.Create("DNumSlider",content) time:Dock(TOP) time:SetTall(58)
    time:SetText("Durée en secondes (10 à 3 600)") time:SetMinMax(B.Config.TimerMin,B.Config.TimerMax) time:SetDecimals(0) time:SetValue(seconds)
    local display=U.Label(content,"","heading","primary") display:Dock(TOP) display:SetTall(50)
    display.Think=function() display:SetText("Minuteur : "..B.FormatTime(time:GetValue()).." · Maximum 60 minutes") end
    local button=U.ActionButton(content,"Valider le minuteur","Le décompte démarre dès la pose. Toute personne peut tenter de désamorcer avec E.","target",function()
            if not IsValid(weapon) then f:Remove() return end
            net.Start("PPBomb.Config") net.WriteUInt(math.Clamp(math.Round(time:GetValue()),B.Config.TimerMin,B.Config.TimerMax),12) net.SendToServer()
            surface.PlaySound("buttons/button14.wav") f:Remove()
        end)
    button:Dock(TOP) button:SetTall(82) button:DockMargin(0,8,0,0) button.Selected=true
end
local active
local function send(panel, choice)
	if panel.Done or not IsValid(panel.Bomb) then return end
	net.Start("PPBomb.Step")
		net.WriteUInt(panel.Nonce, 16)
		net.WriteUInt(choice, 3)
		net.WriteUInt(panel.Step or 0, 3)
	net.SendToServer()
end

local hints = {
	"Sélectionnez les quatre symboles dans l’ordre indiqué.",
	"Suivez le câble éclairé et coupez-le à sa borne de droite.",
	"Retenez les lettres éclairées, puis répétez la séquence.",
	"Choisissez à chaque étape la fréquence affichée.",
	"Classez les numéros par ordre croissant.",
}
local frequencies = {"76 Hz", "80 Hz", "82 Hz", "88 Hz"}
local letters = {"A", "B", "C", "D"}

local function openSequence(ent, nonce)
	local U = ui()
	local panel
	local function paint(board, c)
		local kind, order, step = panel.Kind, panel.Order, panel.Step
		local ready = step >= 4
		local now = CurTime()
		local preview = now < panel.Ready
		local remaining = math.max(0, panel.UntilTime - now)
		local status = ready and "Validation…" or preview and "Observez" or step .. " / 4"
		board:Header(B.Games[kind], hints[kind], status)
		local tint = {c.danger, c.cyan, c.success, c.amber}
		local nextChoice = order[step + 1]
		local light = order[5 - math.ceil((panel.Ready - now) / B.PreviewStep)]
		if kind == 4 and not ready then
			board:Label(frequencies[nextChoice], 420, 160, "worldTitle", c.text)
		end
		for i, value in ipairs(order) do
			local solved = i <= step
			local x = 44 + (i - 1) * 192
			local disabled = ready or preview or panel.Used[i]
			if kind == 2 then
				local y = 124 + (i - 1) * 71
				local dest = 124 + (value - 1) * 71
				local selected = i == step + 1
				local color = solved and c.muted or tint[i]
				board:Wire(165, y + 29, 658, dest + 29, color)
				board:Card(nil, tostring(i), 42, y, 122, 58, selected, color, true)
				board:Card(value, letters[value], 660, dest, 138, 58, false, color, ready or solved)
			else
				if kind == 1 then
					board:Label(letters[value], x + 87, 164, "worldTitle", solved and c.muted or tint[value])
				end
				local label = kind == 4 and frequencies[i] or kind == 5 and tostring(panel.Positions[i]) or letters[i]
				board:Card(i, label, x, kind == 3 and 181 or 221, 175, 128, preview and light == i, tint[i], disabled)
			end
		end
		local text = kind == 2 and ("Câble " .. (step + 1) .. " sur 4")
			or preview and "Mémorisez la séquence…" or "Sélectionnez la prochaine case."
		if ready then
			text = remaining > 0 and string.format("Synchronisation · %.1f s", remaining) or "Vérification en cours…"
		end
		board:Footer(text, step / 4, c.success)
	end
	local board = U.WorldChallenge(ent, nil, paint)
	board.anchorPoint = board.ReadablePoint
	local function cancel()
		if IsValid(panel) then panel:Remove() end
	end
	panel = board:Input(cancel, function(choice)
		if panel ~= active or CurTime() < panel.Ready or panel.Step >= 4 or panel.Used[choice] or (panel.NextAction or 0) > RealTime() then return end
		panel.NextAction = RealTime() + .35
		send(panel, choice)
	end)
	panel.Bomb, panel.Nonce = ent, nonce
	panel.OnRemove = function(self)
		if not self.Done then send(self, 0) end
		if self == active then active = nil end
	end
	panel.Think = function(self)
		local ply = LocalPlayer()
		if not IsValid(ent) or not IsValid(ply) or not ply:Alive()
			or ply:GetShootPos():DistToSqr(ent:WorldSpaceCenter()) > B.Config.UseDistance ^ 2 then cancel() end
	end

	return panel
end

net.Receive("PPBomb.Defuse", function()
	local ent, nonce, step, untilTime = net.ReadEntity(), net.ReadUInt(16), net.ReadUInt(3), net.ReadFloat()
	local kind, ready = net.ReadUInt(3), net.ReadFloat()
	if not IsValid(ent) or step > 4 or not B.Games[kind] then return end
	local order, used, seen, positions = {}, {}, {}, {}
	for i = 1, 4 do
		local choice = net.ReadUInt(3)
		if choice < 1 or choice > 4 or seen[choice] then return end
		order[i], seen[choice], positions[choice] = choice, true, i
		if i <= step then used[choice] = true end
	end
	if IsValid(active) and (active.Nonce ~= nonce or active.Bomb ~= ent) then
		active.Done = true
		active:Remove()
	end
	if not IsValid(active) then active = openSequence(ent, nonce) end
	active.Step, active.UntilTime = step, untilTime
	active.Order, active.Used = order, used
	active.Kind, active.Ready, active.Positions = kind, ready, positions
end)

net.Receive("PPBomb.Close", function()
	local nonce = net.ReadUInt(16)
	if IsValid(active) and active.Nonce == nonce then
		active.Done = true
		active:Remove()
	end
end)

