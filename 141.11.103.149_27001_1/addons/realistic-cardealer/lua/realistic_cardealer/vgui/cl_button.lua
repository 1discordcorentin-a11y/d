-- oink.industries
-- lua source: addons/realistic-cardealer/lua/realistic_cardealer/vgui/cl_button.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.8.7 (stable)
*/

local PANEL = {}

function PANEL:Init()
    self:SetSize(RCD.ScrH*0.03, RCD.ScrH*0.03)
    self:SetText("")
    self.RCDBackgroundColor = RCD.Colors["white100"]
    self.RCDHoveredAlpha = 0
    self.RCDIcon = nil
    self.RCDAlignement = TEXT_ALIGN_LEFT
    self.RCDTextPos = 0
    self.RCDMinMaxLerp = {60, 0}
    self.RCDValue = RCD.GetSentence("invalidText")

    self:SetFont("RCD:Font:09")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 743d20854cda96b84b46a3e5cbd4bdf54848b56a0a5e6f1602bf823878f81ae9

function PANEL:SetValue(value)
    self.RCDValue = value
end

function PANEL:GetValue()
    return self.RCDValue or ""
end

function PANEL:SetBackgroundColor(color)
    self.RCDBackgroundColor = color
end

function PANEL:SetHoveredColor(color)
    self.RCDHoveredColor = color
end

function PANEL:SetIconMaterial(mat)
    self.RCDIcon = mat
end

function PANEL:SetTextAlignement(align) 
    self.RCDAlignement = align
end

function PANEL:Paint(w, h)
    self.RCDHoveredAlpha = Lerp(FrameTime()*3, self.RCDHoveredAlpha, (self:IsHovered() and self.RCDMinMaxLerp[1] or self.RCDMinMaxLerp[2]))

    surface.SetDrawColor(ColorAlpha(self.RCDBackgroundColor, self.RCDHoveredAlpha))
    surface.DrawRect(0, 0, w, h)

    if self.RCDIcon then
        self.RCDTextPos = RCD.ScrW*0.025
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

        RCD.DrawCircle(RCD.ScrW*0.012, h/2, h*0.4, 0, 360, RCD.Colors["white30"])
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 03b1484d3766feaca8e200e3f83764cd0a4546c9c9b110b874013414106b1a13
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 743d20854cda96b84b46a3e5cbd4bdf54848b56a0a5e6f1602bf823878f81ae9
        
        surface.SetMaterial(self.RCDIcon)
        surface.SetDrawColor(RCD.Colors["white100"])
        surface.DrawTexturedRect(RCD.ScrW*0.012 - h*0.18, h/2-h*0.4/2, h*0.4, h*0.4)
    else
        self.RCDTextPos = self.RCDAlignement == TEXT_ALIGN_CENTER and w/2 or RCD.ScrW*0.005
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 06d047202678d10a91f8492171c6cd919a1e5ce3dcb1eae94bb16b027e001fef

    draw.SimpleText(self.RCDValue, self:GetFont(), self.RCDTextPos, h/2, RCD.Colors["white"], self.RCDAlignement, TEXT_ALIGN_CENTER)
end

derma.DefineControl("RCD:Button", "RCD Button", PANEL, "DButton")

