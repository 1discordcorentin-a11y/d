-- oink.industries
-- lua source: lua/autorun/client/case_alert.lua
CASE_HISTORY = CASE_HISTORY or {}

-- local id = CASE_HISTORY[#CASE_HISTORY].LootID
-- local name = CASE_HISTORY[#CASE_HISTORY].LootCase

local allTaken = false

timer.Create('checkTaken.timer', 5, 0, function()
    if !IsValid(CASE_ALERT) then return end 
    allTaken = mb.taken( LocalPlayer() )
    local x, y = CASE_ALERT:GetPos()
    if allTaken == true then 
        CASE_ALERT:SetPos(x, hh(62))
    else 
        CASE_ALERT:SetPos(x, hh(210))
    end
end)

local function GetCaseByName(sCaseName)
    for _, tCaseData in ipairs(mCases.Cases.Stored) do
    if tCaseData:GetName() == sCaseName then
      return tCaseData
    end
  end

  return nil
end

local function GetItemByID(id)
    for k, v in pairs(mCases.Items.Stored) do 
        if k == id then return v end
    end
    return nil
end 

local function CreateFont(name, font_name, size, weight)
    surface.CreateFont('donate.'..font_name..'.'..size, {
        size = hh(size),
        font = name,
        size = size,
        weight = weight,
        antialias = true,
        extended = true
    })
end  
CreateFont('Actay Wide Bd', 'bold', 14, 400)

-- PrintTable(GetItemByID(id))

net.Receive('mCases_SyncLastLoot', function()
    local iBytes = net.ReadUInt(32)
    local sCompressed = net.ReadData(iBytes)
    local sDecompressed = util.Decompress(sCompressed)

    tLastLoot = util.JSONToTable(sDecompressed)
    CASE_HISTORY = tLastLoot

    local last_case = CASE_HISTORY[#CASE_HISTORY]
    if last_case == nil then return end
    local data = GetItemByID(last_case.LootID)
    local activator = last_case.Activator
    local case = last_case.LootCase
    data.Activator = activator
    PrintTable(data)
    if data.Rarity > 3 and case ~= "Ежедневный" then 
        CASE_ALERT:ShowCard(data)
        surface.PlaySound("mcases/uvedomlenie14.mp3")
    end
    
    --print(1)
    --[[sound.PlayFile('mcases/uvedomlenie14.mp3', 'noplay', function( station, errCode, errStr )
        if ( IsValid( station ) ) then
            station:Play()
        else
            print('cant play')
        end
    end)]]
end)

local a = {}

local mats = {
    back = WebMaterial('mcases/alert.png', 'smooth')
}

function a:Init()
    self:SetSize(ww(326), hh(1080))
    self:SetPos(ww(797), 0)

    -- self:ShowCard(GetItemByID(CASE_HISTORY[#CASE_HISTORY].LootID))

    -- timer.Simple(3, function()
    --     self:ShowCard(GetItemByID(CASE_HISTORY[#CASE_HISTORY].LootID))
    -- end)

    self.output = 0
end
local DEFAULT_ICON = Material("icon16/gun.png", "smooth")
function a:ShowCard(data)
    local clr = mCases.Rarity.Stored[data.Rarity].Color
    
    local item = self:Add('Panel')
    item:Dock(TOP)
    item:SetSize(ww(326), hh(177))
    item:SetTall(hh(177))
    --PrintTable(data)
    local icon = data.Icon and WebMaterial(data.Icon, 'smooth') or DEFAULT_ICON
    
    function item:Anim()
        local x, y = self:GetPos()
        local w, h = self:GetWide(), self:GetTall()
        self:Dock(0)
        self:SetSize(w, h)
        self:SetPos(x, y - hh(600))
        self:MoveTo(0, self:GetParent().output, 1, 0, 1, function()
            self:SetTall(hh(177))
            self:GetParent().output = self:GetParent().output + hh(177)
            timer.Simple(10, function()
                self:CloseAnim()
                self:GetParent().output = self:GetParent().output - hh(177)
            end)
        end)
    end

    function item:CloseAnim()
        self:Dock(0)
        self:MoveTo(0, -hh(500), 1, 0, 1, function()
            self:Remove()
        end)
    end
    item:InvalidateLayout(true)
    item:Anim()


    function item:Paint(w, h)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(mats.back)
        surface.DrawTexturedRect(0, 0, w, h)

        paint.startPanel(self)
            local x = ww(75)
            paint.circles.drawCircle(w/2, hh(35), x, x, {clr:WithAlpha(0.4), color_black:WithAlpha(0)})
        paint.endPanel()

        surface.SetMaterial(icon)
        local w1, h1 = ww(122), hh(81)
        surface.DrawTexturedRect(w/2-w1/2, 0, w1, h1)

 
        local x = draw.SimpleText( (data.Activator ~= nil and data.Activator or 'кто-то')..' выиграл из кейса', 'donate.bold.14', w/2, hh(94), color_white:WithAlpha(0), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        x = w/2 - x/2
        x = x + ww(4) + draw.SimpleTextOutlined((data.Activator ~= nil and data.Activator or 'кто-то'), 'donate.bold.14', x, hh(94), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
        draw.SimpleTextOutlined('выиграл из кейса', 'donate.bold.14', x, hh(94), color_white:WithAlpha(0.5), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
        draw.SimpleTextOutlined(data.Name, 'donate.bold.24', w/2, hh(118), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    end
end

vgui.Register('case.alert', a, 'EditablePanel')
-- 
-- if IsValid(CASE_ALERT) then 
--     CASE_ALERT:Remove()
    
-- end

hook.Add('InitPostEntity', 'create.case_alert', function()
    CASE_ALERT = vgui.Create('case.alert')
end)
-- CASE_ALERT = vgui.Create('case.alert')
