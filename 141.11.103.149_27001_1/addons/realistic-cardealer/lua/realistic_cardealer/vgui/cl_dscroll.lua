-- oink.industries
-- lua source: addons/realistic-cardealer/lua/realistic_cardealer/vgui/cl_dscroll.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.8.7 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 942eb197d30d5d916d17ae34401c4b1862046b7e83082741814b43e033acca79
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 942eb197d30d5d916d17ae34401c4b1862046b7e83082741814b43e033acca79

function PANEL:Init()
    local sbar = self:GetVBar()
    sbar:SetWide(RCD.ScrW*0.003)

    function sbar:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
    function sbar.btnUp:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
    function sbar.btnDown:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
    function sbar.btnGrip:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, RCD.Colors["grey30"])
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 06d047202678d10a91f8492171c6cd919a1e5ce3dcb1eae94bb16b027e001fef
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 743d20854cda96b84b46a3e5cbd4bdf54848b56a0a5e6f1602bf823878f81ae9
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ec847403489b4dd09679f23ea32ea9a6540badc033569560fb0140b597d061a0

derma.DefineControl("RCD:DScroll", "RCD DScroll", PANEL, "DScrollPanel")

