-- oink.industries
-- lua source: addons/drones_rewrite/lua/dronesrewrite/client/hellsrc.lua
-- This is clientside only shit
-- To summon hell try your chance by shooting yourself with hell skulls
-- Drone - Devil

local Hell = false
local Video = nil
local Noise = nil
local Scream = nil
local ActiveEmitter = nil

local cache = { }
local timercache = { }
local soundcache = { }
local modelcache = { }
local timerCounter = 0

local debrisrand = {
	'models/props_debris/concrete_chunk02b.mdl', 
	'models/props_debris/concrete_chunk02a.mdl', 
	'models/props_debris/broken_pile001a.mdl', 
	'models/props_debris/concrete_chunk01a.mdl'
}

local mdl = {
	"models/Gibs/HGIBS.mdl",
	"models/Gibs/HGIBS_rib.mdl",
	"models/Gibs/HGIBS_scapula.mdl",
	"models/Gibs/HGIBS_spine.mdl",
	"models/props_c17/doll01.mdl",
	"models/props_junk/sawblade001a.mdl",
	"models/props_debris/concrete_chunk03a.mdl",
	"models/props_debris/concrete_chunk04a.mdl"
}

local matRoom = Material("stuff/misc/room")

local blockedTools = {
	"phys_swap",
	"slot",
	"invnext",
	"invprev",
	"lastinv",
	"gmod_tool",
	"gmod_toolmode"
}

local no_drawing = {
	CHudHealth = true,
	CHudBattery = true,
	CHudCrosshair = true,
	CHudAmmo = true,
	CHudSecondaryAmmo = true,
	NetGraph = true
}

local eff_tab_black = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = -1,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 0,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0
}

local eff_tab_dynamic = {
	["$pp_colour_addr"] = 0,
	["$pp_colour_addg"] = 0,
	["$pp_colour_addb"] = 0,
	["$pp_colour_brightness"] = 0,
	["$pp_colour_contrast"] = 1,
	["$pp_colour_colour"] = 1,
	["$pp_colour_mulr"] = 0,
	["$pp_colour_mulg"] = 0,
	["$pp_colour_mulb"] = 0
}

local CreatePhysModel = function(modelPath)
	local ent = ents.CreateClientProp()
	if not IsValid(ent) then return nil end

	ent:SetModel(modelPath)
	ent:PhysicsInit(SOLID_VPHYSICS)
	ent:SetMoveType(MOVETYPE_VPHYSICS)
	ent:SetSolid(SOLID_VPHYSICS)

	table.insert(modelcache, ent)

	return ent
end

local CreateModel = function(modelPath, isragdoll)
	local ent

	if isragdoll then
		ent = ClientsideRagdoll(modelPath)
	else
		ent = ClientsideModel(modelPath, RENDERGROUP_OTHER)
	end
	
	if IsValid(ent) then
		table.insert(modelcache, ent)
	end
	
	return ent
end

local AddSound = function(name)
	local ply = LocalPlayer()
	if not IsValid(ply) then return nil end

	local snd = CreateSound(ply, name)
	if snd then
		table.insert(soundcache, snd)
	end
	
	return snd
end

local NewHookAdd = function(str, name, func)
	--name = "dronesrewrite_hell_hooks" .. name
	hook.Add(str, name, func)
	
	table.insert(cache, {
		str = str,
		name = name
	})
end

local NewTimerSimple = function(time, func)
	timerCounter = timerCounter + 1
	local name = "dronesrewrite_hell_timers" .. timerCounter
	timer.Create(name, time, 1, func)
	
	table.insert(timercache, {
		name = name
	})
end

local StopTimers = function()
	for k, v in pairs(timercache) do
		timer.Remove(v.name)
	end
	table.Empty(timercache)
	timerCounter = 0
end

local RemoveHooks = function()
	for k, v in pairs(cache) do
		hook.Remove(v.str, v.name)
	end
	table.Empty(cache)
end

local StopSounds = function()
	for k, v in pairs(soundcache) do
		if v then v:Stop() end
	end
	table.Empty(soundcache)
end

local RemoveModels = function()
	for k, v in pairs(modelcache) do
		if IsValid(v) then
			SafeRemoveEntity(v)
		end
	end
	table.Empty(modelcache)
end

local function CleanupEmitter()
	if ActiveEmitter then
		ActiveEmitter:Finish()
		ActiveEmitter = nil
	end
end

local function End()
	local ply = LocalPlayer()

	if IsValid(ply) then
		local snd = CreateSound(ply, "ambient/gas/steam2.wav")
		if snd then
			snd:Play()
			snd:ChangePitch(250, 0)
		end
				
		hook.Add("RenderScreenspaceEffects", "dronesrewrite_hell_renderend", function()
			DrawColorModify(eff_tab_black)
			DrawMaterialOverlay("effects/tvscreen_noise002a", 0)
		end)

		surface.PlaySound("hl1/ambience/port_suckin1.wav")
		surface.PlaySound("hl1/ambience/particle_suck2.wav")

		timer.Create("dronesrewrite_hell_end_seq", 4, 1, function()
			if snd then
				snd:Stop()
				snd = nil
			end
			hook.Remove("RenderScreenspaceEffects", "dronesrewrite_hell_renderend")

			local Const = 1
			hook.Add("RenderScreenspaceEffects", "dronesrewrite_hell_renderend2", function()
				Const = Lerp(math.min(1, FrameTime() * 0.3), Const, 0)
				if Const <= 0.05 then
					hook.Remove("RenderScreenspaceEffects", "dronesrewrite_hell_renderend2")
					return
				end

				eff_tab_dynamic["$pp_colour_addr"] = Const * 0.1
				eff_tab_dynamic["$pp_colour_addg"] = Const * 0.1
				eff_tab_dynamic["$pp_colour_addb"] = 0
				eff_tab_dynamic["$pp_colour_brightness"] = -Const
				eff_tab_dynamic["$pp_colour_contrast"] = 1 + Const * 0.9
				eff_tab_dynamic["$pp_colour_colour"] = 1
				eff_tab_dynamic["$pp_colour_mulr"] = Const * 5
				eff_tab_dynamic["$pp_colour_mulg"] = Const
				eff_tab_dynamic["$pp_colour_mulb"] = 0
				
				DrawColorModify(eff_tab_dynamic)
				
				DrawBloom(Const * 1, Const, Const, Const, Const, Const, Const, Const, Const)
				DrawSharpen(Const * 0.7, Const * 4)
				DrawMotionBlur(Const * 0.3, Const, Const * 0.01)

				DrawToyTown(Const * 8, ScrH())
			end)

			local lp = LocalPlayer()
			if IsValid(lp) then
				local endSnd = CreateSound(lp, "drones/hell/screamshorror.wav")
				if endSnd then
					endSnd:Play()
					endSnd:ChangePitch(110, 0)

					timer.Create("dronesrewrite_hell_endsnd_fade", 14, 1, function()
						if endSnd then
							endSnd:ChangeVolume(0, 5)
							timer.Simple(5, function()
								if endSnd then endSnd:Stop() end
							end)
						end
					end)
				end

				util.ScreenShake(lp:GetPos(), 3, 55, 5, 1000)
			end
			surface.PlaySound("ambient/machines/machine1_hit2.wav")
		end)
	end

	RemoveHooks()
	StopTimers()
	StopSounds()
	RemoveModels()
	CleanupEmitter()
		
	timer.Remove("dronesrewrite_loopscreamer")
			
	if Noise then
		Noise:Stop()
		Noise = nil
	end
	if Scream then
		Scream:Stop()
		Scream = nil
	end

	if IsValid(ply) then
		ply:SetNoDraw(false)
		ply:DrawViewModel(true)
	end
			
	Hell = false
end

local function EnableHell()
	local Models = { }
	local Scrap = { }
	local DebrisList = { }
	
	local Const = 0

	local function AddRender()
		NewHookAdd("RenderScreenspaceEffects", "dronesrewrite_hell_render", function()
			eff_tab_dynamic["$pp_colour_addr"] = Const * 0.1
			eff_tab_dynamic["$pp_colour_addg"] = Const * 0.1
			eff_tab_dynamic["$pp_colour_addb"] = 0
			eff_tab_dynamic["$pp_colour_brightness"] = -Const
			eff_tab_dynamic["$pp_colour_contrast"] = 1 + Const * 0.9
			eff_tab_dynamic["$pp_colour_colour"] = 1
			eff_tab_dynamic["$pp_colour_mulr"] = Const * 5
			eff_tab_dynamic["$pp_colour_mulg"] = Const
			eff_tab_dynamic["$pp_colour_mulb"] = 0
			
			DrawColorModify(eff_tab_dynamic)
			
			DrawBloom(Const * 1, Const, Const, Const, Const, Const, Const, Const, Const)
			DrawSharpen(Const * 0.7, Const * 4)
			DrawMotionBlur(Const * 0.3, Const, Const * 0.01)
		end)
	end

	local function MakeNoise(tiem)
		local snd = AddSound("ambient/gas/steam2.wav")
		if snd then
			snd:Play()
			snd:ChangePitch(250, 0)
		end
			
		NewHookAdd("RenderScreenspaceEffects", "dronesrewrite_hell_render", function()
			DrawColorModify(eff_tab_black)
			DrawMaterialOverlay("effects/tvscreen_noise002a", 0)
		end)
			
		NewTimerSimple(tiem, function()
			if snd then snd:Stop() end
			AddRender()
		end)
	end

	local function LastScene()
		local staticPos
		local newAng
		local toChangeAng
		local screamer
			
		NewHookAdd("ShouldDrawLocalPlayer", "dronesrewrite_hell_govno", function() return false end)
			
		NewHookAdd("CalcView", "dronesrewrite_hell_lastScene", function(ply, pos, ang, fov)
			if not staticPos then staticPos = pos end
			if not newAng then newAng = ang end
			if not toChangeAng then toChangeAng = Angle(0, newAng.y + 180, 0) end

			if not IsValid(screamer) then
				local spawnAng = Angle(0, newAng.y, newAng.r)
				
				screamer = CreateModel("models/Zombie/Poison.mdl")
				if IsValid(screamer) then
					screamer:SetPos(pos - Vector(0, 0, 60) - spawnAng:Forward() * 50)
					screamer:SetAngles(spawnAng)
					screamer:SetModelScale(1.2, 0)
					screamer:Spawn()
					screamer:SetSequence(2)
				end

				local lp = LocalPlayer()
				if IsValid(lp) then
					local dlight = DynamicLight(lp:EntIndex())
					if dlight then
						dlight.pos = pos - spawnAng:Forward() * 40
						dlight.r = 255
						dlight.g = 0
						dlight.b = 0
						dlight.brightness = 10
						dlight.Decay = 300
						dlight.Size = 2000
						dlight.DieTime = CurTime() + 0.7
					end
				end
			end

			newAng = LerpAngle(0.25, newAng, toChangeAng + AngleRand() * 0.06)

			local view = { }
			view.origin = staticPos
			view.angles = newAng
			view.fov = fov
			
			return view
		end)
		
		surface.PlaySound("vo/npc/male01/pain07.wav")
			
		NewTimerSimple(0.3, function() surface.PlaySound("npc/stalker/go_alert2a.wav") end)
			
		NewTimerSimple(3, function()
			surface.PlaySound("hl1/ambience/particle_suck2.wav")
					
			End()
			if IsValid(screamer) then screamer:Remove() end
					
			local snd = AddSound("hl1/ambience/deadsignal2.wav")
			if snd then snd:Play() end
				
			surface.PlaySound("beams/beamstart5.wav")
				
			NewHookAdd("RenderScreenspaceEffects", "homoef", function()
				DrawColorModify(eff_tab_black)
				DrawMaterialOverlay("effects/tvscreen_noise002a", 0)
			end)
						
			NewTimerSimple(10, function()
				if snd then snd:Stop() end
								
				End()
			end)
		end)
	end

	AddRender()

	local function MakeCorpse()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local plyPos = ply:GetPos()

		sound.Play("npc/zombie/zombie_alert1.wav", plyPos, 90, math.random(40, 70))

		local tr = util.TraceLine({
			start = plyPos,
			endpos = plyPos + vector_up * 5000,
			filter = ply
		})

		local x = math.random(0, 360)
		tr = util.TraceLine({
			start = tr.HitPos,
			endpos = tr.HitPos + Vector(math.cos(x), math.sin(x), 0) * math.random(1000, 2000),
			filter = ply
		})

		tr = util.TraceLine({
			start = tr.HitPos,
			endpos = tr.HitPos - vector_up * 20000,
			filter = ply
		})

		local pos = tr.HitPos - tr.HitNormal * 8

		local corpse = CreateModel("models/Humans/Charple02.mdl")
		if IsValid(corpse) then
			corpse:SetAngles(Angle(-70, math.random(0, 360), 0))
			corpse:SetNoDraw(false)
			corpse:DrawShadow(true)
			corpse:SetPos(pos)
		end
	end

	local function MakeGuys()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local plyPos = ply:GetPos()

		local tr = util.TraceLine({
			start = plyPos,
			endpos = plyPos + Vector(0, 0, 10000),
			filter = ply
		})

		local x = math.random(0, 360)
		tr = util.TraceLine({
			start = tr.HitPos + tr.HitNormal * 32,
			endpos = tr.HitPos + Vector(math.cos(x), math.sin(x), 0) * math.random(1000, 2000),
			filter = ply
		})

		tr = util.TraceLine({
			start = tr.HitPos + tr.HitNormal * 32,
			endpos = tr.HitPos - vector_up * 20000,
			filter = ply
		})

		local pos = tr.HitPos

		ParticleEffect("fire_test2", pos, Angle(0, 0, 0))

		NewTimerSimple(2.2, function()
			local lp = LocalPlayer()
			if not IsValid(lp) then return end

			sound.Play("vo/npc/male01/no02.wav", lp:GetPos(), 75, math.random(70, 90), 1)

			local guy = CreateModel("models/Humans/Group01/Male_Cheaple.mdl")
			if IsValid(guy) then
				guy:SetModelScale(2, 0)
				guy:SetAngles(Angle(0, (lp:GetPos() - pos):Angle().y, 0))
				guy:SetPos(pos)
				guy:SetMaterial("models/flesh")
				guy:SetColor(Color(255, 0, 0))
				guy:Spawn()
				
				NewTimerSimple(math.Rand(1, 3), function()
					if IsValid(guy) then guy:Remove() end
				end)
			end
		end)
	end
	
	local function MakeCamera()
		local moan = AddSound("ambient/voices/crying_loop1.wav")
		if moan then
			moan:Play()
			moan:ChangePitch(math.random(50, 60), 0)
		end

		surface.PlaySound("npc/zombie/foot_slide" .. math.random(1, 3) .. ".wav")
		surface.PlaySound("npc/barnacle/barnacle_tongue_pull" .. math.random(1, 3) .. ".wav")

		NewHookAdd("HUDPaint", "dronesrewrite_drawshit", function()
			surface.SetMaterial(matRoom)
			surface.SetDrawColor(255, 255, 255, 255)

			local movex = math.random(-600, 0)
			local movey = math.random(-600, 0)
			surface.DrawTexturedRect(movex, movey, ScrW() - movex, ScrH() - movey)
		end)

		NewTimerSimple(math.Rand(0.1, 0.2), function()
			hook.Remove("HUDPaint", "dronesrewrite_drawshit")	
			if moan then moan:Stop() end
		end)
	end
	
	local crying
	NewTimerSimple(3.5, function()
		crying = AddSound("ambient/voices/crying_loop1.wav")
		if crying then crying:Play() end
		
		for i = 1, 6 do
			NewTimerSimple(math.Rand(1, 8), function()
				local lp = LocalPlayer()
				if IsValid(lp) then
					util.ScreenShake(lp:GetPos(), 30, 7, 4, 1000)
				end
				surface.PlaySound("physics/concrete/boulder_impact_hard" .. math.random(1, 4) .. ".wav")
			end)
		end
	end)
	
	NewTimerSimple(7, function()
		NewTimerSimple(5, function() MakeNoise(3) end)
		
		NewTimerSimple(6, function()
			if crying then crying:Stop() end
			Const = 1.2 -- instant shit

			for i = 1, 200 do
				MakeCorpse()
			end

			NewHookAdd("HUDShouldDraw", "dronesrewrite_hell_nohuddraw", function(name)
				if no_drawing[name] then return false end
			end)

			NewHookAdd("PlayerBindPress", "dronesrewrite_hell_shitmenu", function(ply, bind, p)
				for k, v in ipairs(blockedTools) do
					if bind:find(v) then return true end
				end
			end)

			--for i = 1, 10 do
				local snd666 = AddSound("drones/hell/666.wav")
				if snd666 then snd666:Play() end
			--end
		
			-- Безопасная замена устаревших и небезопасных вызовов sound.PlayURL локальными звуковыми патчами
			Noise = AddSound("hl1/ambience/deadsignal2.wav")
			if Noise then
				Noise:Play()
				Noise:ChangeVolume(0.6, 0)
			end

			Scream = AddSound("drones/hell/screamshorror.wav")
			if Scream then
				Scream:Play()
				Scream:ChangePitch(90, 0)
			end

			--NewHookAdd("HUDShouldDraw", "nohud", function() return false end)

			--[[local ang = LocalPlayer():EyeAngles()

			NewHookAdd("CalcView", "dronesrewrite_makeshitstatic", function(ply, _pos, _ang, fov)
				local view = { }
				view.origin = _pos
				view.angles = ang
				view.fov = fov
    
    			ang = Lerp(0.2, ang, _ang)

				return view
			end)]]

			local ply = LocalPlayer()
			if IsValid(ply) then
				ply:SetNoDraw(true)
				ply:DrawViewModel(false)

				local plyPos = ply:GetPos()
				for i = 1, 300 do
					local e = CreateModel("models/weapons/w_bugbait.mdl")
					if IsValid(e) then
						e:SetModelScale(math.random(200, 300), 0)
						e:SetAngles(Angle(90, 0, 0))
						
						local vec = VectorRand() * 12000
						vec.z = math.abs(vec.z) / 3
						e:SetPos(plyPos + vec)
						e:Spawn()

						e.RotDir = math.random(-1, 1)
						e.ZDist = math.Rand(1, 10)
						e.ZSpeed = math.Rand(0.3, 1.1)
						
						Models[i] = e
					end
				end
				
				sound.Play("npc/stalker/go_alert2a.wav", plyPos, math.random(50, 120), math.random(30, 70), 1)
				util.ScreenShake(plyPos, 3, 55, 5, 1000)
			end

			timer.Create("dronesrewrite_loopscreamer", 1.5, 0, function()
				local lp = LocalPlayer()
				if not IsValid(lp) then return end
				local lpPos = lp:GetPos()
				sound.Play("vo/ravenholm/madlaugh03.wav", lpPos, 100, math.random(60, 80), 1)
				util.ScreenShake(lpPos, 3, 55, 5, 1000)
			end)
			
			NewTimerSimple(9, function()
				local lp = LocalPlayer()
				if not IsValid(lp) then return end

				local dlight = DynamicLight(lp:EntIndex())
				if dlight then
					dlight.pos = Vector(-2224.216797, -2918.063721, 2354.03125)
					dlight.r = 255
					dlight.g = 0
					dlight.b = 0
					dlight.brightness = 16
					dlight.Decay = 1000
					dlight.Size = 2000
					dlight.DieTime = CurTime() + 2
				end

				local pos = lp:GetPos() + Vector(0, 0, 120)
				local ang = Angle(0, lp:GetAngles().y, 0)

				local tr = util.TraceLine({
					start = pos,
					endpos = pos + ang:Forward() * 86,
					filter = lp
				})

				local rag_pos = tr.HitPos + tr.HitNormal * 32 - Vector(0, 0, 100)

				for i = 1, 16 do
					sound.Play("npc/stalker/go_alert2a.wav", lp:GetPos(), 120, 80, 1)
				end

				local charple = CreateModel("models/Humans/Charple01.mdl")
				if IsValid(charple) then
					charple:SetModelScale(1.5, 0)
					charple:SetAngles(ang + Angle(0, 180, 0))
					charple:SetColor(Color(255, 0, 0))
					charple:SetPos(rag_pos)
					charple:Spawn()
				end

				ParticleEffect("fire_test2", rag_pos, Angle(0, 0, 0))

				NewHookAdd("CalcView", "dronesrewrite_doshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = pos + VectorRand()
					view.angles = ang
					view.fov = fov + math.random(-80, -50)
					
					return view
				end)
				
				NewTimerSimple(1, function() 
					MakeNoise(0.5)
					if IsValid(charple) then charple:Remove() end
					hook.Remove("CalcView", "dronesrewrite_doshit") 
				end)
			end)

			NewTimerSimple(14, function()
				NewHookAdd("CalcView", "dronesrewrite_makeshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = _pos + VectorRand() * 25
					view.angles = _ang
					view.fov = fov

					return view
				end)

				NewTimerSimple(2, function() hook.Remove("CalcView", "dronesrewrite_makeshit") end)
			end)

			NewTimerSimple(25, function()
				NewHookAdd("CalcView", "dronesrewrite_makeshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = _pos + VectorRand() * 50
					view.angles = _ang + AngleRand() * 0.08
					view.fov = fov

					return view
				end)

				NewTimerSimple(3, function() hook.Remove("CalcView", "dronesrewrite_makeshit") end)
			end)

			NewTimerSimple(20, function()
				for i = 1, 50 do
					MakeNoise(0.5)
					MakeGuys()
				end

				NewTimerSimple(4.6, function() MakeNoise(0.6) end)
			end)

			NewTimerSimple(30, function()
				for i = 1, 20 do
					surface.PlaySound("npc/barnacle/barnacle_die" .. math.random(1, 2) .. ".wav")
				end
			end)

			NewTimerSimple(35, function()
				--- AOOSIDJOAIDOSDIFJAS
				local lp = LocalPlayer()
				if not IsValid(lp) then return end
				local lpPos = lp:GetPos()
				for i = 1, 10 do
					sound.Play("vo/ravenholm/madlaugh03.wav", lpPos, 100, math.random(30, 70), 1)
				end
			end)

			NewTimerSimple(40, function()
				NewHookAdd("CalcView", "dronesrewrite_makeshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = _pos
					view.angles = Angle(_ang.p, _ang.y + CurTime() * 100, math.random(-5, 5))
					view.fov = fov

					return view
				end)

				NewTimerSimple(3, function() hook.Remove("CalcView", "dronesrewrite_makeshit") end)
			end)
			
			NewTimerSimple(48, function()
				MakeNoise(0.5)
				
				NewHookAdd("CalcView", "dronesrewrite_doshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = _pos
					view.angles = _ang
					view.fov = fov + math.random(-30, -10)
					
					return view
				end)
				
				NewTimerSimple(4, function() hook.Remove("CalcView", "dronesrewrite_doshit") end)
			end)
			
			NewTimerSimple(65, function()
				local lp = LocalPlayer()
				if not IsValid(lp) then return end

				MakeNoise(0.5)
				
				sound.Play("npc/fast_zombie/fz_frenzy1.wav", Vector(-2957.615723, -1470.495605, -100.968750), 120, 75, 1)
				
				local dlight = DynamicLight(lp:EntIndex())
				if dlight then
					dlight.pos = Vector(-3131.937988, -1468.487793, -120.96875)
					dlight.r = 255
					dlight.g = 0
					dlight.b = 0
					dlight.brightness = 10
					dlight.Decay = 300
					dlight.Size = 2000
					dlight.DieTime = CurTime() + 0.6
				end
				
				NewHookAdd("CalcView", "dronesrewrite_doshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = Vector(-2957.615723, -1470.495605, -100.968750) + VectorRand() * 12
					view.angles = Angle(0, 179, 0)
					view.fov = fov
					
					return view
				end)
				
				local fastZombie = CreateModel("models/Zombie/Fast.mdl")
				if IsValid(fastZombie) then
					fastZombie:SetModelScale(1.5, 0)
					fastZombie:SetAngles(Angle(0, 0, 0))
					fastZombie:SetMaterial("models/debug/debugwhite")
					fastZombie:SetColor(Color(255, 0, 0))
					fastZombie:SetPos(Vector(-3131.937988, -1468.487793, -140.96875))
					fastZombie:Spawn()
				end
				
				NewTimerSimple(1, function()
					local lpInner = LocalPlayer()
					if not IsValid(lpInner) then return end

					MakeNoise(0.3)

					ParticleEffect("fire_test2", Vector(-3131.937988, -1468.487793, -120.96875), Angle(0, 0, 0))

					for i = 1, 18 do
						sound.Play("npc/stalker/go_alert2a.wav", lpInner:GetPos(), 120, 80, 1)
					end
					
					if IsValid(fastZombie) then
						fastZombie:SetPos(Vector(-3031.937988, -1468.487793, -140.96875))
						fastZombie:SetSequence(5)
					end
					
					local dl = DynamicLight(lpInner:EntIndex())
					if dl then
						dl.pos = Vector(-3131.937988, -1468.487793, -120.96875)
						dl.r = 255
						dl.g = 0
						dl.b = 0
						dl.brightness = 16
						dl.Decay = 300
						dl.Size = 2000
						dl.DieTime = CurTime() + 0.7
					end
				end)
				
				NewTimerSimple(2, function() 
					MakeNoise(0.5)
					if IsValid(fastZombie) then fastZombie:Remove() end
					
					hook.Remove("CalcView", "dronesrewrite_doshit") 
				end)
			end)
			
			NewTimerSimple(80, function()
				local lp = LocalPlayer()
				if not IsValid(lp) then return end
				local lpPos = lp:GetPos()

				local tr = util.TraceLine({
					start = lpPos,
					endpos = lpPos + Vector(0, 0, 10000),
					filter = lp
				})

				local x = math.random(0, 360)
				tr = util.TraceLine({
					start = tr.HitPos + tr.HitNormal * 32,
					endpos = tr.HitPos + Vector(math.cos(x), math.sin(x), 0) * 1000,
					filter = lp
				})

				tr = util.TraceLine({
					start = tr.HitPos + tr.HitNormal * 32,
					endpos = tr.HitPos - vector_up * 20000,
					filter = lp
				})

				local pos = tr.HitPos

				sound.Play("vo/npc/vortigaunt/allwecanspare.wav", pos, 120, 75, 1)
				for i = 1, 8 do
					sound.Play("npc/stalker/go_alert2a.wav", lpPos, math.random(50, 120), 80, 1)
				end
				
				local dlight = DynamicLight(lp:EntIndex())
				if dlight then
					dlight.pos = pos + Vector(0, 30, 32)
					dlight.r = 255
					dlight.g = 0
					dlight.b = 0
					dlight.brightness = 1
					dlight.Decay = 1000
					dlight.Size = 2500
					dlight.DieTime = CurTime() + 2
				end
				
				NewHookAdd("CalcView", "dronesrewrite_doshit", function(p, _pos, _ang, fov)
					local view = { }
					view.origin = pos + Vector(0, 100, 140) + VectorRand() * 4
					view.angles = Angle(11, -90, 0)
					view.fov = fov + math.random(-50, -30)
					
					return view
				end)
		
				local cheaple = CreateModel("models/Humans/Group01/Male_Cheaple.mdl")
				if IsValid(cheaple) then
					cheaple:SetModelScale(2, 0)
					cheaple:SetAngles(Angle(0, 90, 0))
					cheaple:SetPos(tr.HitPos)
					cheaple:SetMaterial("models/flesh")
					cheaple:SetColor(Color(255, 0, 0))
					cheaple:Spawn()
				end
				
				NewTimerSimple(1.5, function() 
					MakeNoise(0.5)
					for i = 1, 16 do MakeGuys() end
					
					if IsValid(cheaple) then cheaple:Remove() end
					
					hook.Remove("CalcView", "dronesrewrite_doshit") 
				end)
			end)
			
			NewTimerSimple(90, function()
				local lp = LocalPlayer()
				if IsValid(lp) then
					local lpPos = lp:GetPos()
					for i = 1, 18 do 
						sound.Play("drones/nightvisionon.wav", lpPos, 100, math.random(18, 35), 1) 
					end
				end
				
				LastScene()
			end)
		end)
	end)
	
	
	-- System
	CleanupEmitter()
	local emitter = ParticleEmitter(Vector(0, 0, 0))
	ActiveEmitter = emitter
	local nextHellTick = 0
	
	NewHookAdd("Think", "countgay", function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local plyPos = ply:GetPos()
		local ct = CurTime()

		if Const < 1.2 then 
			Const = math.Approach(Const, 1, FrameTime() * 0.09)
		elseif ct >= nextHellTick then
			nextHellTick = ct + 0.05

			if #Scrap < 120 then
				for i = 1, math.random(1, 3) do
					local newmdl = table.Random(mdl)
					local e = CreateModel(newmdl)
					if IsValid(e) then
						local scale
						if string.find(newmdl, "HGIBS", 1, true) then
							scale = 8
						else
							scale = math.Rand(1, 2)
						end

						e:SetModelScale(scale, 0)
						e:SetAngles(VectorRand():Angle())
						
						local vec = VectorRand() * 2000
						vec.z = vec.z / 2
						vec = plyPos + vec + Vector(0, 0, 420)
									
						e:SetPos(vec)
						e:Spawn()
						e.Speed = math.Rand(10, 35)

						ParticleEffectAttach("skull_trail", PATTACH_ABSORIGIN_FOLLOW, e, 0)
								
						table.insert(Scrap, e)
					end
				end
			end

			if math.random(1, 3) == 1 then
				for i = #DebrisList, 1, -1 do
					local d = DebrisList[i]
					if not IsValid(d) or ct > (d.DieTime or 0) then
						if IsValid(d) then d:Remove() end
						table.remove(DebrisList, i)
					end
				end

				if #DebrisList < 35 then
					local debris = CreatePhysModel(table.Random(debrisrand))
					if IsValid(debris) then
						debris:SetPos(plyPos + Vector(0, 0, 700))
						debris:SetAngles(AngleRand())
						debris:Spawn()
						debris:SetModelScale(math.Rand(2, 3), 0)
						debris.DieTime = ct + 6

						local phys = debris:GetPhysicsObject()
						if IsValid(phys) then
							phys:Wake()				
							phys:SetVelocity(VectorRand() * 400)
							phys:AddAngleVelocity(VectorRand() * 100)
						end

						table.insert(DebrisList, debris)
					end
				end
			end

			--for i = 1, 10 do
				local tr = util.TraceLine({
					start = plyPos,
					endpos = plyPos + Vector(0, 0, 10000),
					filter = ply
				})

				local x = math.random(0, 360)
				tr = util.TraceLine({
					start = tr.HitPos + tr.HitNormal * 32,
					endpos = tr.HitPos + Vector(math.cos(x), math.sin(x), 0) * math.random(100, 300),
					filter = ply
				})

				tr = util.TraceLine({
					start = tr.HitPos + tr.HitNormal * 32,
					endpos = tr.HitPos - vector_up * 10000,
					filter = ply
				})

				local pos = tr.HitPos

				ParticleEffect("fire_test", pos, Angle(0, 0, 0))
			--end
			
			if math.random(1, 50) == 1 then
				MakeGuys()
				if math.random(1, 3) == 1 then MakeNoise(math.Rand(0.2, 0.6)) end
			end

			if math.random(1, 120) == 1 then
				MakeCorpse()
			end

			if math.random(1, 130) == 1 then
				MakeCamera()
			end
			
			if emitter then
				local vec = VectorRand() * 4000
				vec.z = math.abs(vec.z)
				local p = emitter:Add("sprites/redglow1", plyPos + vec)
				if p then
					p:SetDieTime(10)
					p:SetStartAlpha(255)
					p:SetEndAlpha(0)
					p:SetStartSize(math.random(100, 300))
					p:SetRoll(math.Rand(-10, 10))
					p:SetRollDelta(math.Rand(-10, 10))
					p:SetEndSize(200)		
					p:SetCollide(true)
					p:SetGravity(Vector(0, 0, -20))
				end
				
				vec = VectorRand() * 4000
				vec.z = math.abs(vec.z)
				p = emitter:Add("particle/smokesprites_000" .. math.random(1, 9), plyPos + vec)
				if p then
					p:SetDieTime(2)
					p:SetStartAlpha(20)
					p:SetEndAlpha(0)
					p:SetStartSize(math.random(1000, 1600))
					p:SetRoll(math.Rand(-10, 10))
					p:SetRollDelta(math.Rand(-1, 1))
					p:SetEndSize(200)		
					p:SetCollide(true)
					p:SetGravity(Vector(0, 0, -20))
					p:SetColor(255, 0, 0)
				end
			end
		end
		
		local stepScale = FrameTime() * 60
		for k, v in pairs(Models) do
			if IsValid(v) then
				local pos = v:GetPos()
				pos.z = pos.z + math.sin(ct * v.ZSpeed) * v.ZDist * stepScale
				
				v:SetPos(pos)
				v:SetAngles(Angle(0, ct * 15 * v.RotDir, 0))
			end
		end
		
		for i = #Scrap, 1, -1 do
			local v = Scrap[i]
			if IsValid(v) then
				local newPos = v:GetPos() - Vector(0, 0, v.Speed * stepScale)
				v:SetPos(newPos)
				if newPos.z <= plyPos.z then
					v:Remove()
					table.remove(Scrap, i)
				end
			else
				table.remove(Scrap, i)
			end
		end
	end)
end
	

-- Enabling

local function DoHell()
	if DRONES_REWRITE and DRONES_REWRITE.ClientCVars and DRONES_REWRITE.ClientCVars.DisableHell and DRONES_REWRITE.ClientCVars.DisableHell:GetBool() then return end
	if Hell then return end
	Hell = true
		
	EnableHell()
end

concommand.Add("dronesrewrite_do_hell", DoHell)
concommand.Add("dronesrewrite_end_hell", End)
