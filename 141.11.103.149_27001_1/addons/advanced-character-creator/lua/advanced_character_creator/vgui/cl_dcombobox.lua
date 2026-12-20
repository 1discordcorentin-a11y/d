-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_dcombobox.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

function PANEL:Init()
    self:SetText("")
    self:SetSize(ACC2.ScrW*0.1949, ACC2.ScrH*0.05)
    self:SetFont("ACC2:Font:09")
    self:SetTextColor(ACC2.Colors["white100"])
    self.ACC2Rounded = 0
end

function PANEL:SetRounded(number)
    self.ACC2Rounded = (number or 0)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

function PANEL:Paint(w,h)
    draw.RoundedBox(self.ACC2Rounded, 0, 0, w, h, ACC2.Colors["white5"])
    self:DrawTextEntryText(ACC2.Colors["white100"], ACC2.Colors["white100"], ACC2.Colors["white100"])
end

derma.DefineControl("ACC2:DComboBox", "ACC2 DComboBox", PANEL, "DComboBox")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

