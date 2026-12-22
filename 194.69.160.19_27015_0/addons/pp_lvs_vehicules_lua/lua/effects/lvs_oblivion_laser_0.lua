-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/effects/lvs_oblivion_laser.lua
-- Pale blue laser bolt for the Oblivion drone (LVS tracer effect)

EFFECT.MatBeam = Material( "effects/spark" )
EFFECT.MatSprite = Material( "sprites/light_glow02_add" )

local Outer = Color( 105, 145, 235, 55 )
local Halo = Color( 150, 195, 255, 150 )
local Glow = Color( 160, 200, 255, 255 )
local Core = Color( 245, 250, 255, 255 )

function EFFECT:Init( data )
	local pos = data:GetOrigin()
	local dir = data:GetNormal()

	self.ID = data:GetMaterialIndex()

	self:SetRenderBoundsWS( pos, pos + dir * 50000 )
end

function EFFECT:Think()
	if not LVS:GetBullet( self.ID ) then return false end

	return true
end

function EFFECT:Render()
	local bullet = LVS:GetBullet( self.ID )

	if not bullet then return end

	local endpos = bullet:GetPos()
	local dir = bullet:GetDir()

	local len = 1000 * bullet:GetLength()

	-- tiny energy flicker so the bolt feels alive
	local Flicker = 1 + math.sin( CurTime() * 90 + self.ID ) * 0.08

	-- wide pale halo + denser inner halo
	render.SetMaterial( self.MatSprite )
	render.DrawBeam( endpos - dir * len * 3.4, endpos + dir * len * 3.4, 170 * Flicker, 1, 0, Outer )
	render.DrawBeam( endpos - dir * len * 2.6, endpos + dir * len * 2.6, 90 * Flicker, 1, 0, Halo )

	-- bolt body + white-hot core
	render.SetMaterial( self.MatBeam )
	render.DrawBeam( endpos - dir * len * 1.5, endpos + dir * len * 1.5, 32 * Flicker, 1, 0, Glow )
	render.DrawBeam( endpos - dir * len * 1.5, endpos + dir * len * 1.5, 11, 1, 0, Core )

	-- bright head
	render.SetMaterial( self.MatSprite )
	render.DrawSprite( endpos + dir * len * 1.3, 74, 74, Halo )
	render.DrawSprite( endpos + dir * len * 1.3, 30, 30, Core )
end

