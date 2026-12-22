-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cod_iw_c12_un/cl_init.lua
include("shared.lua")
include( "cl_camera.lua" )
include( "cl_prediction.lua" )
include("sh_weapons.lua")

-- Événements 5004 relevés sur les séquences du modèle C12. La vue intérieure
-- peut masquer le modèle et supprimer ces événements du rendu Source.
local contacts = {
	c12_grnd_org_walk_forward = {1 / 6, 4 / 6},
	c12_grnd_org_walk_backward = {6 / 49, 35 / 49},
	c12_grnd_org_run_forward = {4 / 72, 13 / 72, 22 / 72, 31 / 72, 40 / 72, 49 / 72, 58 / 72, 67 / 72}
}

-- Le moteur peut émettre l’événement 5004 avant ou après Think. Dédupliquer
-- chaque couche séparément, sans couper les appuis suivants du même cycle.
local STEP_VOLUME = 0.5
local CONTACT_WINDOW = 0.075

local function playLayer(self, layer, name, level, now)
	local contact = self.PPC12Contact
	if (contact[layer] or 0) > now then return end

	if PPLVSAudio.PlayContact(self, name, self:GetPos(), level, 100, STEP_VOLUME) then
		contact[layer] = now + CONTACT_WINDOW
	end
end

local function cycleSteps(self)
	if not PPLVSAudio.PlayContact then return end
	local seq, cycle = self:GetSequence(), self:GetCycle()
	local previous = self.PPStepCycle
	local changed = self.PPStepSeq ~= seq
	if changed then
		self.PPStepMarks = contacts[self:GetSequenceName(seq)]
		self.PPStepMark = nil
	end
	self.PPStepCycle, self.PPStepSeq = cycle, seq
	local marks = self.PPStepMarks
	if not marks or self:GetIsCarried() or self:GetIsRagdoll() then
		self.PPC12Contact = nil
		return
	end

	self.PPC12Contact = self.PPC12Contact or {window = CONTACT_WINDOW}
	if not previous then return end
	local rate = self:GetPlaybackRate()
	if rate == 0 then return end
	local reverse = rate < 0
	if changed then previous = reverse and 1 or 0 end
	local distance = (reverse and previous - cycle or cycle - previous) % 1
	if distance == 0 or distance > 0.5 then return end

	for _, mark in ipairs(marks) do
		local crossed = (reverse and previous - mark or mark - previous) % 1
		if crossed > 0 and crossed <= distance then
			local now = CurTime()
			if self.PPStepMark == mark and now < self.PPStepRearm then return end

			self.PPStepMark = mark
			self.PPStepRearm = now + self:SequenceDuration(seq) * 0.5 / math.max(math.abs(rate), 0.01)
			playLayer(self, "servo", "LVS.C12_STEP_SERVO", 125, now)
			playLayer(self, "step", "LVS.C12_STEP", 95, now)
			return
		end
	end
end

function ENT:OnFrame()
	cycleSteps(self)
	self:PredictPoseParamaters()
	self:DamageFX()
end

function ENT:DamageFX()
	self.nextDFX = self.nextDFX or 0

	if self.nextDFX < CurTime() then
	self.nextDFX = CurTime() + 0.05

	if self:GetIsRagdoll() then
		if math.random(0,45) < 3 then
	 			if math.random(1,2) == 1 then
	 				local Pos = self:LocalToWorld( Vector(0,0,40) + VectorRand() * 50 )
	 				local effectdata = EffectData()
	 					effectdata:SetOrigin( Pos )
	 				util.Effect( "cball_explode", effectdata, true, true )
					
					PPLVSAudio.Play( "lvs/vehicles/atte/spark"..math.random(1,4)..".ogg", Pos, 75 )
	 			end
	 		end
	 	end

	 	local HP = self:GetHP()
	 	local MaxHP = self:GetMaxHP()

	 	if HP > MaxHP * 0.5 then return end

	 	local effectdata = EffectData()
	 		effectdata:SetOrigin( self:LocalToWorld( Vector(0,0,40) ) )
	 		effectdata:SetEntity( self )
	 	util.Effect( "lvs_engine_blacksmoke", effectdata )

	 	if HP <= MaxHP * 0.25 then
	 		local effectdata = EffectData()
	 			effectdata:SetOrigin( self:LocalToWorld( Vector(-20,0,40) ) )
	 			effectdata:SetNormal( self:GetUp() )
	 			effectdata:SetMagnitude( math.Rand(1,3) )
	 			effectdata:SetEntity( self )
	 		util.Effect( "lvs_exhaust_fire", effectdata )
	 	end
	end
end

local zoom = 0
local zoom_mat = Material( "vgui/zoom" )

local white = Color(255,255,255,255)
local red = Color(255,0,0,255)

function ENT:PaintZoom( X, Y, ply )
	local TargetZoom = ply:lvsKeyDown( "ZOOM" ) and 1 or 0

	zoom = zoom + (TargetZoom - zoom) * RealFrameTime() * 10

	X = X * 0.5
	Y = Y * 0.5

	surface.SetDrawColor( Color(255,255,255,255 * zoom) )
	surface.SetMaterial(zoom_mat ) 
	surface.DrawTexturedRectRotated( X + X * 0.5, Y * 0.5, X, Y, 0 )
	surface.DrawTexturedRectRotated( X + X * 0.5, Y + Y * 0.5, Y, X, 270 )
	surface.DrawTexturedRectRotated( X * 0.5, Y * 0.5, Y, X, 90 )
	surface.DrawTexturedRectRotated( X * 0.5, Y + Y * 0.5, X, Y, 180 )
end

local COLOR_RED = Color(255,0,0,255)
local COLOR_WHITE = Color(255,255,255,255)

function ENT:LVSHudPaint( X, Y, ply )
	if ply ~= self:GetDriver() then
		return
	end

	local Col = self:WeaponsInRange() and COLOR_WHITE or COLOR_RED

	local Pos2D = self:GetEyeTrace().HitPos:ToScreen() 

	self:PaintCrosshairCenter( Pos2D, Col )
	self:PaintCrosshairOuter( Pos2D, Col )
	self:LVSPaintHitMarker( Pos2D )

	self:PaintZoom( X, Y, ply )
end

ENT.IconEngine = Material( "lvs/engine.png" )

function ENT:LVSHudPaintInfoText( X, Y, W, H, ScrX, ScrY, ply )
	local Vel = self:GetVelocity():Length()
	local kmh = math.Round(Vel * 0.09144,0)

	draw.DrawText( "km/h ", "LVS_FONT", X + 72, Y + 35, color_white, TEXT_ALIGN_RIGHT )
	draw.DrawText( kmh, "LVS_FONT_HUD_LARGE", X + 72, Y + 20, color_white, TEXT_ALIGN_LEFT )

	if ply ~= self:GetDriver() then return end

	local hX = X + W - H * 0.5
	local hY = Y + H * 0.25 + H * 0.25

	surface.SetMaterial( self.IconEngine )
	surface.SetDrawColor( 0, 0, 0, 200 )
	surface.DrawTexturedRectRotated( hX + 4, hY + 1, H * 0.5, H * 0.5, 0 )
	surface.SetDrawColor( color_white )
	surface.DrawTexturedRectRotated( hX + 2, hY - 1, H * 0.5, H * 0.5, 0 )

	if not self:GetEngineActive() then
		draw.SimpleText( "X" , "LVS_FONT",  hX, hY, Color(0,0,0,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	else
		local Throttle = Vel / 150
		self:LVSDrawCircle( hX, hY, H * 0.35, math.min( Throttle, 1 ) )
	end
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

