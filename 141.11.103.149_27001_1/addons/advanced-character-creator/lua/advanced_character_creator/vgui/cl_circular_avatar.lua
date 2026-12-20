-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_circular_avatar.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

function PANEL:Init()
    self.ACC2Avatar = vgui.Create("AvatarImage", self)
    self.ACC2Avatar:Dock(FILL)
    self.ACC2Avatar:SetPaintedManually(true)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

function PANEL:Paint(w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

    ACC2.DrawCircle(w/2, h/2, w/2, 0, 380, ACC2.Colors["white"])

    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)

    self.ACC2Avatar:PaintManual()

    render.SetStencilEnable(false)
    render.ClearStencil()
end

vgui.Register("ACC2:CircularAvatar", PANEL)

