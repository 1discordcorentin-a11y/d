-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/hex_shield/cl_init.lua
include( 'shared.lua' )

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:Initialize()
	self:AddEFlags( EFL_NO_DISSOLVE )
end

local shield_color = Color( 31, 0, 255 )

function ENT:Think()
end

local mat_color = Material( "models/effects/hexshield_color" )

local mat_shield = CreateMaterial( "hexshield_refract_fix2", "Refract", {
	["$model"] = 1,
	["$normalmap"] = "effects/hexshield/refracteffect_4",
	["$refractamount"] = 0.05,
	["$bluramount"] = 0,
	["$nodecal"] = 1,
} )

function ENT:Draw()
	render.UpdateRefractTexture()

	render.MaterialOverride( mat_shield )
	self:DrawModel()
	render.MaterialOverride( nil )

	mat_color:SetVector( "$color2", Vector(shield_color.r / 255, shield_color.g / 255, shield_color.b / 255) )

	local blend = render.GetBlend()
	render.SetBlend( 0.0275 )

		render.MaterialOverride( mat_color )
		self:DrawModel()
		render.MaterialOverride( nil )

	render.SetBlend( blend )
end
