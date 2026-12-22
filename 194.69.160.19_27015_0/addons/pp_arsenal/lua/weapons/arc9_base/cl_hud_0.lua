-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/cl_hud.lua
-- Minimal weapon status display. Customization and optic overlays remain usable.
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

local cl_drawhud = GetConVar("cl_drawhud")

function SWEP:ShouldDrawCrosshair() return false end
function SWEP:DoDrawCrosshair() return true end

function SWEP:GetBinding(bind)
    return string.upper(input.LookupBinding(bind) or bind)
end

function SWEP:GetStatusHUDLines(ct)
    local lines = {}
    local danger=GetConVar("arc9_center_jam"):GetBool() and self:GetJammed()
    if danger then
        lines[#lines + 1] = "Arme enrayée [" .. self:GetBinding("+reload") .. "]"
    end
    if GetConVar("arc9_center_overheat"):GetBool() and self:GetProcessedValue("Overheat", true) then
        local capacity = self:GetProcessedValue("HeatCapacity", true) or 0
        if self:GetHeatLockout() or (capacity > 0 and self:GetHeatAmount() >= capacity * 0.75) then
            lines[#lines + 1] = "Surchauffe"
            danger=true
        end
    end
    if GetConVar("arc9_center_bipod"):GetBool() then
        if self:GetBipod() then
            lines[#lines + 1] = "Bipied déployé"
        elseif self:CanBipod() then
            lines[#lines + 1] = "Déployer le bipied [" .. self:GetBinding("+attack2") .. "]"
        end
    end
    local mode = self:GetFiremodeName()
    if self.PPStatusLastFiremode == nil then
        self.PPStatusLastFiremode = mode
    elseif mode != self.PPStatusLastFiremode and self:GetReadyTime() <= ct then
        self.PPStatusLastFiremode = mode
        self.PPStatusFiremodeUntil = ct + 1.2
    end
    if GetConVar("arc9_center_firemode"):GetBool() and (self.PPStatusFiremodeUntil or 0) > ct then
        lines[#lines + 1] = "Mode de tir : " .. mode
    end
    return lines,danger
end

function SWEP:DrawHUD()
    if not cl_drawhud:GetBool() then return end

    local customizing=self:GetCustomize() or self.CustomizeHUD
    if customizing then self:DrawCustomizeHUD() end
    self:DrawRadialMenu()

    -- A scope lens/reticle is part of aiming, not the removed information HUD.
    local sight = self:GetSight()
    local vision=PP and PP.UI and PP.UI.Vision
    local primaryView=not vision or not vision.IsPrimaryView or vision.IsPrimaryView(LocalPlayer())
    if primaryView and sight and self:GetSightAmount()>.75 and sight.FlatScope and sight.FlatScopeOverlay then
        local w, h = ScrW(), ScrH()
        surface.SetMaterial(sight.FlatScopeOverlay)
        surface.SetDrawColor(255, 255, 255)
        if sight.FlatScopeBlackBox then
            local side=math.min(w,h)
            local x,y=(w-side)*.5,(h-side)*.5
            surface.DrawTexturedRect(x,y,side,side)
            surface.SetDrawColor(0, 0, 0)
            if x>0 then
                surface.DrawRect(0,0,x,h)
                surface.DrawRect(w-x,0,x,h)
            elseif y>0 then
                surface.DrawRect(0,0,w,y)
                surface.DrawRect(0,h-y,w,y)
            end
        else
            surface.DrawTexturedRect(0, (h - w) / 2, w, w)
        end
    end

    local presenter=PP and PP.HUD
    if not primaryView or (presenter and presenter.IsGameplayHUDVisible and not presenter.IsGameplayHUDVisible(LocalPlayer()))
        or customizing or ARC9.RadialMenuOpen then return end
    local status,danger=self:GetStatusHUDLines(CurTime())
    if #status==0 then return end
    local hud=PP and PP.UI and PP.UI.HUD
    if hud and hud.EquipmentHint then
        hud.EquipmentHint("arc9_weapon_status",table.concat(status,"\n"),nil,"alert",nil,danger and "danger" or nil)
        return
    end
    if hud and hud.Hint then
        hud.Hint("arc9_weapon_status",table.concat(status,"\n"),nil,"alert",.72)
        return
    end
    local y = ScrH() * 0.72
    for _, text in ipairs(status) do
        draw.SimpleTextOutlined(text, "ARC9_12", ScrW() / 2, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        y = y + ARC9.ScreenScale(14)
    end
end

SWEP.InvalidateSelectIcon = false

function SWEP:DrawWeaponSelection(x, y, w, h, a)
    if self.EntitySelectIcon then
        if !self.Mat_Select then
            self.Mat_Select = Material("entities/" .. self:GetClass() .. ".png")
        end

        surface.SetDrawColor(255, 255, 255, a)
        surface.SetMaterial(self.Mat_Select)

        if w > h then
            y = y - ((w - h) / 2)
        end

        surface.DrawTexturedRect(x, y, w, w)
        return
    elseif self.CustomSelectIcon then
        surface.SetDrawColor(255, 255, 255, a)
        surface.SetMaterial(self.CustomSelectIcon)

        h = w / 2

         y = y + (h / 8)

        surface.DrawTexturedRect(x, y, w, h)
        return
    end

    local selecticon = self.AutoSelectIcon

    if !selecticon or self.InvalidateSelectIcon then
        self:DoIconCapture()

        local filename = ARC9.PresetPath .. self:GetPresetBase() .. "_icon." .. ARC9.PresetIconFormat
        if !file.Exists(filename, "DATA") then
            filename = ARC9.PresetPath .. self:GetPresetBase() .. "/default." .. ARC9.PresetIconFormat
        end
        selecticon = Material("data/" .. filename, "smooth")
    end

    if !selecticon then return end

    self.WepSelectIcon = selecticon:GetTexture("$basetexture")
    if self:GetJammed() then
        surface.SetDrawColor(200, 50, 50, a)
    else
        surface.SetDrawColor(255, 255, 255, a)
    end

    surface.SetMaterial(selecticon)
    if w > h then
        y = y - ((w - h) / 2)
    end
    -- render.PushFilterMag( TEXFILTER.POINT )
    -- render.PushFilterMin( TEXFILTER.POINT )
    render.PushFilterMag( 0 )
    render.PushFilterMin( 0 )
    surface.DrawTexturedRect(x, y, w, w)
    render.PopFilterMin()
    render.PopFilterMag()
    // surface.DrawTexturedRectUV(x, y, w, w, 0, 0, 1, 1)
end

SWEP.AutoSelectIcon = nil

function SWEP:DoIconCapture(instant)
    if instant then self:DoPresetCapture(ARC9.PresetPath .. self:GetPresetBase() .. "_icon") return end
    timer.Simple(0.05, function() -- helps with flickering
        if IsValid(self) then
            self:DoPresetCapture(ARC9.PresetPath .. self:GetPresetBase() .. "_icon")
        end
    end)
end

function SWEP:RangeUnitize(range)
    return tostring(math.Round(range * ARC9.HUToM)) .. ARC9:GetPhrase("unit.meter")
end

function SWEP:CustomAmmoDisplay() return { Draw = false } end

