-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/hook_beam/cl_init.lua
include('shared.lua')
     
local matBeam                   = Material( "effects/tool_tracer" )
     
function ENT:Initialize()              
     
		self.Size = 0
		self.MainStart = self.Entity:GetPos()
		self.MainEnd = self.EndPos
		self.dAng = (self.MainEnd - self.MainStart):Angle()
		self.speed = 5000
		self.startTime = CurTime()
		self.endTime = CurTime() + self.speed
		self.dt = -1   
end
     
function ENT:Think()
     
		self.Entity:SetRenderBoundsWS( self.EndPos, self.Entity:GetPos(), Vector()*8 )
           
		self.Size = math.Approach( self.Size, 1, 10*FrameTime() )
end
     
function ENT:DrawMainBeam( StartPos, EndPos, dt, dist )

		local TexOffset = 0
           
		local ca = Color(255,255,255,255)
           
		//EndPos = StartPos + (self.dAng * ((1 - dt)*dist))
           
		-- Beam effect
		render.SetMaterial( matBeam )
		render.DrawBeam( StartPos, EndPos,2,TexOffset*-0.4, TexOffset*-0.4 + StartPos:Distance(EndPos) / 256,ca )

end
     
function ENT:Draw()
		local Owner = self.Entity:GetOwner()
		if (!Owner || Owner == NULL) then return end
     
		local StartPos          = self.Entity:GetPos()
		local EndPos            = self.EndPos
		local ViewModel         = Owner == LocalPlayer()
     
		if (EndPos == Vector(0,0,0)) then return end
           
		if ( ViewModel ) then

			local vm = Owner:GetViewModel()
			if (!vm || vm == NULL) then return end
			local attachment = vm:GetAttachment( 1 )
			if !attachment then return end
			StartPos = attachment.Pos
           
		else

		local vm = Owner:GetActiveWeapon()
		if (!vm || vm == NULL) then return end
		local attachment = vm:GetAttachment( 1 )
		StartPos = attachment and attachment.Pos
		end
     
	if not StartPos then return end
           
	local TexOffset = CurTime() * -2
           
	local Distance = EndPos:Distance( StartPos ) * self.Size

	local et = (self.startTime + (Distance/self.speed))
	if(self.dt != 0) then
		self.dt = (et - CurTime()) / (et - self.startTime)
	end
	if(self.dt < 0) then
	self.dt = 0
	end
	self.dAng = (EndPos - StartPos):Angle():Forward()
     
	gbAngle = (EndPos - StartPos):Angle()
	local Normal    = gbAngle:Forward()
     
	self:DrawMainBeam( StartPos, EndPos, self.dt, Distance )
             
end
function ENT:IsTranslucent()
	return true
end


