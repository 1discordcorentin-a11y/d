-- oink.industries
-- lua source: addons/donate_menu/lua/donate/panels/cl_wheel.lua
local back = WebMaterial('donate/wheel/back.png', 'smooth')
local arrowMat = WebMaterial('donate/wheel/arrow.png', 'smooth')
local itemMat = WebMaterial('donate/wheel/item.png', 'smooth')
local rouletteSound = Sound('donate/spin/roulette.mp3')


local function toNormal(angle)
    local i = math.floor(angle / 360)
    if i >= 1 then
        angle = angle - 360 * i
    end
    return angle
end


---@class Panel
local a = {}

function a:Init()
    self:Dock(LEFT)
    self:SetWide(ww(883))
    self:SetTall(hh(833))

    self.arrow = self:Add('Panel')
    local arrow = self.arrow
    do
        arrow:SetSize(hh(450), hh(450))
        arrow:SetPos(hh(218), hh(220))

        function arrow:Paint(w, h)
            draw.NoTexture()
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(arrowMat)
            surface.DrawTexturedRectRotated(w / 2, h / 2, w, h, self.angle or 0)
        end
    end

    self.items = self:Add('Panel')
    local items = self.items
    do
        items:Dock(FILL)
    end
    timer.Simple(0, function()
        -- self:BuildAwards(IGS.SPINS['обычный'])
    end)
end

function a:BuildAwards(tbl)
    if self.isSpinning then return end
    self.arrow.angle = 0
    self.tbl = tbl
    local w, h = self:GetSize()

    local centerX, centerY = w / 2, h / 2
    local radius = math.min(w, h) * 0.34
    local segments = 10
    local angleStep = 360 / segments

    self.awards = self.awards or {}
    for k, v in ipairs(self.awards) do
        v:Remove()
    end

    for i, v in ipairs(tbl.drops) do
        i = i - 1
        local angleDeg = 180 + angleStep * i
        local angleRad = math.rad(angleDeg)

        local itemX = centerX + math.cos(angleRad) * radius
        local itemY = centerY + math.sin(angleRad) * radius

        local stored = donate.Spins.Stored[v.name]
        local icon = stored:GetIcon()
        local model = stored:GetModel()

        local iconPnl
        local modelPnl
        local placeholderPnl

        if icon ~= nil then
            iconPnl = self:Add('EditablePanel')
            iconPnl:SetSize(ww(192), hh(109))
            iconPnl:SetPos(itemX - ww(96), itemY - hh(54))
            iconPnl.Paint = function(_, pw, ph)
                surface.SetDrawColor(color_white)
                surface.SetMaterial(icon)
                surface.DrawTexturedRect(0, 0, pw, ph)
            end
        elseif model ~= nil then
            modelPnl = self:Add('donate.model')
            modelPnl:Dock(NODOCK)
            modelPnl:SetModel(model)
            modelPnl:SetSize(ww(192), hh(109))
            modelPnl:SetPos(itemX - ww(96), itemY - hh(54))
            modelPnl.LayoutEntity = function() end
        else
            placeholderPnl = self:Add('EditablePanel')
            placeholderPnl:SetSize(ww(192), hh(109))
            placeholderPnl:SetPos(itemX - ww(96), itemY - hh(54))
        end

        self.awards[#self.awards + 1] = iconPnl or modelPnl or placeholderPnl
    end
end

function a:SpinTo(index)
    -- self.isSpinning = true
    index = 7 + index
    local arrow = self.arrow
    local loop = math.random(5, 10)

    surface.PlaySound(rouletteSound)
    local anim = self:NewAnimation(4, 0, 0.4, function()
        -- self.isSpinning = false
    end)

    local add = 36 * (index - 1) + math.random(0, 36)

    anim.Think = function(_, _, frac)
        local angle = -(toNormal((loop * 360 + add) * frac))

        local currItem = (math.abs(angle) + 90) % 360
        currItem = math.floor(currItem / 35) % 10

        currItem = math.abs(math.Round(angle / 360))
        arrow.angle = angle
        self.angle = angle
        self.currItem = currItem
    end
end

function a:SpinMany(tbl)
    self.isSpinning = true
    for i = 1, #tbl do
        timer.Simple((i - 1) * 4, function()
            if not self:IsValid() then return end
            self:SpinTo(tbl[i])
            if i == #tbl then
                timer.Simple(4, function()
                    self.isSpinning = false
                end)
            end
        end)
    end
end

local function toCurrentSpin(spin)
    spin = spin + 3
    if spin >= 10 then
        spin = spin - 10
    end
    return spin
end

function a:Paint(w, h)
    surface.SetDrawColor(255, 255, 255, 255 * .25)
    surface.SetMaterial(back)
    surface.DrawTexturedRect(0, 0, w, h)

    self.angle = self.arrow.angle or 0
    local angle = -self.angle
    local centerX, centerY = w / 2, h / 2
    local radius = math.min(w, h) * 0.33
    local segments = 10
    local angleStep = 360 / segments

    local scale = 0.9
    local itemW, itemH = ww(256 * scale), hh(253 * scale)

    local currItem = toCurrentSpin(math.floor(angle / 36))

    -- local currItem = 0
    -- print(self.angle)
    -- currItem = math.floor(currItem / 36) % 10

    local tbl = self.tbl
    if not tbl then return end

    for i = 0, segments - 1 do
        local angleRot = toNormal(180 + angleStep * i)

        local angleRad = math.rad(angleRot)

        local itemX = centerX + math.cos(angleRad) * radius
        local itemY = centerY + math.sin(angleRad) * radius

        surface.SetDrawColor(tbl.drops[i + 1].color:WithAlpha(currItem == i and 1 or 0.2))
        surface.SetMaterial(itemMat)
        surface.DrawTexturedRectRotated(itemX, itemY, itemW, itemH, -angleRot)
    end
end

vgui.Register('donate.wheel', a, 'Panel')

