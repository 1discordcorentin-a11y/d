-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_medical.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale
local function shade(alpha)
    surface.SetDrawColor(0,0,0,math.Clamp(tonumber(alpha) or 0,0,255))
    surface.DrawRect(0,0,ScrW(),ScrH())
end
function H.DeathState(data)
    shade(data.alpha)
    return H.MedicalAlert("medicalDeath",{label=data.label,title=data.title,detail=data.detail,footer=data.footer,
        color=data.color or "danger",icon="alert",position=.34,maxBottom=.70,titleRole="title",
        timer=data.timer,timerLabel="Réapparition dans",
        action=not data.timer and data.canRespawn and "Cliquez pour réapparaître" or nil})
end

local instrumentCache
local instrumentSignature = {}
local signatureSize = 0
local function instrumentMatches(rows, screenW, screenH, bodyFont, captionFont)
    if not instrumentCache or instrumentSignature[1] ~= screenW or instrumentSignature[2] ~= screenH
        or instrumentSignature[3] ~= bodyFont or instrumentSignature[4] ~= captionFont then return false end
    local index = 4
    for _, row in ipairs(rows) do
        if instrumentSignature[index + 1] ~= row.text or instrumentSignature[index + 2] ~= (row.role or "body")
            or instrumentSignature[index + 3] ~= (row.bar == nil and "false" or "true") then return false end
        index = index + 3
    end
    return index == signatureSize
end
function H.InstrumentLayout(rows)
    local screenW, screenH = ScrW(), ScrH()
    local bodyFont, captionFont = UI.Font("body"), UI.Font("caption")
    if not instrumentMatches(rows, screenW, screenH, bodyFont, captionFont) then
        local width = S(240)
        instrumentSignature[1], instrumentSignature[2] = screenW, screenH
        instrumentSignature[3], instrumentSignature[4] = bodyFont, captionFont
        local index = 4
        for _, row in ipairs(rows) do
            local role = row.role or "body"
            instrumentSignature[index + 1] = row.text
            instrumentSignature[index + 2] = role
            instrumentSignature[index + 3] = row.bar == nil and "false" or "true"
            index = index + 3
            width = math.max(width, UI.Measure(row.text, role) + S(32))
        end
        for stale = index + 1, signatureSize do instrumentSignature[stale] = nil end
        signatureSize = index
        width = math.min(width, S(500), screenW * .38)
        local layouts, height = {}, S(4)
        for _, row in ipairs(rows) do
            local lines, lineH = UI.Wrap(row.text, row.role or "body", width - S(32))
            layouts[#layouts + 1] = {lines = lines, lineH = lineH, y = height}
            height = height + #lines * lineH + (row.bar ~= nil and S(18) or S(8))
        end
        instrumentCache = {key = table.concat(instrumentSignature, "|"), w = width, h = height + S(6), rows = layouts}
    end
    local layout=instrumentCache
    local right,bottom=H.WeaponReadoutAnchor(screenW,screenH)
    layout.x=right-layout.w
    layout.y=math.max(S(16),bottom-layout.h)
    return layout
end
function H.Instrument(rows)
    local r=H.InstrumentLayout(rows)
    H.rects.instrument={x=r.x,y=r.y,w=r.w,h=r.h,frame=FrameNumber()}
    local x,y=H.InertialPoint(r.x,r.y)
    local right=x+r.w-S(5)
    for i,row in ipairs(rows) do
        local pos=r.rows[i]
        for index,line in ipairs(pos.lines) do
            H.Text(line,row.role or "body",right,y+pos.y+(index-1)*pos.lineH,
                row.color or "text",TEXT_ALIGN_RIGHT,nil,"equipment")
        end
        if row.bar~=nil then
            H.Bar(x+S(16),y+pos.y+#pos.lines*pos.lineH+S(5),r.w-S(21),S(2),row.bar,row.color or "text")
        end
    end
    return r
end

local heartbeat={{-30,0},{-17,0},{-11,-6},{-5,16},{2,-32},{9,22},{16,-10},{22,0},{30,0}}
function H.PulseChallenge(session,travelDuration)
    shade(205)
    local w,h=math.min(S(1120),ScrW()-S(48)),S(350)
    local x,y=(ScrW()-w)/2,(ScrH()-h)/2
    UI.Surface(x,y,w,h,"background",225)
    UI.Text("Lutter contre la mort","title",x+S(30),y+S(24),"text")
    local nextPulse=math.min((session.completed or 0)+1,#session.targets)
    UI.Text(string.format("Impulsion %02d / %02d",nextPulse,#session.targets),"mono",x+S(30),y+S(67),"secondary")
    local tx,ty,tw,th=x+S(30),y+S(120),w-S(60),S(150)
    local hitX,baseline=tx+S(105),ty+th/2
    surface.SetDrawColor(UI.Color("muted",90)) surface.DrawLine(tx,baseline,tx+tw,baseline)
    surface.SetDrawColor(UI.Color("amber")) surface.DrawRect(hitX-S(1),ty+S(10),S(2),th-S(20))
    local travelWidth=tx+tw-S(35)-hitX
    for index,target in ipairs(session.targets) do
        if index>(session.completed or 0) then
            local pulseX=hitX+((target-CurTime())/math.max(1.5,travelDuration or 2.35))*travelWidth
            if pulseX>tx-S(40) and pulseX<tx+tw+S(40) then
                local glow=math.Clamp(1-math.abs(pulseX-hitX)/S(95),0,1)
                surface.SetDrawColor(UI.Color(glow>.35 and "amber" or "text",145+110*glow))
                for n=1,#heartbeat-1 do
                    local a,b=heartbeat[n],heartbeat[n+1]
                    surface.DrawLine(pulseX+S(a[1]),baseline+S(a[2]),pulseX+S(b[1]),baseline+S(b[2]))
                end
            end
        end
    end
    UI.Text("Synchronisation","micro",hitX,ty+th+S(5),"amber",TEXT_ALIGN_CENTER)
    local hint="Appuyez sur une touche au contact de chaque battement"
    UI.Paragraph(hint,"caption",x+w/2,y+h-S(38),w-S(60),"secondary",TEXT_ALIGN_CENTER)
    return {x=x,y=y,w=w,h=h,hitX=hitX,baseline=baseline}
end

function H.MedicalCharge(charge)
    local fraction=math.Clamp((tonumber(charge) or 0)/100,0,1)
    local accent=fraction>=1 and "success" or "amber"
    local detail=fraction>=1 and "Clic gauche · Réanimer" or "Clic droit · Charger"
    return H.EquipmentHint("defibrillateur",detail.." · "..math.Round(fraction*100).."%",fraction,
        "defibrillator","Défibrillateur",accent)
end
function H.InjectionCharges(charges,progress)
    local w=math.min(S(229),ScrW()*.34)
    local rows=S(28+#charges*26)
    local height=rows+(progress~=nil and S(12) or 0)
    local right,bottom=H.WeaponReadoutAnchor()
    local x,y=right-w,bottom-height
    H.rects.btc={x=x,y=y,w=w,h=height,frame=FrameNumber()}
    x,y=H.InertialPoint(x,y)
    H.Text("BTC-3000","body",x+w,y,"text",TEXT_ALIGN_RIGHT,nil,"equipment")
    for index,charge in ipairs(charges) do
        local cy=y+S(28+(index-1)*26)
        H.Text(charge.label,"body",x,cy,"text",nil,nil,"equipment")
        H.Text(charge.status,"body",x+w,cy,charge.waiting and "amber" or "text",TEXT_ALIGN_RIGHT,nil,"equipment")
    end
    if progress~=nil then H.Bar(x,y+height-S(4),w,S(2),progress,"amber") end
end
function H.MedicalCrosshair(x,y)
    UI.DrawIcon("health",x-S(10),y-S(10),S(20),UI.Color("text",230))
end

local monitor = UI.Themes.care
local wave = {
    {0,0},{.11,0},{.16,.15},{.215,0},{.29,0},{.314,-.24},
    {.36,1},{.413,-.53},{.45,0},{.56,0},{.65,.27},{.745,0},{1,0}
}

-- Courbe décorative de jeu, continue quand le nombre de PV change.
local function electrogram(board, data)
	local ratio = math.Clamp(data.health / math.max(1, data.maximum), 0, 1)
	local tone = ratio < .27 and monitor.danger or ratio < .56 and monitor.warning or monitor.success
	local now = RealTime()
	local reduced = UI.ReducedMotion()
	local dt = math.Clamp(now - (board.sampled or now), 0, .1)
	board.sampled = now
	board.level = Lerp(1 - math.exp(-dt * 8), board.level or ratio, ratio)
	local rate = .95 + (1 - board.level) * 1.28
	board.phase = reduced and .23 or ((board.phase or 0) + dt * rate) % 1
	local y = 448
	local amp = 17 + 10 * board.level
	local edge = UI.Color(tone, 45)
	local start = 36
	surface.SetDrawColor(monitor.line)
	surface.DrawRect(start, y, 628, 1)
	local endX = start + 628
	local period = 204 / rate
	local a = endX - board.phase * period
	local x0, y0
	for cycle = math.ceil((a - start) / period), 0, -1 do
		local origin = a - cycle * period
		for i=1,#wave do
			local sample = wave[i]
			local x1, y1 = origin + sample[1] * period, y - sample[2] * amp
			if x0 and x1 > x0 and x0 < endX and x1 > start then
				local ax, bx = math.max(start,x0), math.min(endX,x1)
				local ay = Lerp((ax-x0)/(x1-x0),y0,y1)
				local by = Lerp((bx-x0)/(x1-x0),y0,y1)
				surface.SetDrawColor(edge)
				surface.DrawLine(ax,ay-1,bx,by-1)
				surface.DrawLine(ax,ay+2,bx,by+2)
				surface.SetDrawColor(tone)
				surface.DrawLine(ax,ay,bx,by)
				surface.DrawLine(ax,ay+1,bx,by+1)
			end
			x0, y0 = x1, y1
		end
	end
	board:Label(math.floor(ratio * 100 + .5) .. " %", 802, y, "worldTitle", tone, TEXT_ALIGN_RIGHT)
end

function UI.HealingWindow(provider, onCancel, patient)
	local panel
	local function paint(board, c)
		local data = provider()
		local health = string.format("%d / %d PV", data.health, data.maximum)
		board:Header("Soins en cours", data.name, health)
		draw.RoundedBox(14, 32, 127, 776, 278, c.surface)
		local button = panel.ActiveTarget
		if IsValid(button) then
			local x, y = button:GetPos()
			local d = button:GetWide()
			local hover = board:Inside(x, y, d, d)
			if hover then board.hover = button end
			draw.RoundedBox(16, x, y, d, d, hover and c.hover or c.raised)
			UI.DrawIcon("health", x + 12, y + 12, d - 24, hover and c.text or c.success)
		end
		electrogram(board, data)
		if board.gaze and board:Inside(0, 0, 840, 500) then
			UI.DrawIcon("health", board.px - 9, board.py - 9, 18, c.text)
		end
	end
	local board = UI.WorldChallenge(patient, nil, paint)
	board.anchorPoint = board.ReadablePoint
	board.gaze = patient ~= LocalPlayer()
	panel = board:Input(onCancel, function(button)
		if IsValid(button) and button == panel.ActiveTarget then button:DoClick() end
	end)
	panel.PPBoard = board
	function panel:AddTarget(onHit, position)
		local button = UI.Canvas(self)
		button:SetVisible(false)
		button:SetSize(72, 72)
		button:SetPos(42 + position.x * 684, 138 + position.y * 184)
		function button:LocalCursorPos()
			return board.px - self:GetX(), board.py - self:GetY()
		end
		function button:DoClick()
			if self.Clicked then return end
			self.Clicked = true
			if onHit(self) == false then self.Clicked = false end
		end

		return button
	end

	return panel
end

