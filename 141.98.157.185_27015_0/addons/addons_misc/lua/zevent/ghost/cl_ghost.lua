-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/ghost/cl_ghost.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

if SERVER then return end
zpn = zpn or {}
zpn.Ghost = zpn.Ghost or {}

/*
	Initializes the Ghost entity
*/
function zpn.Ghost.Initialize(Ghost)
	zclib.EntityTracker.Add(Ghost)
	Ghost.LastHealth = 9999999
	Ghost.LastState = -1
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

/*
	Gets called when the ghost getting removed
*/
function zpn.Ghost.OnRemove(Ghost)
	Ghost:StopParticles()
	Ghost:StopSound("zpn_tornado_sfx")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

/*
	Called when the ghost is being drawn
*/
function zpn.Ghost.Draw(Ghost)
	if zclib.util.InDistance(LocalPlayer():GetPos(), Ghost:GetPos(), 1000) then
		zpn.Ghost.HealthBar(Ghost)
	end
end

/*
	Called each frame
*/
function zpn.Ghost.OnThink(Ghost)
	local curState = Ghost:GetActionState()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

	if Ghost.LastState ~= curState then Ghost.LastState = curState end

	zclib.util.LoopedSound(Ghost, "zpn_tornado_sfx", Ghost.LastState == 5)

	if Ghost.LastState == 3 then

		local curHealth = Ghost:GetMonsterHealth()
		if curHealth ~= Ghost.LastHealth then

			if curHealth < Ghost.LastHealth then

				// Ghost got Damaged
				zpn.Ghost.PlayMultiSequence(Ghost, zpn.Theme.Ghost.anim[ "hit" ], zpn.Theme.Ghost.anim[ "paralize_loop" ])
				Ghost:EmitSound("zpn_ghost_woow")
			end

			Ghost.LastHealth = curHealth
		end
	end
end

function zpn.Ghost.HealthBar(Ghost)
	cam.Start3D2D(Ghost:LocalToWorld(Vector(0,0,125 + (1 * math.abs(math.sin(CurTime()) * 1)))), zclib.HUD.GetLookAngles(), 0.1)

		surface.SetDrawColor(color_white)
		surface.SetMaterial(zpn.Theme.Design.icon_health_bar_bg)
		surface.DrawTexturedRect(-200, 25 ,400, 50)

		local hbar = (400 / zpn.config.Ghost.Health) * Ghost:GetMonsterHealth()
		draw.RoundedBox(5, -200, 25 ,hbar, 50, zpn.Theme.Design.color_health)

		surface.SetDrawColor(zpn.default_colors["white02"])
		surface.SetMaterial(zpn.Theme.Design.icon_health_bar_alpha)
		surface.DrawTexturedRect(-200, 25 ,400, 50)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

	cam.End3D2D()
end

function zpn.Ghost.PlayMultiSequence(Ghost,seq01, seq02)

	// Play first animation
	zclib.Animation.Play(Ghost, seq01, 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

	local timerid = "Ghost_" .. Ghost:EntIndex() .. "_animtimer"

	// Remove anim timer if exist
	zclib.Timer.Remove(timerid)

	// Play next animation after first anim finished
	zclib.Timer.Create(timerid, Ghost:SequenceDuration(Ghost:GetSequence()), 1, function()
		zclib.Timer.Remove(timerid)
		if not IsValid(Ghost) then return end
		if Ghost.LastState == 0 then return end
		zclib.Animation.Play(Ghost, seq02, 1)
	end)
end

