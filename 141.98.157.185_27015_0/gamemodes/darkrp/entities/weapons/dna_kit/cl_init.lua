-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/dna_kit/cl_init.lua
include('shared.lua')

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
	self:SetHoldType("pistol")
end

local WorldModel = ClientsideModel(SWEP.WorldModel)
WorldModel:SetNoDraw(true)
function SWEP:DrawWorldModel()
		local _Owner = self:GetOwner()

		if (IsValid(_Owner)) then
            -- Specify a good position
			local offsetVec = Vector(12, -2, 0)
			local offsetAng = Angle(-90, 0, 0)
			
			local boneid = _Owner:LookupBone("ValveBiped.Bip01_R_Hand") -- Right Hand
			if !boneid then return end

			local matrix = _Owner:GetBoneMatrix(boneid)
			if !matrix then return end

			local newPos, newAng = LocalToWorld(offsetVec, offsetAng, matrix:GetTranslation(), matrix:GetAngles())

			WorldModel:SetPos(newPos)
			WorldModel:SetAngles(newAng)

            WorldModel:SetupBones()
		else
			WorldModel:SetPos(self:GetPos())
			WorldModel:SetAngles(self:GetAngles())
		end

		WorldModel:DrawModel()
end

function SWEP:ShouldDrawViewModel()
	return false
end

local next_send = CurTime()

function SWEP:PrimaryAttack()
	if next_send > CurTime() then
		return
	end
	next_send = CurTime() + 2
	debugoverlay.Line(self.Owner:EyePos() + self.Owner:GetAimVector(), self.Owner:EyePos() + (self.Owner:GetAimVector() * 1000), 3) 
	if IsValid(CP.DNAFocus) then
		net.Start("DNA")
			net.WritePlayer(CP.DNAFocus)
		net.SendToServer()
	end
	self:SetNextPrimaryFire(CurTime() + 2)
end

local blue = Color(50, 50, 200)

net.Receive("DNA", function()
	local inflictor = net.ReadString()
	local attacker = net.ReadEntity()
	local msg = ""
	if IsValid(attacker) && attacker:IsPlayer() then
		msg = msg .. "Killer: " .. attacker:Nick() .. " | Job: " .. team.GetName(attacker:Team())
	end
	if attacker && attacker:IsWorld() then
		msg = msg .. "Killer: Unknown | Legs Broken"
	end
	msg = msg .. " | Weapon: " .. inflictor
	chat.AddText(blue, "DNA | ", color_white, msg)
end)
