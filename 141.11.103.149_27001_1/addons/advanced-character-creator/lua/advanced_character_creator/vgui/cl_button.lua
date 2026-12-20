-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_button.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

function PANEL:Init()
    self:SetSize(ACC2.ScrH*0.03, ACC2.ScrH*0.03)
    self:SetText("")
    self.ACC2BackgroundColor = ACC2.Colors["white100"]
    self.ACC2HoveredAlpha = 0
    self.ACC2Icon = nil
    self.ACC2Alignement = TEXT_ALIGN_LEFT
    self.ACC2TextPos = 0
    self.ACC2MinMaxLerp = {60, 0}
    self.ACC2Value = ACC2.GetSentence("invalidText")

    self:SetFont("ACC2:Font:09")
end

function PANEL:SetValue(value)
    self.ACC2Value = value
end

function PANEL:GetValue()
    return self.ACC2Value or ""
end

function PANEL:SetBackgroundColor(color)
    self.ACC2BackgroundColor = color
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

function PANEL:SetHoveredColor(color)
    self.ACC2HoveredColor = color
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function PANEL:SetIconMaterial(mat)
    self.ACC2Icon = mat
end

function PANEL:SetTextAlignement(align) 
    self.ACC2Alignement = align
end

function PANEL:Paint(w, h)
    self.ACC2HoveredAlpha = Lerp(FrameTime()*3, self.ACC2HoveredAlpha, (self:IsHovered() and self.ACC2MinMaxLerp[1] or self.ACC2MinMaxLerp[2]))

    surface.SetDrawColor(ColorAlpha(self.ACC2BackgroundColor, self.ACC2HoveredAlpha))
    surface.DrawRect(0, 0, w, h)

    if self.ACC2Icon then
        self.ACC2TextPos = ACC2.ScrW*0.025

        ACC2.DrawCircle(ACC2.ScrW*0.012, h/2, h*0.4, 0, 360, ACC2.Colors["white30"])
        
        surface.SetMaterial(self.ACC2Icon)
        surface.SetDrawColor(ACC2.Colors["white100"])
        surface.DrawTexturedRect(ACC2.ScrW*0.012 - h*0.18, h/2-h*0.4/2, h*0.4, h*0.4)
    else
        self.ACC2TextPos = self.ACC2Alignement == TEXT_ALIGN_CENTER and w/2 or ACC2.ScrW*0.005
    end

    draw.SimpleText(self.ACC2Value, self:GetFont(), self.ACC2TextPos, h/2, ACC2.Colors["white"], self.ACC2Alignement, TEXT_ALIGN_CENTER)
end

derma.DefineControl("ACC2:Button", "ACC2 Button", PANEL, "DButton")

