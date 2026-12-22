-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_spinpage.lua
local cfg = donate.config
local mats = cfg.mats

---@class Panel
local page = {}

function page:Init()
    self.wheel = self:Add('donate.spin.wheel')

    self.mods = self:Add('Panel')
    local mods = self.mods
    do
        mods:SetTall(hh(128))
        for k, v in ipairs({
            'rare', 'epic', 'legendary'
        }) do
            local mod = mods:Add('donate.spin.mod')
            mod:SetRarity(v)
        end

        function mods.PerformLayout(s, w, h)
            s:SizeToChildren(true, false)
            s:CenterHorizontal()

            s:SetY(self:GetTall() - s:GetTall())
        end
    end

    self.play = self:Add('donate.spin.play')
end

function page:Paint(w, h)
    local gx, gy = ww(96), hh(70)
    local bw = math.max(ww(1828), hh(1828))
    local bh = math.max(ww(946), hh(946))
    local y = h - bh
    RNDX.DrawMaterial(0, w / 2 - bw / 2, y, bw, bh, color_white, mats.spins.back)
    local aw, ah = math.min(ww(1174), hh(1174)), math.min(ww(710), hh(710))
    local ay = math.min(ww(276), hh(276))
    RNDX.DrawMaterial(0, w / 2 - aw / 2, ay, aw, ah, color_white, mats.spins.arrow)
end

vgui.Register('donate.pages.spin', page, 'EditablePanel')

