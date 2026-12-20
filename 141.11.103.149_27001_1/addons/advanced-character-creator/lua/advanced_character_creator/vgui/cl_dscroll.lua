-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_dscroll.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function PANEL:Init()
    local sbar = self:GetVBar()
    sbar:SetWide(ACC2.ScrW*0.003)

    function sbar:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, ACC2.Colors["grey30"])
    end
    function sbar.btnUp:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, ACC2.Colors["grey30"])
    end
    function sbar.btnDown:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, ACC2.Colors["grey30"])
    end
    function sbar.btnGrip:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, ACC2.Colors["grey30"])
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

derma.DefineControl("ACC2:DScroll", "ACC2 DScroll", PANEL, "DScrollPanel")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

