-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_bitminer_power_cable/cl_init.lua
include( "shared.lua" )

local cable_mat = Material( "cable/cable2" )

function ENT:Initialize()
	local bound = CH_Bitminers.Config.CableRopeLenght + 60

	self:SetRenderBounds( Vector( -bound, -bound, -bound ), Vector( bound, bound, bound ) )
end

function ENT:DrawTranslucent()
	self:DrawModel()

	local plug = self:GetPowerPlugEnt()

	if not IsValid( plug ) then
		return
	end

	local start_att = self:GetAttachment( 1 )
	local end_att = plug:GetAttachment( 1 )

	local start_pos = start_att and start_att.Pos or self:GetPos()
	local end_pos = end_att and end_att.Pos or plug:GetPos()

	local dist = start_pos:Distance( end_pos )
	local slack = math.max( 0, ( CH_Bitminers.Config.CableRopeLenght + 50 ) - dist )
	local droop = math.min( slack * 0.4, 45 )

	render.SetMaterial( cable_mat )
	render.StartBeam( 9 )

	for i = 0, 8 do
		local t = i / 8
		local pos = LerpVector( t, start_pos, end_pos )
		pos.z = pos.z - math.sin( t * math.pi ) * droop

		render.AddBeam( pos, 2, t * 4, CH_Bitminers.Config.CableRopeColor )
	end

	render.EndBeam()
end

