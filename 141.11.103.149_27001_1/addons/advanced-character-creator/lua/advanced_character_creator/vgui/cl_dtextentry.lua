-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/vgui/cl_dtextentry.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

local PANEL = {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98

function PANEL:Init()
    self.entry = vgui.Create("DTextEntry", self)
    self.entry:Dock(FILL)
    self.entry:DockMargin(ACC2.ScrW*0.0035, 0, 0, 0)
    self.entry:SetText("")
    self.entry:SetDrawLanguageID(false)
    self.entry:SetFont("ACC2:Font:09")
    
    self.entry.ACC2PlaceHolder = ""
    self.entry.ACC2BackgroundColor = ACC2.Colors["white5"]
    self.entry.ACC2Rounded = 0

    self.entry.Paint = function(pnl,w,h)
        pnl:DrawTextEntryText(ACC2.Colors["white100"], ACC2.Colors["white100"], ACC2.Colors["white100"])
    end

    self.entry.OnGetFocus = function()
        if string.Trim(self.entry:GetValue()) == "" or tostring(self.entry:GetValue()) == tostring(self.entry.ACC2PlaceHolder) then
            self.entry:SetValue("")
        end
    end
    
    self.entry.OnLoseFocus = function()
        if string.Trim(self.entry:GetValue()) == "" then
            self.entry:SetText(self.entry.ACC2PlaceHolder)
        end
    end
end

function PANEL:BackGroundColor(color)
    self.entry.ACC2BackgroundColor = color
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function PANEL:SetPlaceHolder(text)
    self.entry.ACC2PlaceHolder = text
    self.entry:SetText(self.entry.ACC2PlaceHolder)
end

function PANEL:SetNumeric()
    self.entry:SetNumeric(true)
end

function PANEL:SetRounded(number)
    self.entry.ACC2Rounded = (number or 0)
end

function PANEL:GetText()
    return self.entry:GetText()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f33e62aab323c658dae9ac391d5e9f9c8a1cf139043da4f3fe1a7cead7b727f9

function PANEL:SetText(text)
    return self.entry:SetText(text)
end

function PANEL:Paint(w,h) 
    draw.RoundedBox(self.entry.ACC2Rounded, 0, 0, w, h, self.entry.ACC2BackgroundColor)
end

derma.DefineControl("ACC2:TextEntry", "ACC2 TextEntry", PANEL, "DPanel")

