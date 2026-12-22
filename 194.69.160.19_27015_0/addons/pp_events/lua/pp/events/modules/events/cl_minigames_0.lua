-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/cl_minigames.lua
local ME=PPMiniEvents
local G=ME.RepairGames
if not PP or not PP.UI or not PP.UI.ExtensionsLoaded then include("pp/interface/modules/panels/bootstrap.lua") end
local U=PP.UI
local names={"Raccorder les câbles","Mémoire du disjoncteur","Remplacer les fusibles","Calibrer les phases","Sceller les valves"}
local hints = {
	"Reliez les mêmes numéros par glisser-déposer ou en deux clics.",
	"Observez les impulsions, puis reproduisez la séquence.",
	"Composez la puissance demandée en sélectionnant les fusibles.",
	"Faites tourner les sélecteurs pour atteindre les valeurs de référence.",
	"Actionnez les valves dans l’ordre et attendez la fin de chaque cycle.",
}
local valves={"Purge","Isolation","Neutralisation","Verrouillage"}
local panel, anchor, point, wire
local frame,state,id,revision,boardKey
if ME.StopRepairAudio then ME.StopRepairAudio() end
local function stopValveAudio()
    if ME.RepairGasAudio then ME.RepairGasAudio:Stop() ME.RepairGasAudio=nil end
    ME.RepairGasAudioEnd=nil
end
function ME.StopRepairAudio()
    if ME.RepairAmbient then ME.RepairAmbient:Stop() ME.RepairAmbient=nil end
    stopValveAudio()

    if IsValid(LocalPlayer()) then LocalPlayer():StopSound("ambient/gas/steam2.wav") end
end
local sounds={open="buttons/combine_button1.wav",wire="buttons/lightswitch2.wav",
    input="buttons/button15.wav",edit="buttons/lever7.wav",stage="buttons/button9.wav",
    gas_start="ambient/gas/steam2.wav",gas_done="buttons/button9.wav",
    error="buttons/button10.wav",complete="buttons/button3.wav",cancel="buttons/button19.wav"}
local function audio(event)
    if event=="gas_start" or event=="gas_done" then
        stopValveAudio()
        if event=="gas_start" and IsValid(LocalPlayer()) then
            ME.RepairGasAudio=CreateSound(LocalPlayer(),sounds.gas_start)
            if ME.RepairGasAudio then ME.RepairGasAudio:SetSoundLevel(0) ME.RepairGasAudio:PlayEx(.12,105) end
            ME.RepairGasAudioEnd=RealTime()+.7
        elseif IsValid(LocalPlayer()) then LocalPlayer():EmitSound(sounds.gas_done,0,100,.2,CHAN_AUTO) end
        return
    end
    if event=="error" or event=="cancel" or event=="complete" then stopValveAudio() end
    if sounds[event] then surface.PlaySound(sounds[event]) end
end
local function ambience()
    if ME.RepairAmbient or not IsValid(LocalPlayer()) then return end
    ME.RepairAmbient=CreateSound(LocalPlayer(),"ambient/machines/combine_terminal_loop1.wav")
    if ME.RepairAmbient then ME.RepairAmbient:SetSoundLevel(0) ME.RepairAmbient:PlayEx(.13,95) end
end
local function close()
    if IsValid(frame) then frame:Remove() end
    frame, state, boardKey, panel, wire = nil, nil, nil, nil, nil ME.StopRepairAudio()
end
local function canInput()
    return state and not state.processing and CurTime()>=state.ready and (state.pending or 0)<=RealTime()
end
local function submit(a,b)
    if not state or (a~=0 and not canInput()) then return end
    state.pending = RealTime() + (b == G.EditInput and 0.13 or 0.21)
    net.Start("PPME.RepairInput") net.WriteUInt(id,32) net.WriteUInt(revision,16)
    net.WriteUInt(a,10) net.WriteUInt(b or 0,11) net.SendToServer()
end
local function abort() if state then submit(0) end close() end
local function solved(index)
	return state.solved[index] or state.solved[tostring(index)]
end

local function phaseValue()
	local d = state.dials

	return 1 + d[1] + d[2] * 8 + d[3] * 64
end

local function connect(key)
	if not wire or not isnumber(key) or key < 5 or not canInput() then return end
	submit(wire, key - 4)
	wire = nil
end

local function press(key)
	if not canInput() then return end
	if state.kind == 1 then
		if key > 4 then connect(key) return end
		wire = key
		audio("edit")
	elseif key == "confirm" then
		submit(state.kind == 3 and state.mask or phaseValue())
	elseif state.kind == 3 or state.kind == 4 then
		submit(key, G.EditInput)
	else
		submit(key)
	end
end

local function paint(board, c)
	local s = state
	if not s then return end
	local now = CurTime()
	local remaining = math.max(0, math.ceil(s.expires - now))
	board:Header(names[s.kind], hints[s.kind], s.stage .. " / " .. s.total .. "     " .. remaining .. " s")
	local progress = s.done / math.max(1, #(s.order or {}))
	local status = "Prêt"
	if s.kind == 1 then
		local tints = {c.danger, c.amber, c.cyan, c.success}
		for index, value in ipairs(s.order) do
			local y = 128 + (index - 1) * 73
			board:Card(index, index, 42, y, 122, 59, wire == index, tints[index], solved(index))
			board:Card(index + 4, value, 676, y, 122, 59, false, tints[value], solved(value))
			if solved(value) then board:Wire(164, 157 + (value - 1) * 73, 676, y + 29, tints[value]) end
		end
		if wire and board.px then
			board:Wire(164, 157 + (wire - 1) * 73, math.Clamp(board.px, 164, 676),
				math.Clamp(board.py, 128, 412), tints[wire])
		end
		status = s.done .. " / 4 câbles raccordés"
	elseif s.kind == 2 then
		local at, number
		if s.previewStart then at, number = G.MemoryPulse(s.order, s.previewStart, now) end
		local showing = now < s.ready
		if at and number and at ~= s.lastPulse then surface.PlaySound("buttons/blip1.wav") s.lastPulse = at end
		board:Label(showing and "Mémorisez" or "À vous", 420, 167, "worldTitle", c.accent)
		for index = 1, 4 do
			board:Card(index, index, 44 + (index - 1) * 192, 221, 175, 133, number == index, nil, showing)
		end
		status = showing and "Impulsion " .. (at or 0) .. " / 5" or "Séquence · " .. s.done .. " / 5"
	elseif s.kind == 3 then
		local sum = 0
		for i, value in ipairs(G.Fuses) do
			local on = bit.band(s.mask, 2 ^ (i - 1)) ~= 0
			if on then sum = sum + value end
			board:Card(i, value .. " A", 45 + (i - 1) * 127, 150, 114, 118, on, on and c.success)
		end
		board:Card("confirm", "Mettre sous tension", 181, 309, 478, 78, false, c.cyan, s.mask == 0)
		status = sum .. " A sur " .. s.target .. " A demandés"
		progress = sum / s.target
	elseif s.kind == 4 then
		local matches = 0
		for i, value in ipairs(s.dials) do
			local x = 56 + (i - 1) * 252
			local aligned = s.order[i] == value
			if aligned then matches = matches + 1 end
			board:Label("Référence " .. s.order[i], x + 111, 155)
			board:Card(i, value, x, 193, 222, 90, aligned, aligned and c.success or c.cyan)
		end
		board:Card("confirm", "Synchroniser", 181, 310, 478, 78, false, c.cyan)
		progress, status = matches / 3, matches .. " / 3 phases alignées"
	else
		local ratio = s.processing and math.TimeFraction(s.processStart, s.ready, now) or 0
		for i, valve in ipairs(s.order) do
			local y = 127 + (i - 1) * 73
			local current, done = i == s.done + 1, i <= s.done
			local text = done and "Scellée" or current and (s.processing and "En cours" or "À actionner") or "En attente"
			board:Card(valve, nil, 44, y, 752, 61, current, done and c.success or c.line, done or s.processing)
			board:Label(i .. "   " .. valves[valve], 67, y + 30, "worldBody", c.text, TEXT_ALIGN_LEFT)
			board:Label(text, 770, y + 30, "worldCaption", done and c.success or c.secondary, TEXT_ALIGN_RIGHT)
		end
		progress = (s.done + math.Clamp(ratio, 0, 1)) / 4
		status = s.processing and "Stabilisation en cours…" or s.done .. " / 4 valves scellées"
	end
	local error = s.message and s.message ~= ""
	board:Footer(error and s.message or status, progress, error and c.danger or c.success)
end

local function rebuild()
	wire = nil
	if IsValid(frame) then panel:Anchor(anchor, point) return end
	panel = U.WorldChallenge(anchor, point, paint)
	panel.anchorPoint = panel.ReadablePoint
	frame = panel:Input(abort, press, connect)
	frame.Think = function()
		if not state or CurTime() >= state.expires or gui.IsGameUIVisible() or not IsValid(LocalPlayer()) then
			abort()
		end
	end
	frame.OnRemove = function(self)
		if frame == self then frame, state, panel, wire = nil, nil, nil, nil ME.StopRepairAudio() end
	end
end

net.Receive("PPME.RepairGame",function()
    if not net.ReadBool() then local event=net.ReadString() close() audio(event) return end
    local newID,newRevision=net.ReadUInt(32),net.ReadUInt(16)
    anchor, point = net.ReadEntity(), net.ReadVector()
    local decoded=util.JSONToTable(net.ReadString())
    if not istable(decoded) or not names[decoded.kind] then close() return end

    local key=table.concat({decoded.kind,decoded.stage or 1,decoded.target or "",decoded.previewStart or "",
        table.concat(decoded.order or {},",")},"|")
    if state and id==newID then
        if newRevision<(revision or 0) then return end
        local pending,lastPulse=state.pending,state.lastPulse
        for field in pairs(state) do state[field]=nil end
        for field,value in pairs(decoded) do state[field]=value end
        state.pending=pending state.lastPulse=lastPulse
    else
        close() state=decoded
    end
    id,revision=newID,newRevision
    audio(state.feedback)
    if not IsValid(frame) or boardKey~=key then rebuild() boardKey=key
    end
    ambience()
end)

hook.Add("Think","PPME.RepairAudioLifetime",function()
    if not state or not IsValid(frame) or not IsValid(LocalPlayer()) or CurTime()>=state.expires then
        if ME.RepairAmbient or ME.RepairGasAudio then ME.StopRepairAudio() end
        return
    end
    if ME.RepairGasAudio and RealTime()>=(ME.RepairGasAudioEnd or 0) then stopValveAudio() end
end)
hook.Add("OnScreenSizeChanged","PPME.RepairGame",function()
	if IsValid(frame) then frame:SetSize(ScrW(), ScrH()) end
end)
for _,event in ipairs({"ShutDown","PreCleanupMap","PPChar_CharacterMenuOpened","OnReloaded"}) do
    hook.Add(event,"PPME.RepairGame",close)
end

