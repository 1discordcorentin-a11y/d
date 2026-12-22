-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_pack.lua
local UI=PP.UI
local S=UI.Scale

function UI.RegisterPackControls()
    if UI.PackControlsRegistered then return end
    UI.PackControlsRegistered=true
    local binder={}
    function binder:Init() end
    function binder:Setup()
        self:Clear()
        local ctrl=self:Add("DBinder")
        UI.StyleButton(ctrl,ctrl:GetText())
        local setText=ctrl.SetText
        ctrl.SetText=function(p,text) setText(p,language.GetPhrase(tostring(text or ""))) end
        ctrl:Dock(FILL)
        self.PPBinder=ctrl
        self.IsEditing=function() return ctrl.Trapping end
        local syncing=false
        self.SetValue=function(_,value)
            syncing=true ctrl:SetValue(tonumber(value) or 0) syncing=false
        end
        ctrl.OnChange=function(_,value) if not syncing then self:ValueChanged(value) end end
    end
    derma.DefineControl("DProperty_EditKey","",binder,"DProperty_Generic")
    local panel={}
    AccessorFunc(panel,"m_PredEnt","PredEnt")
    AccessorFunc(panel,"m_SpawnName","SpawnName")
    function panel:Init()
        UI.Style(self)
        self:SetSize(S(100),S(100)) self:SetText("") self:SetDoubleClickingEnabled(false)
    end
    function panel:SetClassName(name,slot)
        self.PPLabel=tostring(name or "") self:SetSpawnName(slot) self:SetTooltip(self.PPLabel) self:InvalidateLayout()
    end
    function panel:PerformLayout(w)
        self.PPLines,self.PPLineH=UI.Wrap(self.PPLabel or "","micro",math.max(S(20),w-S(12)))
        self:SetTall(math.max(S(80),#self.PPLines*self.PPLineH+S(54)))
    end
    function panel:SetIcon(icon) self.PPIcon=icon end
    function panel:Think() if self.PPValid and not self.PPValid() then self:Remove() end end
    function panel:DoClick() if self.PPDrop then self.PPDrop() end end
    function panel:OpenMenu() if self.PPContext then self.PPContext() end end
    function panel:DoRightClick() self:OpenMenu() end
    function panel:Paint(w,h)
        UI.Surface(0,0,w,h,self.Depressed and "raised" or self:IsHovered() and "hover" or "surface")
        if not self.PPLines then self:PerformLayout(w) end
        local lines,lh=self.PPLines,self.PPLineH
        local labelHeight=#lines*lh
        local size=math.max(S(14),math.min(S(32),h-labelHeight-S(18)))
        UI.DrawIcon(self.PPIcon or "equipment",(w-size)/2,S(8),size)
        for i,line in ipairs(lines) do UI.Text(line,"micro",w/2,h-labelHeight-S(6)+(i-1)*lh,"secondary",TEXT_ALIGN_CENTER) end
        return true
    end
    derma.DefineControl("DPredEnt","Équipement PP",panel,"DButton")
end

local H = UI.HUD
local pump = Material("pp_ui/icons/pack/delapouite_gas-pump.png", "smooth mips")
local shades = UI.Themes.instruments
local full = Color(101, 245, 174)
local amber = Color(255, 183, 54)
local danger = Color(255, 99, 86)
local empty = Color(88, 112, 132, 220)
local reserve = Color(189, 79, 78, 201)
local labels = {}
for i = 0, 100 do labels[i] = i .. " %" end
local packRect = {}

local function icon(x, y, size, charge, tint, waiting)
    if pump:IsError() then return end
    surface.SetMaterial(pump)
    surface.SetDrawColor(shades.shadow)
    local offset = math.max(1, S(1.5))
    surface.DrawTexturedRect(x-offset, y, size, size)
    surface.DrawTexturedRect(x+offset, y, size, size)
    surface.DrawTexturedRect(x, y-offset, size, size)
    surface.DrawTexturedRect(x, y+offset, size, size)
    surface.SetDrawColor(waiting and reserve or empty)
    surface.DrawTexturedRect(x, y, size, size)
    if charge <= 0 then return end
    -- Recadrer la même texture sans la comprimer. Les marges transparentes de
    -- la pompe occupent environ 4 % de la hauteur à chaque extrémité.
    local cut = charge >= 1 and 0 or math.floor(size * (.96 - charge * .92))
    surface.SetDrawColor(tint)
    surface.DrawTexturedRectUV(x, y+cut, size, size-cut, 0, cut/size, 1, 1)
end

function H.Pack(data)
    local x, y = H.PackAnchor()
    local size, gap = S(47), S(10)
    local center = y + math.floor(size * .5)
    local charge = math.Clamp(data.fraction or 0, 0, 1)
    local seconds = math.ceil(data.emergencyLeft or 0)
    local waiting = seconds > 0 and not data.braking
    local tint = (waiting or charge <= .15) and danger or charge <= .40 and amber or full
    local value = labels[charge >= 1 and 100 or math.floor(charge * 100 + .0001)]
    icon(x, y, size, charge, tint, waiting)
    local left = x + size + gap
    local width = H.Text(value, "medium", left, center, "text", TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, true)
    left = left + (width or UI.Measure(value, "medium"))
    local info
    if data.braking then info = "FREINAGE"
    elseif waiting then info = "RÉSERVE " .. seconds .. " s"
    elseif (data.exhausted or 0) > 0 then info = "RECHARGE " .. math.ceil(data.exhausted) .. " s" end
    if info then
        H.Fill(left + gap, y + S(14), math.max(1, S(1)), size - S(28), "text", 210)
        left = left + gap * 2
        local caption = H.Text(info, "medium", left, center, waiting and danger or amber, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, true)
        left = left + (caption or UI.Measure(info, "medium"))
    end
    packRect.x, packRect.y, packRect.w, packRect.h = x, y, left-x, size
    packRect.frame = FrameNumber()
    H.rects.propulsion = packRect
end

