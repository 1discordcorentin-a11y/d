-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_fnd_m3a5_plas/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")

function ENT:DrawGunnerComm()
	local pod = self:GetGunnerSeat()

	if not IsValid( pod ) then self:RemovePlayerModel( "comm_gunner" ) return end

	local plyL = LocalPlayer()
	local ply = pod:GetDriver()

	if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "comm_gunner" ) return end

	local ID = self:LookupAttachment( "turret_mg" )
	local Att = self:GetAttachment( ID )

	if not Att then self:RemovePlayerModel( "comm_gunner" ) return end

	local Pos,Ang = LocalToWorld( Vector(3,0,-45), Angle(-math.Remap( self:GetPoseParameter( "m2_yaw" ), 0, 1, 0, 0 ),0,0), Att.Pos, Att.Ang )

	local uniform = PPChar and PPChar.Uniform
	local create = uniform and uniform.CreateSeatModel or self.CreatePlayerModel
	local model = create(self, ply, "comm_gunner")
	if not IsValid(model) then return end
	model:SetSequence( "idle_revolver" )
	model:SetRenderOrigin( Pos - Ang:Forward() * 5 )
	model:SetRenderAngles( Ang )
	if uniform and uniform.DrawSeatModel then uniform.DrawSeatModel(model) else model:DrawModel() end
end

function ENT:PreDraw()
	self:DrawGunnerComm()

	return true
end

