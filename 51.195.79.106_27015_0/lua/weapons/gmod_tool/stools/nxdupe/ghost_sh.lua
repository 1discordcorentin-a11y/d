-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/nxdupe/ghost_sh.lua
-- the EntityModifiers that will be applied to the ghost
local GhostModifiers = { "material", "colour" }

--
--	Make the ghost entities
--
function TOOL:MakeGhostFromTable( EntTable, pParent, HoldAngle, HoldPos )
	if not EntTable then return end
	if not util.IsValidModel(EntTable.Model) then return end

	local GhostEntity = nil

	if EntTable.Model:sub( 1, 1 ) == "*" then
		GhostEntity = ents.Create( "func_physbox" )
	else
		GhostEntity = ents.Create( "gmod_ghost" )
	end

	-- If there are too many entities we might not spawn..
	if not IsValid(GhostEntity) then return end

	duplicator.DoGeneric( GhostEntity, EntTable )

	GhostEntity:SetPos( EntTable.LocalPos + HoldPos )
	GhostEntity:SetAngles( EntTable.LocalAngle )
	GhostEntity:Spawn()

	for _, modifier in ipairs(GhostModifiers) do
		if EntTable.EntityMods and EntTable.EntityMods[modifier] then
			local data = EntTable.EntityMods[modifier]

			if modifier == "colour" and (not data.Color or not data.Color.a or not data.Color.r or not data.Color.g or not data.Color.b) then
				print("Bullshit color!")
				print("Modifier data:")
				PrintTable(data)
				print("EntTable:")
				PrintTable(EntTable)

				continue
			end

			duplicator.EntityModifiers[modifier](self:GetOwner(), GhostEntity, data)
		end
	end

	GhostEntity:DrawShadow( false )
	GhostEntity:SetMoveType( MOVETYPE_NONE )
	GhostEntity:SetSolid( SOLID_VPHYSICS );
	GhostEntity:SetNotSolid( true )
	GhostEntity:SetRenderMode( RENDERMODE_TRANSALPHA )

	local color = GhostEntity:GetColor()
	color.a = color.a * 150 / 255
	GhostEntity:SetColor( color )

	GhostEntity.Pos 	= EntTable.LocalPos
	GhostEntity.Angle 	= EntTable.LocalAngle - HoldAngle

	if pParent then
		GhostEntity:SetParent( pParent )
	end

	-- If we're a ragdoll send our bone positions
	if EntTable.Class == "prop_ragdoll" then
		for k, v in pairs( EntTable.PhysicsObjects ) do
			local lPos = v.LocalPos
			-- The physics object positions are stored relative to the head entity
			if ( pParent ) then
				lPos = pParent:LocalToWorld( v.LocalPos )
				lPos = GhostEntity:WorldToLocal( v.LocalPos )
			else
				lPos = lPos + HoldPos
			end
			GhostEntity:SetNetworkedBonePosition( k, lPos, v.LocalAngle )
		end
	end

	return GhostEntity

end


--
--	Starts up the ghost entities
--
function TOOL:ScheduleGhostBatch()
	self:SetPercentText("Ghosting")
	self.NextAddGhostTime = CurTime() + .2
	self.UnfinishedGhost = true
end

function TOOL:StartGhostEntities( EntityTable, Head, HoldPos, HoldAngle )
	self.UnfinishedGhost = false
	if not EntityTable or not EntityTable[ Head ] then return end

	self:ReleaseGhostEntity()
	self.GhostEntities = {}
	self.GhostEntitiesCount = 0

	-- Make the head entity first
	self.GhostEntities[ Head ] = self:MakeGhostFromTable( EntityTable[ Head ], self.GhostEntities[ Head ], HoldAngle, HoldPos )

	if not IsValid(self.GhostEntities[ Head ]) then return self:SetPercent(-1) end

	-- Set NW vars for clientside
	self.Weapon:SetNetworkedEntity( "GhostEntity", self.GhostEntities[ Head ] )
	self.Weapon:SetNetworkedVector( "HeadPos", self.GhostEntities[ Head ].Pos )
	self.Weapon:SetNetworkedAngle( 	"HeadAngle", self.GhostEntities[ Head ].Angle )
	self.Weapon:SetNetworkedVector( "HoldPos", HoldPos )
	self.Weapon:SetNetworkedAngle( "HoldAngle", EntityTable[ Head ].LocalAngle )

	if not IsValid(self.GhostEntities[ Head ]) then
		self:ReleaseGhostEntity()
		self.GhostEntities = nil
		self.UnfinishedGhost = false
		return
	end

	self.GhostEntitiesCount = 1
	self:ScheduleGhostBatch()

end

--
--	Update the ghost entity positions
--
function TOOL:UpdateGhostEntities()

	if SERVER and not self.GhostEntities then return end

	local tr = util.GetPlayerTrace( self:GetOwner(), self:GetOwner():GetAimVector() )
	local trace = util.TraceLine( tr )
	if not trace.Hit then return end

	local Snapping = self:GetOwner():KeyDown(IN_SPEED)

	local angle  = self:GetOwner():GetAngles()
	angle.pitch = 0
	angle.roll = 0

	if Snapping then
		angle.yaw = math.Round( angle.yaw / 45 ) * 45
	end
	angle.yaw = angle.yaw + self:GetClientNumber( "angle" )

	local GhostEnt = nil
	local HoldPos = nil

	if SERVER then
		GhostEnt = self.GhostEntities[ self.HeadEntityIdx ]
		HoldPos = self.HoldPos

		local height = self:GetClientNumber( "height" )
		if(height > 1024)then height = 1024 end
		self.Weapon:SetNetworkedFloat( "height", height )

		self.Weapon:SetNetworkedBool( "worldOrigin", false )
		self.Weapon:SetNetworkedBool( "worldAngles", false )
		if self.StartPos and self:GetClientNumber( "worldOrigin" ) ~= 0 then
			-- Paste at Original Location
			self.Weapon:SetNetworkedBool( "worldOrigin", true )
			self.Weapon:SetNetworkedVector( "StartPos", self.StartPos )
			trace.HitPos = self.StartPos
		elseif self:GetClientNumber( "worldAngles" ) ~= 0 then
			-- Paste at Original Angle
			self.Weapon:SetNetworkedBool( "worldAngles", true )
		else
			-- nothing checked
		end
		trace.HitPos = trace.HitPos + Vector(0,0,height)
	else
		-- TODO: fix client part for "worldAngles"
		GhostEnt = self.Weapon:GetNetworkedEntity( "GhostEntity", nil )
		GhostEnt.Pos = self.Weapon:GetNetworkedVector( "HeadPos", Vector(0,0,0) )
		GhostEnt.Angle = self.Weapon:GetNetworkedAngle( "HeadAngle", Angle(0,0,0) )
		HoldPos = self.Weapon:GetNetworkedVector( "HoldPos", Vector(0,0,0) )

		if self.Weapon:GetNetworkedBool( "worldOrigin" ) then
			-- Paste at Original Location
			trace.HitPos = self.Weapon:GetNetworkedVector( "StartPos" )
		else
			-- Paste at Original Angles or nothing checked
		end
		local height = self.Weapon:GetNetworkedFloat( "height" )
		if(height > 1024)then height = 1024 end
		trace.HitPos = trace.HitPos + Vector(0,0,height)

	end

	if not IsValid(GhostEnt) then
		self:ReleaseGhostEntity()
		self.GhostEntities = nil
		self.UnfinishedGhost = false
		return
	end

	GhostEnt:SetMoveType( MOVETYPE_VPHYSICS )
	GhostEnt:SetNotSolid( true )

	local TargetPos = GhostEnt:GetPos() - GhostEnt:LocalToWorld( HoldPos )

	local PhysObj = GhostEnt:GetPhysicsObject()
	if PhysObj and PhysObj:IsValid() then

		PhysObj:EnableMotion( false )
		PhysObj:SetPos( TargetPos + trace.HitPos )

		if self.Weapon:GetNetworkedBool( "worldOrigin" ) or self.Weapon:GetNetworkedBool( "worldAngles" )then
			-- Paste at Original Location or Paste at Original Angles
			PhysObj:SetAngles( self.Weapon:GetNetworkedAngle( "HoldAngle" ) + Angle(0, self:GetClientNumber( "angle" ), 0) )
		else
			-- nothing checked
			PhysObj:SetAngles( (GhostEnt.Angle or Angle(0,0,0)) + angle )
		end

		PhysObj:Wake()

	else

		-- Give the head ghost entity a physics object
		-- This way the movement will be predicted on the client
		if CLIENT then
			GhostEnt:PhysicsInit( SOLID_VPHYSICS )
		end

	end

end

--
--	Add more ghost ents
--
function TOOL:AddToGhost()
	local LimitedGhost = ( self:GetClientNumber( "LimitedGhost" ) == 1 ) or AdvDupe.LimitedGhost(self:GetOwner())
	limit = not LimitedGhost and AdvDupe.GhostLimitNorm(self:GetOwner()) or LimitedGhost and AdvDupe.GhostLimitLimited(self:GetOwner())

	if self.GhostEntitiesCount < limit then

		if not self.GhostEntities or not IsValid(self.GhostEntities[self.HeadEntityIdx]) then
			self:ReleaseGhostEntity()
			self.GhostEntities = nil
			self.UnfinishedGhost = false
			return
		end

		if AdvDupe[self:GetOwner()].PercentText ~= "Ghosting" then
			self:SetPercentText("Ghosting")
		end

		self.GhostEntities[self.HeadEntityIdx]:SetPos(		self.Entities[self.HeadEntityIdx].LocalPos + self.HoldPos )
		self.GhostEntities[self.HeadEntityIdx]:SetAngles(	self.Entities[self.HeadEntityIdx].LocalAngle )
		self.GhostEntities[self.HeadEntityIdx].Pos 		=	self.Entities[self.HeadEntityIdx].LocalPos
		self.GhostEntities[self.HeadEntityIdx].Angle 	=	self.Entities[self.HeadEntityIdx].LocalAngle - self.HoldAngle
		self.Weapon:SetNetworkedVector( "HeadPos",			self.GhostEntities[self.HeadEntityIdx].Pos )
		self.Weapon:SetNetworkedAngle( 	"HeadAngle",		self.GhostEntities[self.HeadEntityIdx].Angle )
		self.Weapon:SetNetworkedVector( "HoldPos",			self.HoldPos )

		local ghostcount = 0
		for k, entTable in pairs( self.Entities ) do
			if not self.GhostEntities[ k ] then
				self.GhostEntities[ k ] = self:MakeGhostFromTable( entTable, self.GhostEntities[self.HeadEntityIdx], self.HoldAngle, self.HoldPos )

				ghostcount = ghostcount + 1
				self.GhostEntitiesCount = self.GhostEntitiesCount + 1
			end
			if ghostcount == AdvDupe.GhostsPerTick(self:GetOwner()) then
				self.UnfinishedGhost = true
				self:SetPercent( 100 * self.GhostEntitiesCount / math.min(limit, self.NumOfEnts) )
				return
			end
		end

	end

	self.UnfinishedGhost = false
	self:SetPercent(100)
	timer.Simple(.1, function() AdvDupe.SetPercent( self:GetOwner(), -1) end) --hide progress bar
end

--
--	Hides/Unhides ghost
--
local next_ghost_remove_timer_number = 1
function TOOL:HideGhost(Hide)
	if CLIENT then return end
	if not Hide and (!self.GhostEntities or !self.GhostEntities[ self.HeadEntityIdx ] || !self.GhostEntities[ self.HeadEntityIdx ]:IsValid() ) then
		self:StartGhostEntities( self.Entities, self.HeadEntityIdx, self.HoldPos, self.HoldAngle )
	elseif self.GhostEntities then
		for k,v in pairs( self.GhostEntities ) do
			if ( v:IsValid() ) then
				v:SetNoDraw(Hide)
			else
				self.GhostEntities[k] = nil
			end
		end
	end
	if Hide and self.GhostEntities then
		if not self.GhostCleanUpTimerName then
			local timer_name = "AdvDupeGhost"..next_ghost_remove_timer_number
			next_ghost_remove_timer_number = next_ghost_remove_timer_number + 1
			self.GhostCleanUpTimerName = timer_name
		end
		local ghosts = self.GhostEntities
		local ply = self:GetOwner()
		timer.Create(self.GhostCleanUpTimerName, 180, 1,
			function ()
				if ghosts then
					for k,v in pairs(ghosts) do
						if v:IsValid() then v:Remove() end
						ghosts[k] = nil
					end
					ghosts = nil
				end
				if ply and IsValid(ply) then
					timer.Simple(.1, function() AdvDupe.SetPercent( ply, -1 ) end) --hide progress bar
				end
			end
		)
	elseif not Hide and self.GhostCleanUpTimerName then
		timer.Stop(self.GhostCleanUpTimerName)
	end
end

