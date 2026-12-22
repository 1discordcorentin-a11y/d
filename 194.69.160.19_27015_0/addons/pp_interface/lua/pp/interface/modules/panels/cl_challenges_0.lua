-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_challenges.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale
local arrow = Material("pp_ui/icons/pack/delapouite_plain-arrow.png", "smooth mips")
local rotations = {180, -90, 0, 90}

function H.SequenceChallenge(board, data)
	local colors = board.Colors
	local now = CurTime()
	local remaining = math.max(0, data.expire - now)
	local counter = data.mode == "counter"
	local mistake = data.sequenceResetAt and now - data.sequenceResetAt < 0.9
	local relay = counter and data.relayDefense
	local caption = relay and "Contre-attaque du relais" or counter and "Contre-attaque IA" or "Accès FIMNet"
	local help = "Reproduisez la suite avec les flèches ou les touches de déplacement."
	board:Header(caption, help, math.ceil(remaining) .. " s")
	local seq = data.sequence
	local first = math.max(1, math.min(data.index - 3, #seq - 9))
	local last = math.min(#seq, first + 9)
	local left = 420 - (last - first + 1) * 38
	for i = first, last do
		local x = left + (i - first) * 76
		local current, done = i == data.index, i < data.index
		local tint = current and colors.cyan or done and colors.success or colors.secondary
		board:Card(i, nil, x, 179, 68, 96, current, tint)
		surface.SetDrawColor(current and colors.ink or tint)
		surface.SetMaterial(arrow)
		surface.DrawTexturedRectRotated(x + 34, 227, 43, 43, rotations[seq[i]])
	end
	local step = math.min(#seq, data.index - 1)
	local status = string.format("Séquence   %d / %d       Erreurs   %d / %d", step, #seq, data.errors, data.maxErrors)
	board:Label(status, 420, 331, "worldBody", mistake and colors.danger or colors.text)
	local message = data.awaiting and "Vérification en cours…" or mistake and "Nouvelle séquence"
		or relay and "Accès radio révoqué. Défendez votre Breacher."
		or counter and "Neutralisez la contre-attaque." or "Clic droit pour interrompre"
	board:Footer(message, remaining / math.max(0.01, data.duration), remaining < 4 and colors.danger or colors.cyan)
end

function H.WorldMarker(screen,label,detail,color,icon)
    if not screen then return end
    local w=math.min(S(280),ScrW()-S(48))
    local lines,lineH=UI.Wrap(label or "Alerte","caption",w)
    local sub,subH=UI.Wrap(detail or "","micro",w)
    local h=S(32)+#lines*lineH+#sub*subH
    local x=math.Clamp(screen.x,w/2+S(12),ScrW()-w/2-S(12))
    local y=math.Clamp(screen.y,S(20),ScrH()-h-S(12))
    local tint=UI.Color(color or "danger",screen.visible and 235 or 130)
    local intrusion = icon == "fimnet_intrusion"
    if intrusion then
        local size = S(34)
        UI.DrawIcon(icon, x-size/2+1, y-size/2+2, size, UI.Color("black", tint.a*.82))
        UI.DrawIcon(icon, x-size/2, y-size/2, size, tint)
    else
        UI.DrawIcon(icon == "fimnet_beacon" and "alert" or icon or "target", x-S(11), y-S(11), S(22), tint)
    end
    y=y+S(18)
    for _,line in ipairs(lines) do H.Text(line,"caption",x,y,tint,TEXT_ALIGN_CENTER,nil,intrusion) y=y+lineH end
    for _,line in ipairs(sub) do H.Text(line,"micro",x,y,"secondary",TEXT_ALIGN_CENTER,nil,intrusion) y=y+subH end
end
-- Le HUD historique ne connaît pas les planches à plusieurs cellules.
-- Les deux statuts partagent les mêmes icônes que le catalogue de terrain.
local modern = UI.Modern or UI
local markerFill = modern.Color("background", 220)
local markerEdge = modern.Color("secondary", 176)
local markerInk = modern.Color("text")
local arrowTint = modern.Graphite.Amber

function H.TriageMarker(screen, mark, slots)
	local size, pad = S(32), S(8)
	local font = modern.GraphiteFont(21, 700)
	if mark.font ~= font or mark.caption ~= mark.label then
		surface.SetFont(font)
		mark.font, mark.caption = font, mark.label
		mark.width = surface.GetTextSize(mark.label) + size + pad * 3
	end
	local width, height = mark.width, size + pad
	local margin = size / 2 + pad
	local x = math.Clamp(screen.x - margin, pad, ScrW() - width - pad)
	local target = math.Clamp(screen.y, height + S(32), ScrH() - pad)
	local y = target - height - S(18)
	-- Une file d'alliés vus dans le même axe ne doit pas superposer les noms.
	local cell = S(80)
	local left, right = math.floor(x / cell), math.floor((x + width) / cell)
	local lower = y + height
	for col = left, right do lower = math.min(lower, slots[col] or lower) end
	y = math.max(pad, lower - height)
	for col = left, right do slots[col] = y - S(4) end
	draw.RoundedBox(pad, x, y, width, height, markerEdge)
	draw.RoundedBox(pad - 1, x + 1, y + 1, width - 2, height - 2, markerFill)
	modern.DrawIcon(mark.dead and "skill_death" or "skill_unconscious", x + pad, y + pad / 2, size, markerInk)
	draw.SimpleText(mark.label, font, x + size + pad * 2, y + height / 2, markerInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if target - (y + height) <= S(20) then
		surface.SetMaterial(arrow)
		surface.SetDrawColor(arrowTint)
		surface.DrawTexturedRectRotated(x + margin, target - S(8), S(16), S(16), 0)
	end
end

function H.NoticeStack(notices,position)
    if #notices==0 then return end
    local count=math.min(3,#notices)
    local y=math.max(S(76),math.min(ScrH()*(position or .72),ScrH()-S(107)*count-S(16)))
    for i=1,count do
        local notice=notices[i]
        local remaining=notice.remaining and (math.ceil(math.max(0,notice.remaining)).." s")
        local bounds=H.FIMNetBanner("fimnet_info_"..i,notice.title or "FIMNet",notice.text,
            "cyan","bell",nil,notice.opacity,remaining,notice.progress,y)
        if not bounds then break end
        y=bounds.y+bounds.h+S(8)
    end
end

