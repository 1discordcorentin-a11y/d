-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ztm_trashburner/cl_init.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112

function ENT:Initialize()
	ztm.Trashburner.Initialize(self)
end

function ENT:Draw()
	self:DrawModel()
	ztm.Trashburner.Draw(self)
end

function ENT:Think()
	ztm.Trashburner.Think(self)
	self:SetNextClientThink(CurTime())

	return true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

function ENT:UpdateVisuals()
	ztm.Trashburner.UpdateVisuals(self)
end

function ENT:Remove()
	ztm.Trashburner.Remove(self)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

