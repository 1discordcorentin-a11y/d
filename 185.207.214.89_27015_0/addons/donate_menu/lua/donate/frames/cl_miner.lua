-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_miner.lua
---@class Panel
local a = {}

function a:Init()
    self:Dock(FILL)
    self:DockMargin(0, hh(88), 0, 0)

    self.streak = self:Add('donate.miner.streak')

    self.left = self:Add('Panel')
    local left = self.left
    do
        left:Dock(LEFT)
        left:SetWide(hh(546))
        left:DockMargin(ww(210), hh(0), 0, 0)

        left.bet = left:Add('donate.miner.bet')
        left.bombs = left:Add('donate.miner.bombs')

        left.footer = left:Add('donate.miner.footer')
    end

    self.field = self:Add('donate.miner.field')
    left.field = self.field
end

function a:CloseAnim()
    self:Remove()
end

function a:OnRemove()
    net.Start('donate.miner.leave')
    net.SendToServer()
end

vgui.Register('donate.pages.miner', a, 'EditablePanel')

