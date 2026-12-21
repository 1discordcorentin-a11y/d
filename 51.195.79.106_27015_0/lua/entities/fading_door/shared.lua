-- oink.industries
-- lua source: lua/entities/fading_door/shared.lua
ENT.Base = "base_wire_entity"
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "FadeMaterial")
	self:NetworkVar("Bool", 0, "FadeActive")
end

