-- oink.industries
-- lua source: addons/homelander_swep_2831533127/lua/autorun/client/hlflight.lua

killicon.Add( "sm_weapon_homelander", "hud/killicons/homelander", Color( 255, 80, 0, 255 ) )
killicon.Add( "sm_weapon_homelander_durable", "hud/killicons/homelander", Color( 255, 80, 0, 255 ) )


-- hook.Add( "DrawEyesLocal" , "render_homelander_eyes_local" , function( ply )

	-- if (ply != LocalPlayer()) then return end
	
	-- if (!ply:Alive()) then return end

	-- if (!IsValid(ply)) then return end
	
-- end )

-- hook.Add( "PlayerInitialSpawn", "init_render_homelander_eyes", function( ply )
	-- print("joined the game POG." )
	-- if (!ply:Alive()) then return end
	
	-- if (!IsValid(ply)) then return end
	
	
-- end )


function DrawEyesWithEyesAttachOrHeadBone(HomelanderOwner,lefteye,righteye,HLLASEREYES_EYEWIDTH,OneHeight,TwoHeight,ThreeHeight,OneWidth,TwoWidth,ThreeWidth,perctg)
	local XPosition = 0
	local YPosition = 0
	local ZPosition = 0
									
	if HomelanderOwner != LocalPlayer() then
								
		cam.Start3D( EyePos(), EyeAngles() )

			for i=0,5 do
									 
				render.SetMaterial( Material( "effects/lensflare/bar" ) )
				render.DrawSprite( lefteye + Vector((XPosition),(YPosition),(ZPosition)), OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-50,50)) ) --red laser eye
										 
				render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
				render.DrawSprite( lefteye + Vector((XPosition),(YPosition),(ZPosition)), TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-50,50)) ) --white thin laser eye
				render.DrawSprite( lefteye + Vector((XPosition),(YPosition),(ZPosition)), ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-50,50)) ) --white big laser eye
											
											
				render.SetMaterial( Material( "effects/lensflare/bar" ) )
				render.DrawSprite( righteye + Vector((XPosition),(YPosition),(ZPosition)), OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-50,50)) )  -- red laser eye
											 
				render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
				render.DrawSprite( righteye + Vector((XPosition),(YPosition),(ZPosition)), TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-50,50)) )  --white laser eye
				render.DrawSprite( righteye + Vector((XPosition),(YPosition),(ZPosition)), ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-50,50)) ) --white big laser eye
			end
		cam.End3D()
	end
								
	if HomelanderOwner == LocalPlayer() then
		if (HomelanderOwner:GetViewEntity():GetClass()) != "player" then
		cam.Start3D( EyePos(), EyeAngles() )

			for i=0,5 do
											 
				render.SetMaterial( Material( "effects/lensflare/bar" ) )
				render.DrawSprite( lefteye + Vector((HomelanderOwner:GetForward()*XPosition).x,(HomelanderOwner:GetForward()*YPosition).y,(HomelanderOwner:GetForward()*ZPosition).z), OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-50,50)) ) --red laser eye
												 
				render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
				render.DrawSprite( lefteye + Vector((HomelanderOwner:GetForward()*XPosition).x,(HomelanderOwner:GetForward()*YPosition).y,(HomelanderOwner:GetForward()*ZPosition).z), TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-50,50)) ) --white thin laser eye
				render.DrawSprite( lefteye + Vector((HomelanderOwner:GetForward()*XPosition).x,(HomelanderOwner:GetForward()*YPosition).y,(HomelanderOwner:GetForward()*ZPosition).z), ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-50,50)) ) --white big laser eye
												
												
				render.SetMaterial( Material( "effects/lensflare/bar" ) )
				render.DrawSprite( righteye + Vector((HomelanderOwner:GetForward()*XPosition).x,(HomelanderOwner:GetForward()*YPosition).y,(HomelanderOwner:GetForward()*ZPosition).z), OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-50,50)) )  -- red laser eye
												 
				render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
				render.DrawSprite( righteye + Vector((HomelanderOwner:GetForward()*XPosition).x,(HomelanderOwner:GetForward()*YPosition).y,(HomelanderOwner:GetForward()*ZPosition).z), TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-50,50)) )  --white laser eye
				render.DrawSprite( righteye + Vector((HomelanderOwner:GetForward()*XPosition).x,(HomelanderOwner:GetForward()*YPosition).y,(HomelanderOwner:GetForward()*ZPosition).z), ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-50,50)) ) --white big laser eye
			end
														
		cam.End3D()
		end
	end


end

function DrawEyesWithLeftEyeRightEye(lefteye,righteye,OneHeight,TwoHeight,ThreeHeight,OneWidth,TwoWidth,ThreeWidth,perctg)
	cam.Start3D( EyePos(), EyeAngles() )

	for i=0,5 do
								 
		render.SetMaterial( Material( "effects/lensflare/bar" ) )
		render.DrawSprite( lefteye, OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-50,50)) ) --red laser eye
									 
		render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
		render.DrawSprite( lefteye, TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-50,50)) ) --white thin laser eye
		render.DrawSprite( lefteye, ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-50,50)) ) --white big laser eye
									
									
		render.SetMaterial( Material( "effects/lensflare/bar" ) )
		render.DrawSprite( righteye, OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-50,50)) )  -- red laser eye
									 
		render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
		render.DrawSprite( righteye, TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-50,50)) )  --white laser eye
		render.DrawSprite( righteye, ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-50,50)) ) --white big laser eye
	end
								

	cam.End3D()
end

function DrawEyesWhenShootingLeftRightEyesNotAvailable(lefteye,righteye,OneHeight,TwoHeight,ThreeHeight,OneWidth,TwoWidth,ThreeWidth,perctg,tr,sizedratio)


								local XPosition = 0
								local YPosition = 0
								local ZPosition = 0



									render.SetMaterial(Material("sprites/redlaser1"))

									render.DrawBeam(righteye, tr.HitPos, 2*  perctg + ( math.random(100,1) / 100), 0, 12.5, Color(255, 255, 255, 255))
									render.DrawBeam(lefteye , tr.HitPos, 2*  perctg + ( math.random(100,1) / 100), 0, 12.5, Color(255, 255, 255, 255))
									
									render.SetMaterial(Material("sprites/redlaser2"))

									render.DrawBeam(righteye , tr.HitPos, 3*  perctg + ( math.random(100,1) / 100), 0, 12.5, Color(255, 255, 255, 255))
									render.DrawBeam(lefteye , tr.HitPos,  3*  perctg + ( math.random(100,1) / 100), 0, 12.5, Color(255, 255, 255, 255))


										render.SetMaterial( Material( "effects/lensflare/bar" ) )

										render.DrawSprite( tr.HitPos, sizedratio, sizedratio, Color(255,0,0,255*perctg) )
										render.DrawSprite( tr.HitPos, sizedratio/2, sizedratio/2, Color(255,155,155,255*perctg) )
										render.DrawSprite( tr.HitPos, sizedratio/4, sizedratio/4, Color(255,255,255,255*perctg) )

									for i=0,5 do
										render.SetMaterial( Material( "effects/lensflare/bar" ) )
											 render.DrawSprite( lefteye + Vector((XPosition),(YPosition),(ZPosition)), OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-255,50)) ) --red laser eye
											 
										render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
											 render.DrawSprite( lefteye + Vector((XPosition),(YPosition),(ZPosition)), TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-255,50)) ) --white thin laser eye
											 render.DrawSprite( lefteye + Vector((XPosition),(YPosition),(ZPosition)), ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-255,50)) ) --white big laser eye
											
											
										render.SetMaterial( Material( "effects/lensflare/bar" ) )
											 render.DrawSprite( righteye + Vector((XPosition),(YPosition),(ZPosition)), OneWidth, OneHeight, Color(255,0,0,255*perctg  + math.random(-255,50)) )  -- red laser eye
											 
										render.SetMaterial( Material( "effects/lensflare/bar_3" ) )
											 render.DrawSprite( righteye + Vector((XPosition),(YPosition),(ZPosition)), TwoWidth, TwoHeight, Color(255,155,155,255*perctg + math.random(-255,50)) )  --white laser eye
											 render.DrawSprite( righteye + Vector((XPosition),(YPosition),(ZPosition)), ThreeWidth, ThreeHeight, Color(255,255,255,255*perctg + math.random(-255,50)) ) --white big laser eye
									end	
end
if SERVER then return end

local matGlowBar = CreateMaterial("HL_GlowBar_3D", "UnlitGeneric", {
    ["$basetexture"] = "effects/lensflare/bar",
    ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1 
})

local matGlowBar3 = CreateMaterial("HL_GlowBar3_3D", "UnlitGeneric", {
    ["$basetexture"] = "effects/lensflare/bar_3",
    ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1
})

local matGlowBar_Impact = CreateMaterial("HL_GlowBar_Impact", "UnlitGeneric", {
    ["$basetexture"] = "effects/lensflare/bar",
    ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 0 
})

local matGlowBar3_Impact = CreateMaterial("HL_GlowBar3_Impact", "UnlitGeneric", {
    ["$basetexture"] = "effects/lensflare/bar_3",
    ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 0
})

local function IsPointVisible(targetPos, ignoreEnt)
    local filterEnts = { ignoreEnt }
    
    local viewEnt = GetViewEntity()
    
    if IsValid(viewEnt) and viewEnt ~= LocalPlayer() then
        table.insert(filterEnts, viewEnt)
    end
    
    if not LocalPlayer():ShouldDrawLocalPlayer() then
        table.insert(filterEnts, LocalPlayer()) 
    end
    
    local tr = util.TraceLine({
        start = EyePos(), endpos = targetPos,
        filter = filterEnts, 
        mask = MASK_SOLID
    })
    
    return tr.Fraction >= 0.98
end

hook.Add("PostDrawTranslucentRenderables", "Homelander_LaserEyes_Render", function(bDepth, bSkybox)
    if bDepth or bSkybox then return end

    for _, ply in ipairs(player.GetAll()) do
        local wep = ply:GetActiveWeapon()
        
        if IsValid(wep) and wep.HL_HasLasers then
            
            local isReloading = wep:GetNWBool("isReloading")
            local perctg = wep:GetNWFloat("laserCharge", 0)
            
            if isReloading or perctg > 0 then
                
                local headFwd, headRight, headUp
                local eyesAtt = ply:LookupAttachment("eyes")
                if eyesAtt > 0 then
                    local att = ply:GetAttachment(eyesAtt)
                    headFwd, headRight, headUp = att.Ang:Forward(), att.Ang:Right(), att.Ang:Up()
                else
                    local ang = ply:EyeAngles()
                    headFwd, headRight, headUp = ang:Forward(), ang:Right(), ang:Up()
                end

                local lefteye, righteye
                local attLeft, attRight = ply:LookupAttachment("lefteye"), ply:LookupAttachment("righteye")
                
                if attLeft > 0 and attRight > 0 then
                    lefteye = ply:GetAttachment(attLeft).Pos
                    righteye = ply:GetAttachment(attRight).Pos
                else
                    if eyesAtt > 0 then
                        local centerEyes = ply:GetAttachment(eyesAtt).Pos
                        lefteye = centerEyes - (headRight * 1.5)
                        righteye = centerEyes + (headRight * 1.5)
                    else
                        lefteye = ply:EyePos() - (headRight * 1.5)
                        righteye = ply:EyePos() + (headRight * 1.5)
                    end
                end

                local forwardPush = headFwd * 1.5
                local offL = ply:GetNWVector("HLLASER_OFFSET_L", Vector(0,0,0))
                local offR = ply:GetNWVector("HLLASER_OFFSET_R", Vector(0,0,0))
                local sizeL = ply:GetNWFloat("HLLASER_SIZE_L", 1)
                local sizeR = ply:GetNWFloat("HLLASER_SIZE_R", 1)

                lefteye = lefteye + forwardPush + (headFwd * offL.x) + (headRight * offL.y) + (headUp * offL.z)
                righteye = righteye + forwardPush + (headFwd * offR.x) + (headRight * offR.y) + (headUp * offR.z)

                local cColorVec = ply:GetNWVector("HLLASER_COLOR", Vector(255, 0, 0))

                if isReloading then
                    local tr = util.TraceLine({
                        start = ply:EyePos(),
                        endpos = ply:EyePos() + (ply:GetAimVector() * 15000),
                        filter = ply,
                        mask = MASK_SHOT
                    })
                    
                    local customColFull = Color(cColorVec.x, cColorVec.y, cColorVec.z, 255)
                    local customColTrans = Color(cColorVec.x, cColorVec.y, cColorVec.z, 255 * perctg)
                    local lightCol = Color(math.min(cColorVec.x + 100, 255), math.min(cColorVec.y + 100, 255), math.min(cColorVec.z + 100, 255), 255 * perctg)
                    
                    render.SetMaterial(Material("sprites/whitelaser2"))
                    render.DrawBeam(righteye, tr.HitPos, (3 * perctg + math.Rand(0.01, 1)) * sizeR, 0, 12.5, customColFull)
                    render.DrawBeam(lefteye, tr.HitPos, (3 * perctg + math.Rand(0.01, 1)) * sizeL, 0, 12.5, customColFull)

                    render.SetMaterial(Material("sprites/whitelaser1"))
                    render.DrawBeam(righteye, tr.HitPos, (1.5 * perctg + math.Rand(0.01, 0.5)) * sizeR, 0, 12.5, color_white)
                    render.DrawBeam(lefteye, tr.HitPos, (1.5 * perctg + math.Rand(0.01, 0.5)) * sizeL, 0, 12.5, color_white)

                    local pulse = (math.sin(CurTime() * 38 + ply:EntIndex()) + 1) * 0.5

                    if IsPointVisible(tr.HitPos, ply) then
                        local distance = EyePos():Distance(tr.HitPos)
                        local hitSize = math.Clamp(distance * 0.14, 45, 900) * perctg
                        local impactPos = tr.HitPos

                        -- 1. Wide Colored Streak
                        render.SetMaterial(matGlowBar_Impact)
                        render.DrawSprite(impactPos, hitSize * 4, hitSize * 1.2, Color(cColorVec.x, cColorVec.y, cColorVec.z, (190 + pulse * 45) * perctg))

                        -- 2. Medium Brighter Circle
                        render.SetMaterial(matGlowBar3_Impact)
                        render.DrawSprite(impactPos, hitSize * 0.6, hitSize * 0.6, Color(lightCol.r, lightCol.g, lightCol.b, (230 + pulse * 25) * perctg))

                        -- 3. Tight White Hot Center
                        render.SetMaterial(matGlowBar_Impact)
                        render.DrawSprite(impactPos, hitSize * 1.5, hitSize * 0.4, Color(255, 255, 255, 255 * perctg))
                    end
                    
                    -- Dynamic Light Impact
                    local dlightHit = DynamicLight(ply:EntIndex())
                    if dlightHit then
                        dlightHit.pos = tr.HitPos + (tr.HitNormal * 5)
                        dlightHit.r = cColorVec.x
                        dlightHit.g = cColorVec.y
                        dlightHit.b = cColorVec.z
                        dlightHit.brightness = 5 * perctg
                        dlightHit.Size = 250 * perctg
                        dlightHit.Decay = 1000
                        dlightHit.DieTime = CurTime() + 0.1
                    end
                end

                local camDirL = (EyePos() - lefteye):GetNormalized()
                local camDirR = (EyePos() - righteye):GetNormalized()

                local alphaFwdL = math.Clamp((camDirL:Dot(headFwd) + 0.3) / 0.4, 0, 1)
                local alphaFwdR = math.Clamp((camDirR:Dot(headFwd) + 0.3) / 0.4, 0, 1)

                local alphaNoseL = math.Clamp(1 - (camDirL:Dot(headRight) - 0.85) / 0.15, 0, 1)
                local alphaNoseR = math.Clamp(1 - (-camDirR:Dot(headRight) - 0.85) / 0.15, 0, 1)

                local finalAlphaL = alphaFwdL * alphaNoseL
                local finalAlphaR = alphaFwdR * alphaNoseR
                
				-- Dynamic Light Face
                if finalAlphaL > 0 or finalAlphaR > 0 then
                    local dlightFace = DynamicLight(ply:EntIndex() + 2048)
                    if dlightFace then
                        dlightFace.pos = (lefteye + righteye) / 2 + (headFwd * 5)
                        dlightFace.r = cColorVec.x
                        dlightFace.g = cColorVec.y
                        dlightFace.b = cColorVec.z
                        
                        -- 1 when shooting, 0.05 (almost invisible) when not
                        dlightFace.brightness = isReloading and 1 or 0.05 
                        
                        -- 60 when shooting, 15 (tiny radius) when not
                        dlightFace.Size = isReloading and 30 or 5 
                        
                        dlightFace.Decay = 1000
                        dlightFace.DieTime = CurTime() + 0.1
                    end
                end

                local lightColBase = Color(math.min(cColorVec.x + 100, 255), math.min(cColorVec.y + 100, 255), math.min(cColorVec.z + 100, 255))
                local coreAlphaL = finalAlphaL * finalAlphaL
                local coreAlphaR = finalAlphaR * finalAlphaR
                
                local O_W, O_H = 13.32, 99.46
                local T_W, T_H = 3.81, 2.19
                local Th_W, Th_H = 5.38, 0.78
                
                if not isReloading then
                    O_W, O_H = 4.14, 33.29
                    T_W, T_H = 2.67, 1.45
                    Th_W, Th_H = 2.76, 0.28
                end

                if finalAlphaL > 0 and IsPointVisible(lefteye, ply) then
                    local customColL = Color(cColorVec.x, cColorVec.y, cColorVec.z, 255 * perctg * finalAlphaL)
                    local midColL = Color(lightColBase.r, lightColBase.g, lightColBase.b, 255 * perctg * coreAlphaL)
                    local whtColL = Color(255, 255, 255, 255 * perctg * coreAlphaL)

                    for i = 1, 6 do 
                        render.SetMaterial(matGlowBar)
                        render.DrawSprite(lefteye, O_W * sizeL, O_H * sizeL, customColL)
                        render.SetMaterial(matGlowBar3)
                        render.DrawSprite(lefteye, T_W * sizeL, T_H * sizeL, midColL)
                        render.DrawSprite(lefteye, Th_W * sizeL, Th_H * sizeL, whtColL)
                    end
                end

                if finalAlphaR > 0 and IsPointVisible(righteye, ply) then
                    local customColR = Color(cColorVec.x, cColorVec.y, cColorVec.z, 255 * perctg * finalAlphaR)
                    local midColR = Color(lightColBase.r, lightColBase.g, lightColBase.b, 255 * perctg * coreAlphaR)
                    local whtColR = Color(255, 255, 255, 255 * perctg * coreAlphaR)

                    for i = 1, 6 do 
                        render.SetMaterial(matGlowBar)
                        render.DrawSprite(righteye, O_W * sizeR, O_H * sizeR, customColR)
                        render.SetMaterial(matGlowBar3)
                        render.DrawSprite(righteye, T_W * sizeR, T_H * sizeR, midColR)
                        render.DrawSprite(righteye, Th_W * sizeR, Th_H * sizeR, whtColR)
                    end
                end

            end
        end
    end
end)
