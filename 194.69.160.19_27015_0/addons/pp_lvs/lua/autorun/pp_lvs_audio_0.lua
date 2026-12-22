-- oink.industries
-- lua source: addons/pp_lvs/lua/autorun/pp_lvs_audio.lua
if SERVER then AddCSLuaFile() end

PPLVSAudio = PPLVSAudio or {}
local mix = PPLVSAudio
local VOLUME = "pp_lvs_volume"
local PACK_SOUND = "PP.LVS.VehicleSound"

-- Certaines variantes numérotées ne sont pas livrées par le pack ou le jeu.
-- Donner la priorité aux originaux lorsqu'ils sont présents. Aucun accès
-- disque n'est nécessaire dans les rappels de lecture.
local alternate = {
	["ambient/energy/zap4.wav"] = "ambient/energy/zap5.wav",
	["physics/metal/metal_solid_impact_hard2.wav"] = "physics/metal/metal_solid_impact_hard1.wav",
	["physics/metal/metal_solid_impact_hard3.wav"] = "physics/metal/metal_solid_impact_hard4.wav",
	["oblivion_drone/fx/arm1.wav"] = "oblivion_drone/fx/activate.wav",
	["oblivion_drone/fx/arm2.wav"] = "oblivion_drone/fx/mechbeep.wav",
	["oblivion_drone/fx/chatter1.wav"] = "oblivion_drone/fx/bwoop1.wav",
	["oblivion_drone/fx/chatter2.wav"] = "oblivion_drone/fx/bwoop2.wav",
	["oblivion_drone/fx/chatter3.wav"] = "oblivion_drone/fx/bwoop3.wav",
}
local fallback = {}
local function refreshFiles()
	for path, replacement in pairs(alternate) do
		fallback[path] = not file.Exists("sound/" .. path, "GAME")
			and file.Exists("sound/" .. replacement, "GAME") and replacement or nil
	end
end

refreshFiles()
hook.Add("GameContentChanged", "PP.LVS.Variants", refreshFiles)

local function normalized(value)
	local number = tonumber(value)
	if not number or number ~= number or number < 0 or number > 1 then return 1 end

	return number
end

local function isVehicle(ent)
	return ent.LVS or ent._LVS or ent.PPLVSVehicle
end

local function audioFile(name, spatial)
	if not isstring(name) or name == "" then return end
	local files = mix.Clips and mix.Clips[string.lower(name)]
	if not files then
		if name:find("/", 1, true) then files = name
		else
			local def = sound.GetProperties(name)
			files = def and def.sound
		end
	end
	if istable(files) and #files > 0 then files = files[math.random(#files)] end
	if not isstring(files) or files == "" then return end

	-- Le préfixe de spatialisation stéréo extérieure ne convient pas à l'habitacle.
	if spatial then return files end
	return (files:gsub("^[%^%*#@><]+", ""))
end

local function packSound(base,name)
	-- Les noms déclarés par le DLC LVS ne figurent pas dans le catalogue
	-- du pack. Leur réserver le même traitement sur les véhicules PP.
	return (IsValid(base) and base.PPLVSVehicle and (name:find("/", 1, true)
		or name:StartWith("LVS.") or name:StartWith("lvs.")))
		or (mix.Clips and mix.Clips[string.lower(name)])
end

if SERVER then
	util.AddNetworkString(PACK_SOUND)
	local meta = FindMetaTable("Entity")
	local original = mix.OriginalEmit or meta.EmitSound
	local active

	-- Le moteur résout le volume du sound script après l’appel à EmitSound.
	-- L’événement synchrone ne concerne que l’émission du groupe en cours.
	hook.Add("EntityEmitSound", "PP/LVS/ListenerVolume", function(data)
		local group = active
		if not group or group.source ~= data.Entity then return end
		active = nil
		data.Volume = (data.Volume or 1) * group.gain

		return true
	end)

	local function emitToGroup(gain, ent, path, level, pitch, volume, channel, flags, dsp, filter)
		if gain == 1 then
			return original(ent, path, level, pitch, volume, channel, flags, dsp, filter)
		end

		local previous = active
		active = {source = ent, gain = gain}
		local ok, err = pcall(original, ent, path, level, pitch, volume, channel, flags, dsp, filter)
		active = previous
		if not ok then error(err, 0) end
	end

	local function listenersAt(position, level)
		local audience = RecipientFilter()
		if level == 0 then
			audience:AddAllPlayers()
		else
			audience:AddPAS(position)
		end

		return audience
	end

	-- Les événements courts du pack doivent parvenir aux auditeurs, même si
	-- la zone visible du tireur ne contient pas la caméra de l'observateur.
	-- Réunir les occupants et l'ensemble audible dans un seul envoi.
	local function routeEmitter(ent)
		if not ent or not ent.PlayOnce then return end
		local originalOnce=ent.PPWorldOnce or ent.PlayOnce
		ent.PPWorldOnce=originalOnce
		function ent:PlayOnce(pitch,volume)
			local name=self:GetSound()
			if not packSound(self:GetBase(),name) then
				return originalOnce(self,pitch,volume)
			end
			local audience=listenersAt(self:GetPos(),self:GetSoundLevel())
			local vehicle=self:GetBase()
			if IsValid(vehicle) and vehicle.GetEveryone then
				for _,ply in ipairs(vehicle:GetEveryone()) do
					if IsValid(ply) then audience:AddPlayer(ply) end
				end
			end
			if audience:GetCount()==0 then return end
			-- L'ancienneté côté serveur ne garantit pas la disponibilité de
			-- l'émetteur côté client. Le même événement reste lisible même si
			-- le client rejoint la partie ou termine un chargement de modèle.
			local inside = self:GetSoundInterior()
			net.Start(PACK_SOUND)
			net.WriteEntity(self)
			net.WriteEntity(vehicle)
			net.WriteVector(self:GetPos())
			net.WriteString(name)
			net.WriteString(inside ~= name and inside or "")
			net.WriteUInt(self:GetSoundLevel(), 8)
			net.WriteInt(pitch or 100,9)
			net.WriteFloat(volume or 1)
			net.Send(audience)
		end
	end
	local function bindWorld()
		local def=scripted_ents.GetStored("lvs_soundemitter")
		if not def or not def.t then return end
		routeEmitter(def.t)
		for _,emitter in ipairs(ents.FindByClass("lvs_soundemitter")) do routeEmitter(emitter) end
	end
	hook.Add("InitPostEntity","PP.LVS.WorldEvents",bindWorld)
	hook.Add("OnReloaded","PP.LVS.WorldEvents",bindWorld)
	timer.Simple(0,bindWorld)

	local function groupListeners(audience)
		local recipients = audience:GetPlayers()
		local groups

		for i, ply in ipairs(recipients) do
			-- GetInfoNum peut renvoyer 0 même si la préférence n’existe pas encore.
			local gain = normalized(ply:GetInfo(VOLUME))
			if not groups and gain ~= 1 then
				groups = {}
				if i > 1 then
					groups[1] = RecipientFilter()
					for j = 1, i - 1 do groups[1]:AddPlayer(recipients[j]) end
				end
			end
			if groups and gain > 0 then
				if not groups[gain] then groups[gain] = RecipientFilter() end
				groups[gain]:AddPlayer(ply)
			end
		end

		return groups
	end

	function mix.Play(path, position, level, pitch, volume, dsp)
		path = fallback[path] or path
		local groups = groupListeners(listenersAt(position, level))
		if not groups then return sound.Play(path, position, level, pitch, volume, dsp) end

		for gain, audience in pairs(groups) do
			EmitSound(path, position, 0, CHAN_AUTO, (volume or 1) * gain, level, 0, pitch, dsp, audience)
		end
	end

	function mix.Route(ent, ...)
		local path, level, pitch, volume, channel, flags, dsp, filter = ...
		if not isstring(path) or (flags or 0) ~= 0 or volume == 0 then return original(ent, ...) end

		if ent.PPLVSVehicle then path = fallback[path] or path end
		-- Un canal réservé interrompt le son précédent sur les rafales proches.
		if ent.PPLVSVehicle and channel==CHAN_WEAPON and path:find("/",1,true)
			and not path:lower():find("loop",1,true) then channel=CHAN_AUTO end
		local audience = filter or listenersAt(ent:GetPos(), level)
		-- Certains effets brefs sont émis directement par le véhicule sur le serveur.
		-- Conserver le filtre d'origine et réserver une seule lecture à chaque occupant.
		if ent.LVS and ent.GetEveryone and packSound(ent,path)
			and not path:lower():find("loop", 1, true) then
			local crew = ent:GetEveryone()
			if #crew > 0 then
				local clip = audioFile(path)
				if clip then
					local remaining = RecipientFilter()
					local present = {}
					for _, ply in ipairs(audience:GetPlayers()) do
						present[ply] = true
						remaining:AddPlayer(ply)
					end
					for _, ply in ipairs(crew) do
						if IsValid(ply) and (not filter or present[ply]) then
							remaining:RemovePlayer(ply)
							local gain = normalized(ply:GetInfo(VOLUME))
							if gain > 0 then
								local only = RecipientFilter()
								only:AddPlayer(ply)
								original(ply, clip, 0, pitch or 100, gain * (volume or 1), CHAN_AUTO, 0, dsp, only)
							end
						end
					end
					if remaining:GetCount() == 0 then return end
					audience, filter = remaining, remaining
				end
			end
		end
		local groups = groupListeners(audience)
		if not groups then
			if not filter and path==select(1,...) and channel==select(5,...) then return original(ent, ...) end
			return original(ent, path, level, pitch, volume, channel, flags, dsp, filter)
		end

		for gain, audience in pairs(groups) do
			emitToGroup(gain, ent, path, level, pitch, volume, channel, flags, dsp, audience)
		end
	end

	if not mix.OriginalEmit then
		mix.OriginalEmit = original
		function meta:EmitSound(...)
			if not isVehicle(self) then return original(self, ...) end

			return mix.Route(self, ...)
		end
	end

	return
end

local master = CreateClientConVar(VOLUME, "1", true, true, "Volume général des véhicules LVS", 0, 1)
local gain = normalized(master:GetFloat())
local EMITTER = "lvs_soundemitter"
local TIMER = "PP.LVS.SoundMix"
local NATIVE_FILTER = "!!!lvs_fps_rape_fixer"
local PP_FILTER = "PP.LVS.SoundGain"

function mix.Volume(value)
	return gain * (value or 1)
end

local mixEmitter

local directed = false

-- Les sons spatialisés des effets n'ont pas d'entité permettant d'en déterminer l’origine.
function mix.Play(path, ...)
	if gain == 0 then return end
	path = fallback[path] or path
	if gain == 1 then return sound.Play(path, ...) end

	local previous = directed
	directed = true
	local ok, err = pcall(sound.Play, path, ...)
	directed = previous
	if not ok then error(err, 0) end
end

function mix.Cue(path)
	if gain == 1 then return surface.PlaySound(path) end
	if gain == 0 then return end

	return mix.Play(path, EyePos(), 0, 100, 1)
end

local function apply()
	gain = normalized(master:GetFloat())
	local native = GetConVar("lvs_volume")
	if native and LVS then LVS.EngineVolume = normalized(native:GetFloat()) * gain end
end

local function changed(name, _, value)
	-- Une lecture ponctuelle peut arriver dans la même image que la sortie
	-- du mode muet. Appliquer le curseur avant le prochain rappel moteur.
	if name == VOLUME then gain = normalized(value) end
	-- Le callback LVS met également EngineVolume à jour pendant ce tick.
	timer.Create(TIMER, 0, 1, function()
		apply()
		for _, ent in ipairs(ents.FindByClass(EMITTER)) do mixEmitter(ent) end
	end)
end

cvars.AddChangeCallback(VOLUME, changed, TIMER)
cvars.AddChangeCallback("lvs_volume", changed, TIMER)

local function engineLoop(class)
	return class:EndsWith("_engine") or class == "lvs_starfighter_soundemitter"
		or class == "lvs_fakehover_soundemitter"
end

local soundPaths = {}
local pathCount = 0

local function availableAgain(path)
	if not isstring(path) or #path > 260 then return false end
	local cached = soundPaths[path]
	if cached and (cached.ready or RealTime() < cached.retry) then return cached.ready end
	local clean = path:gsub("^[^%w_]+", ""):gsub("\\", "/")
	if clean:find("..", 1, true) or not clean:find("/", 1, true) then return false end

	local ready = file.Exists("sound/" .. clean, "GAME")
	if pathCount >= 256 then soundPaths, pathCount, cached = {}, 0, nil end
	if not cached then pathCount = pathCount + 1 end
	soundPaths[path] = {ready = ready, retry = RealTime() + 5}

	return ready
end

hook.Add("GameContentChanged", "PP/LVS/AudioFiles", function()
	soundPaths, pathCount = {}, 0
end)

local function cabinSeat(base)
	local ply = LocalPlayer()
	if not IsValid(base) or not IsValid(ply) or not ply:InVehicle() or not ply.lvsGetVehicle
		or ply:lvsGetVehicle() ~= base then return end
	local pod = ply:GetVehicle()
	if IsValid(pod) then return pod, ply end
end

-- Les variantes d’un même son peuvent être montées à des moments différents.
local function readyClip(name, spatial)
	local path = audioFile(name, spatial)
	if path and availableAgain(path) then return path end
	local files = mix.Clips and mix.Clips[string.lower(name)]
	if not istable(files) then return end

	for _, variant in ipairs(files) do
		if availableAgain(variant) then
			if spatial then return variant end

			return (variant:gsub("^[%^%*#@><]+", ""))
		end
	end
end

local function cabinClip(outside, inside, pod)
	local interior = not pod:GetThirdPersonMode()
	if interior and isstring(inside) and inside ~= "" then
		local path = readyClip(inside)
		if path then return path end
	end

	return readyClip(outside)
end

local cabinPlayback = false
local function localClip(ply, path, pitch, volume)
	if not path then return false end
	if gain <= 0 or volume == 0 then return true end
	cabinPlayback = true
	local ok, err = pcall(ply.EmitSound, ply, path, 0, pitch or 100, mix.Volume(volume), CHAN_AUTO)
	cabinPlayback = false
	if not ok then ErrorNoHalt("[PP LVS] " .. tostring(err) .. "\n") end

	return ok
end

function mix.CabinPlay(vehicle, name, pitch, volume)
	local pod, ply = cabinSeat(vehicle)
	if pod then return localClip(ply, cabinClip(name, nil, pod), pitch, volume) end
end

function mix.PlayContact(vehicle, name, position, level, pitch, volume)
	if gain <= 0 or volume == 0 then return true end
	if mix.CabinPlay(vehicle, name, pitch, volume) then return true end
	local path = readyClip(name, true)
	if not path then return false end

	mix.Play(path, position, level, pitch, volume)

	return true
end

net.Receive(PACK_SOUND, function()
	local emitter = net.ReadEntity()
	local vehicle, position = net.ReadEntity(), net.ReadVector()
	local outside, inside = net.ReadString(), net.ReadString()
	local level, pitch, volume = net.ReadUInt(8), net.ReadInt(9), net.ReadFloat()
	if gain <= 0 or volume <= 0 then return end
	local pod, ply = cabinSeat(vehicle)
	if pod and localClip(ply, cabinClip(outside, inside, pod), pitch, volume) then return end

	local path = readyClip(outside, true) or audioFile(outside, true)
	if not path then return end
	-- Ne jamais raccrocher un son à un index Source qui vient d'être réutilisé.
	if IsValid(emitter) and emitter:GetClass() == EMITTER and emitter.GetBase and emitter.GetSound
		and IsValid(vehicle) and emitter:GetBase() == vehicle and emitter:GetSound() == outside then
		emitter:EmitSound(path, level, pitch, volume, CHAN_AUTO)
	else
		mix.Play(path, position, level, pitch, volume)
	end
end)

local function adjust(data)
	if cabinPlayback then return end
	local vehicle = data.Entity
	local contact, layer
	if IsValid(vehicle) and vehicle.PPC12Contact then
		local clip = string.lower(data.SoundName or "")
		if clip:find("c12_step_", 1, true) or clip:StartWith("lvs.c12_step") then
			layer = clip:find("servo", 1, true) and "servo" or "step"
			contact = vehicle.PPC12Contact
			if (contact[layer] or 0) > CurTime() then return false end
		end
	end
	local native = mix.NativeSoundFilter
	local result
	if native and data.Entity then result = native(data) end
	-- La base conserve les absences pour toute la partie. Le Workshop peut finir
	-- de monter ses fichiers après le premier essai sur un serveur dédié.
	if result == false then
		if not availableAgain(data.SoundName) then return false end
		result = true
	end
	-- Laisser l'appui de secours choisir une autre variante si le moteur refuse celle-ci.
	if contact and (data.Volume or 1) > 0 then contact[layer] = CurTime() + contact.window end
	if gain == 1 or (data.Volume or 1) <= 0 then return result end

	local ent = data.Entity
	local valid = IsValid(ent)
	local class = valid and ent:GetClass() or ""
	local path = data.SoundName or ""
	if not directed and not (valid and isVehicle(ent)) and not class:StartWith("lvs_") then
		local original = data.OriginalSoundName or ""
		if not path:find("^[%^%*#@><]*lvs/") and not path:find("^[%^%*#@><]*oblivion_drone/")
			and not original:StartWith("LVS.") and not original:StartWith("lvs.") then return result end
	end

	if bit.band(data.Flags or 0, SND_CHANGE_VOL) ~= 0 then
		if engineLoop(class) or (class == EMITTER and ent.PPMixed) then return result end
	end
	if LVS and data.Volume == LVS.EngineVolume and (path:find("engine_start", 1, true)
		or path:find("jetski_off", 1, true) or path:find("asian_aaa_", 1, true)) then return result end
	data.Volume = mix.Volume(data.Volume)

	return true
end

local function prepareCabin(ent)
	local once = ent.PPOriginalOnce or ent.PlayOnce
	local start = ent.PPOriginalStart or ent.StartSounds
	if not once or not start then return end
	ent.PPOriginalOnce, ent.PPOriginalStart = once, start

	function ent:PlayOnce(pitch, volume)
		local pod, ply = cabinSeat(self:GetBase())
		if pod then
			local path = cabinClip(self:GetSound(), self:GetSoundInterior(), pod)
			if localClip(ply, path, pitch, volume) then return end
		end
		-- CHAN_WEAPON coupe le son précédent à chaque nouvel événement du
		-- même émetteur. Garder la position 3D et le fichier extérieur du pack.
		local name=self:GetSound()
		if not pod and self.GetSoundLevel and packSound(self:GetBase(),name) then
			if gain<=0 or volume==0 then return end
			local path = readyClip(name, true)
			if path then
				self:EmitSound(path,self:GetSoundLevel(),pitch or 100,volume or 1,CHAN_AUTO)
				return
			end
		end
		return once(self, pitch, volume)
	end

	function ent:StartSounds()
		self.PPCabinPod, self.PPCabinView = nil, nil
		local pod, ply = cabinSeat(self:GetBase())
		if pod then
			local path = cabinClip(self:GetSound(), self:GetSoundInterior(), pod)
			local patch = path and CreateSound(ply, path)
			if patch then
				patch:SetSoundLevel(0)
				cabinPlayback = true
				local played = pcall(patch.PlayEx, patch, gain, 100)
				cabinPlayback = false
				if played then
					self.PPCabinPod, self.PPCabinView = pod, pod:GetThirdPersonMode()
					self.snd = patch
					self.PPLastGain, self.PPLastLoop = gain, patch
					return
				end
			end
		end
		return start(self)
	end
end

mixEmitter = function(ent)
	if not IsValid(ent) or ent:GetClass() ~= EMITTER or not isfunction(ent.HandleSounds) then return end
	if ent.PPHandleMix == ent.HandleSounds and ent.PPMixed == mixEmitter then return end
	local original = ent.PPOriginalSounds or ent.HandleSounds
	ent.PPOriginalSounds = original
	ent.PPMixed = mixEmitter
	prepareCabin(ent)

	local function handle(self, ...)
		if self.PPOriginalStart then
			local pod = cabinSeat(self:GetBase())
			if (self.PPCabinPod and self.PPCabinPod ~= pod) or (pod and not self.PPCabinPod and self.PPCabinTried ~= pod)
				or (pod and self.PPCabinPod and self.PPCabinView ~= pod:GetThirdPersonMode()) then
				self:RemoveSounds()
				self:StartSounds()
			end
			self.PPCabinTried = pod
			if self.PPCabinPod and self.snd then
				if self.PPLastGain ~= gain then
					self.snd:ChangeVolume(gain)
					self.PPLastGain = gain
				end
				return
			end
		end
		original(self, ...)
		if gain == 1 and self.PPLastGain == 1 then return end
		if self.snd_int then
			local ply = LocalPlayer()
			local seat = ply:GetVehicle()
			local inside = IsValid(seat) and ply:lvsGetVehicle() == self:GetBase()
				and ply:GetViewEntity() == ply and not seat:GetThirdPersonMode()
			self.snd_int:ChangeVolume(inside and gain or 0)
			if self.snd then self.snd:ChangeVolume(inside and 0 or gain) end
		elseif self.snd and (self.PPLastGain ~= gain or self.PPLastLoop ~= self.snd) then
			self.snd:ChangeVolume(gain)
		end
		self.PPLastGain, self.PPLastLoop = gain, self.snd
	end

	ent.PPHandleMix = handle
	ent.HandleSounds = handle
end

local function bind()
	-- Les packs chargés en différé peuvent initialiser les effets avant les sons.
	if not mix.Clips and file.Exists("pp_lvs_vehicules/sons.lua", "LUA") then include("pp_lvs_vehicules/sons.lua") end
	apply()
	local current = hook.GetTable().EntityEmitSound or {}
	local filter = current[NATIVE_FILTER]
	if filter then
		hook.Remove("EntityEmitSound", PP_FILTER)
		if filter ~= adjust and filter ~= mix.MixFilter then mix.NativeSoundFilter = filter end
		hook.Add("EntityEmitSound", NATIVE_FILTER, adjust)
	else
		mix.NativeSoundFilter = nil
		hook.Add("EntityEmitSound", PP_FILTER, adjust)
	end
	mix.MixFilter = adjust
	for _, ent in ipairs(ents.FindByClass(EMITTER)) do mixEmitter(ent) end
end

local function prepareEmitter(ent)
	if ent:GetClass() ~= EMITTER then return end
	if isfunction(ent.HandleSounds) then mixEmitter(ent) return end

	-- Sur un serveur dédié, la classe est connue avant les méthodes de l’entité.
	timer.Simple(0, function()
		if not IsValid(ent) then return end
		if isfunction(ent.HandleSounds) then mixEmitter(ent) return end

		timer.Simple(0.25, function() mixEmitter(ent) end)
	end)
end

hook.Remove("OnEntityCreated", "PP.LVS.SoundEmitter")
hook.Add("NetworkEntityCreated", "PP.LVS.SoundEmitter", prepareEmitter)
hook.Add("InitPostEntity", TIMER, bind)
hook.Add("OnReloaded", TIMER, bind)
timer.Simple(0, bind)

