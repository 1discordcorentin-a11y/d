-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr2_blackops_ltv_mg/cl_attached_playermodels.lua
include("entities/lvs_tank_wheeldrive/modules/cl_attachable_playermodels.lua")

function ENT:DrawGunner()
	local pod = self:GetGunnerSeat()

	if not IsValid( pod ) then self:RemovePlayerModel( "mg_gunner" ) return end

	local plyL = LocalPlayer()
	local ply = pod:GetDriver()

	if not IsValid( ply ) or (ply == plyL and not pod:GetThirdPersonMode()) then self:RemovePlayerModel( "mg_gunner" ) return end

	local ID = self:LookupAttachment( "turret" )
	local Att = self:GetAttachment( ID )

	if not Att then self:RemovePlayerModel( "mg_gunner" ) return end

	local Pos,Ang = LocalToWorld( Vector(0,-46,10), Angle(-math.Remap( self:GetPoseParameter( "turret_yaw" ), 0, 1,-90, -90 ),0,-90), Att.Pos, Att.Ang )

	local uniform = PPChar and PPChar.Uniform
	local create = uniform and uniform.CreateSeatModel or self.CreatePlayerModel
	local model = create(self, ply, "mg_gunner")
	if not IsValid(model) then return end
	-- L'orientation des jambes reste attachée au modèle de ce tireur.
	if not model.PPGunnerPose then
		local left = model:LookupBone("ValveBiped.Bip01_L_Thigh")
		local right = model:LookupBone("ValveBiped.Bip01_R_Thigh")
		local calfL = model:LookupBone("ValveBiped.Bip01_L_Calf")
		local calfR = model:LookupBone("ValveBiped.Bip01_R_Calf")
		if left and right and calfL and calfR then
			model:ManipulateBoneAngles(left, Angle(0, -65, 0))
			model:ManipulateBoneAngles(right, Angle(0, -65, 0))
			model:ManipulateBoneAngles(calfL, Angle(0, 90, 0))
			model:ManipulateBoneAngles(calfR, Angle(0, 90, 0))
		end
		model.PPGunnerPose = true
	end
	model:SetSequence( "idle_revolver" )
	model:SetRenderOrigin( Pos )
	model:SetRenderAngles( Ang )
	if uniform and uniform.DrawSeatModel then uniform.DrawSeatModel(model) else model:DrawModel() end
end


function ENT:PreDraw()
	self:DrawGunner()
	
	return true
end

