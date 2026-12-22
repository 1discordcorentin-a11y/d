-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/arc9_cod2019_fire_pool/cl_init.lua
include("shared.lua")

killicon.Add("arc9_cod2019_fire_pool", "vgui/killicons/cod2019_fire.png", Color(251, 85, 25, 255))
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:Initialize()
    self:SetRenderBounds(Vector(-160, -160, -8), Vector(160, 160, 140))
    ARC9.RegisterFirePool(self)
end

function ENT:DrawTranslucent()
    -- Le hook commun choisit les foyers proches et partage le budget de cette vue.
    ARC9.RegisterFirePool(self)
end

function ENT:OnRemove()
    ARC9.UnregisterFirePool(self)
end

