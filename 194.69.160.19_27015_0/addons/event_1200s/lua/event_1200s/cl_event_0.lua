-- oink.industries
-- lua source: addons/event_1200s/lua/event_1200s/cl_event.lua
local E = PPEvent1200
if E.Close then E.Close() end

local SysTime = SysTime
local nonce, sent = 0, nil
local PROBE_PERIOD = 22
local PROBE_DELAY = 1.65
local CLOCK_TOLERANCE = 1
local MAX_RTT = CLOCK_TOLERANCE * 2
local CONFIRM_WINDOW = 0.25

function E.IsActive()
	return E.Session ~= nil
end

local function blockVoice(_, bind, pressed)
	if pressed and string.lower(bind) == "+voicerecord" then return true end
end

local function request()
	nonce = nonce % 255 + 1
	sent = SysTime()
	net.Start(E.READY)
	net.WriteUInt(nonce, 8)
	net.SendToServer()
end

local function muffle(data)
	local s = E.Session
	if not s or s.t < E.FINAL_BRAKE then return end
	if data.Channel == CHAN_VOICE or data.Channel == CHAN_VOICE2 then return end
	local volume = 1 - E.Ramp(s.t, E.FINAL_BRAKE, E.FREEZE)
	if volume == 0 then return false end
	data.Volume = (data.Volume or 1) * volume

	return true
end

local HOOKS = {
	PreRender = E.RenderRift,
	PostDraw2DSkyBox = E.Sky,
	PostDrawTranslucentRenderables = E.Dust,
	RenderScreenspaceEffects = E.Lens,
	PostDrawHUD = E.BehindMenus,
	DrawOverlay = E.Overlay,
	OnScreenSizeChanged = E.Resize,
	EntityEmitSound = muffle,
}

function E.Close()
	local s = E.Session
	if not s then return end
	E.Session = nil
	sent = nil
	hook.Remove("Think", E.ID)
	hook.Remove("PlayerBindPress", E.ID)
	for event in pairs(HOOKS) do hook.Remove(event, E.ID) end
	E.Lock(false)
	E.StopSound(s)
end

local function think()
	local s = E.Session
	if not s then return end
	local now = SysTime()
	local elapsed = now - s.start
	if elapsed >= E.END_TIME then
		E.Close()

		return
	end
	-- En cas d'avance exceptionnelle confirmée, attendre l'horloge du serveur
	-- sans rejouer une phrase. UpdateSound relancera alors le canal en pause.
	if elapsed < s.t then return end
	s.t = elapsed
	if s.t >= E.FREEZE and not s.locked then
		s.locked = true
		E.Lock(true)
		hook.Add("PlayerBindPress", E.ID, blockVoice)
	end
	-- Les retardataires doivent aussi pouvoir se recaler pendant le freinage.
	if now >= s.nextProbe and (not s.calibrated or s.pendingStart or s.t < E.FINAL_BRAKE - 1 or s.t > E.TITLE + 1) then
		s.nextProbe = now + PROBE_PERIOD
		request()
	end
	if s.t < (s.audioUntil or E.AUDIO_END) or s.audio or s.loading then E.UpdateSound(s, now) end
	if now >= (s.nextAsset or 0) then E.Prepare(s, now) end
	if s.t < E.TITLE then E.Evaluate(s) end
end

local function begin(serial, mode, start, now)
	E.Close()
	E.Session = {
		serial = serial,
		mode = mode,
		back = mode == E.BACK,
		start = start,
		t = now - start,
		nextProbe = now + PROBE_DELAY,
		openAfter = now,
		checkSound = now,
	}
	-- Couper aussi les sons, fantômes et transitions déjà en cours, sans attendre
	-- la réplication des données du personnage.
	local cyber = PP and PP.CyberPsychosis
	if cyber and cyber.ReleaseSenses then cyber.ReleaseSenses() end
	hook.Add("Think", E.ID, think)
	for event, callback in pairs(HOOKS) do hook.Add(event, E.ID, callback) end
	think()
end

-- La marge est réseau. Le curseur audio et les sous-titres gardent la même
-- horloge locale. Un paquet isolé, même en retard, ne déplace jamais le récit.
local function checkClock(s, start, now)
	s.calibrated = true
	local previous = s.pendingStart
	s.pendingStart = nil
	if math.abs(start - s.start) <= CLOCK_TOLERANCE then return end
	if not previous then
		s.pendingStart = start
		s.nextProbe = now + PROBE_DELAY

		return
	end
	if math.abs(previous - start) > CONFIRM_WINDOW then return end
	if start > s.start then
		if IsValid(s.audio) then s.audio:Pause() end
		if s.loading then
			s.loading = nil
			s.openAfter = now
		end
	end
	s.start = start
end

net.Receive(E.STATE, function()
	local serial = net.ReadUInt(16)
	local mode = net.ReadUInt(2)
	local s = E.Session
	if mode == 0 then
		if s and serial == s.serial then E.Close() end

		return
	end
	if mode ~= E.OUT and mode ~= E.BACK then return end
	local token = net.ReadUInt(8)
	local age = net.ReadFloat()
	local now = SysTime()
	local ply = LocalPlayer()
	local ping = IsValid(ply) and ply:Ping() * 0.001 or 0
	local rtt = ping
	if token ~= 0 then
		if token ~= nonce or not sent then return end
		rtt, sent = now - sent, nil
		-- Un chargement peut immobiliser le premier aller-retour d'un seul côté.
		-- Écarter cette mesure au lieu de décaler toute la narration d'un demi-retard.
		if s and rtt > math.Clamp(ping + 0.1, 0.18, MAX_RTT) then
			s.pendingStart = nil
			if not s.calibrated and not s.retried then
				s.retried = true
				s.nextProbe = now + PROBE_DELAY
			end

			return
		end
	end
	local offset = age + math.Clamp(rtt, 0, MAX_RTT) * 0.5
	if offset >= E.END_TIME then return end
	local start = now - offset
	if s and serial == s.serial then
		checkClock(s, start, now)

		return
	end
	begin(serial, mode, start, now)
end)

-- L’activation de la carte peut encore retenir les paquets sortants plusieurs
-- centaines de millisecondes après InitPostEntity. Chronométrer la première
-- lecture une fois le client dans sa boucle de jeu, sans compter ce chargement.
local READY_HOOK = E.ID .. "/ready"
local function onReady()
	hook.Remove("Think", READY_HOOK)
	request()
end

hook.Add("InitPostEntity", E.ID, function()
	hook.Add("Think", READY_HOOK, onReady)
end)
hook.Add("ShutDown", E.ID, E.Close)
hook.Add("PreCleanupMap", E.ID, E.Close)

