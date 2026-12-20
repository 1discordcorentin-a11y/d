-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_checkbox.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetText("")
    self:SetSize(ACC2.ScrW*0.1949, ACC2.ScrH*0.05)
    self.ACC2Lerp = 0
    self.ACC2Activate = false
    self.ACC2LerpColor = ACC2.Colors["white0"]
end

function PANEL:Paint(w,h)
    self.ACC2Lerp = Lerp(FrameTime()*12, self.ACC2Lerp, self.ACC2Activate and h/2 or 0)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98

    ACC2.DrawCircle(w/2, h/2, h/2, 0, 360, ACC2.Colors["grey84"])
    ACC2.DrawCircle(w/2, h/2, self.ACC2Lerp, 0, 360, ACC2.Colors["purple"])

    local scale = math.floor(self.ACC2Lerp)*1.2
    local divisedScale = math.floor(scale/2)

    self.ACC2LerpColor = ACC2.LerpColor(FrameTime()*12, self.ACC2LerpColor, (self.ACC2Activate and ACC2.Colors["white200"] or ACC2.Colors["white0"]))

    surface.SetDrawColor(self.ACC2LerpColor)
	surface.SetMaterial(ACC2.Materials["icon_check"])
	surface.DrawTexturedRect(w/2-h*0.3, h/2-h*0.3, h*0.6, h*0.6)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

function PANEL:DoClick()
    self.ACC2Activate = !self.ACC2Activate

    self:OnChange(self.ACC2Activate)
end

function PANEL:GetActive()
    return self.ACC2Activate
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

function PANEL:SetActive(bool)
    self.ACC2Activate = bool
end

derma.DefineControl("ACC2:CheckBox", "ACC2 CheckBox", PANEL, "DButton")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

