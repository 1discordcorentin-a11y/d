-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_toggle.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(ACC2.ScrW*0.023, ACC2.ScrH*0.019)
    self:SetText("")
    self.ACC2Lerp = 0
    self.ACC2Activate = true
    self.ACC2LerpColor = ACC2.Colors["purple"]
    self.ACC2CanChange = true
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

function PANEL:SetDefaultStatut(bool)
    self.ACC2Activate = bool
    self.ACC2LerpColor = ACC2.Colors[(bool and "purple" or "grey")]
end

function PANEL:ChangeStatut(bool)
    self.ACC2Activate = bool
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

function PANEL:GetStatut()
    return self.ACC2Activate
end

function PANEL:CanChange(bool)
    self.ACC2CanChange = bool
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

function PANEL:Paint(w,h)
    self.ACC2Lerp = Lerp(FrameTime()*5, self.ACC2Lerp, (self.ACC2Activate and w*0.44 or 0))
    self.ACC2LerpColor = ACC2.LerpColor(FrameTime()*5, self.ACC2LerpColor, (self.ACC2Activate && self.ACC2CanChange and ACC2.Colors["purple"] or ACC2.Colors["grey"]))

    ACC2.DrawElipse(0, 0, w, h, self.ACC2LerpColor, false, false)
    ACC2.DrawCircle(w*0.28 + self.ACC2Lerp, h*0.5, h*0.4, 0, 360, ACC2.Colors["white"])
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98

function PANEL:DoClick()
    if not self.ACC2CanChange then return end

    self.ACC2Activate = !self.ACC2Activate

    if isfunction(self.OnChange) then
        self:OnChange()
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

derma.DefineControl("ACC2:Toggle", "ACC2 Toggle", PANEL, "DButton")

