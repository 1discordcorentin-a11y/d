-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_slider.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(ACC2.ScrW*0.1949, ACC2.ScrH*0.5)
    self:SetMinMax(0, 1)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

    function self.Slider.Knob:Paint(w, h)
	    draw.NoTexture()
        ACC2.DrawCircle(w/2, h/2, ACC2.ScrH*0.008, 0, 360, ACC2.Colors["white"])
    end

    function self.Slider:Paint() end
    
    function self:Paint(w,h)
        local coef = math.Remap(self:GetValue(), self:GetMin(), self:GetMax(), 0, 1)

        draw.RoundedBox(0, 0, h*0.5-ACC2.ScrH*0.005/2, w*0.99, ACC2.ScrH*0.005, ACC2.Colors["grey"])
        draw.RoundedBox(0, 0, h*0.5-ACC2.ScrH*0.005/2, w*coef*0.99, ACC2.ScrH*0.005, ACC2.Colors["purple99"])
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

    self.TextArea:SetVisible(false)
    self.Label:SetVisible(false)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

derma.DefineControl("ACC2:Slider", "ACC2 Slider", PANEL, "DNumSlider")

