-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/vgui/cl_card.lua
local MARGIN
local ICON_WIDTH
local ICON_HEIGHT

local MAT_HIDDEN = WebMaterial('donate/cards/hidden_gmodrp.png', 'smooth')

local MAT_CARDS = {
  rare = WebMaterial('donate/cards/card_rare.png', 'smooth'),
  epic = WebMaterial('donate/cards/card_epic.png', 'smooth'),
  legendary = WebMaterial('donate/cards/card_legendary.png', 'smooth')
}

local PANEL = {}

function PANEL:Init()
  MARGIN = Cards.Scale(8)
  ICON_WIDTH = Cards.Scale(184)
  ICON_HEIGHT = Cards.Scale(120)

  self:SetText('')
end

function PANEL:SetItem(id)
  do
    local model = self.PnlModel
    if IsValid(model) then
      model:Remove()
    end

    local icon = self.PnlIcon
    if IsValid(icon) then
      icon:Remove()
    end
  end

  if id == nil then
    self.Stored = nil
    self.Name = nil
    self.Rarity = nil

    return
  end

  local stored = Cards.Stored[id]
  self.Stored = stored

  local name = stored:GetName()
  self.Name = name

  local rarity = stored:GetRarity()
  self.Rarity = rarity

  local model = stored:GetModel()
  local icon = stored:GetIcon()

  if model ~= nil then
    self:AddModel(model)
  elseif icon ~= nil then
    self:AddIcon(icon)
  end
end

function PANEL:AddModel(model)
  local pan = self:Add('donate.model')
  pan:SetModel(model)
  pan:SetSize(ICON_WIDTH, ICON_WIDTH)
  pan:SetMouseInputEnabled(false)
  pan.LayoutEntity = function() end

  self.PnlModel = pan
end

function PANEL:AddIcon(icon)
  local pan = self:Add('EditablePanel')
  pan:SetSize(ICON_WIDTH, ICON_HEIGHT)
  pan:SetMouseInputEnabled(false)

  pan.Paint = function(_, w, h)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(icon)
    surface.DrawTexturedRect(0, 0, w, h)
  end

  self.PnlIcon = pan
end

function PANEL:PerformLayout(w, h)
  local model = self.PnlModel
  if IsValid(model) then
    model:SetPos((w / 2) - (ICON_WIDTH / 2), (h / 2) - (ICON_HEIGHT / 2))
  end

  local icon = self.PnlIcon
  if IsValid(icon) then
    icon:SetPos((w / 2) - (ICON_WIDTH / 2), (h / 2) - (ICON_HEIGHT / 2))
  end
end

function PANEL:PaintCard(w, h)
  local rarity = self.Rarity
  local card = (rarity == nil) and MAT_HIDDEN or MAT_CARDS[rarity]

  surface.SetDrawColor(color_white)
  surface.SetMaterial(card)
  surface.DrawTexturedRect(0, 0, w, h)

  local name = self.Name
  if name ~= nil then
    local wrap = string.Wrap('donate.bold.20', name, w - (MARGIN * 2))
    local y = h - (ICON_HEIGHT / 2) - MARGIN
    for _, txt in ipairs(wrap) do
      local _, th = draw.SimpleText(txt, 'donate.bold.20', w / 2, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      y = y + th
    end
  end
end

function PANEL:Paint(w, h)
  local scale = self.AnimScale or 1

  if scale < 1 then
    local cx, cy = w / 2, h / 2
    local sx, sy = self:LocalToScreen(0, 0)

    local matrix = Matrix()
    matrix:Translate(Vector(sx + cx, sy + cy, 0))
    matrix:Scale(Vector(scale, scale, 1))
    matrix:Translate(Vector(-sx - cx, -sy - cy, 0))

    cam.PushModelMatrix(matrix, true)
    self:PaintCard(w, h)
    cam.PopModelMatrix()

    return
  end

  self:PaintCard(w, h)
end

function PANEL:StartAnim()
  self.AnimStartTime = SysTime()
  self.AnimDuration = 0.3
  self.Animating = true
  self.AnimDirection = -1

  local fr = self.Frame
  if IsValid(fr) then
    fr.Animating = true
  end

  self.Think = function()
    local elapsed = SysTime() - self.AnimStartTime
    local t = math.min(elapsed / self.AnimDuration, 1)

    if self.AnimDirection == -1 then
      self.AnimScale = Lerp(t, 1, 0)
    else
      self.AnimScale = Lerp(t, 0, 1)
    end

    self:InvalidateLayout(true)
    self:InvalidateParent()

    if t >= 1 then
      if self.AnimDirection == -1 then
        self.AnimDirection = 1
        self.AnimStartTime = SysTime()
      else
        self.Animating = false
        self.AnimScale = 1
        self.Think = nil

        timer.Simple(1, function()
          if IsValid(fr) then
            fr.Animating = false
          end
        end)

        self:CardFlipped()
      end
    end
  end
end

function PANEL:StopAnim()
  self.Animating = false
  self.AnimScale = 1
  self.Think = nil
  self:InvalidateParent()
end

function PANEL:CardFlipped()
  net.Start('Cards::PlayGame')
  net.WriteUInt(self.Index, 4)
  net.SendToServer()
end

function PANEL:DoClick()
  local cardAnim = self.Animating
  if cardAnim then
    return
  end

  local fr = self.Frame
  if not IsValid(fr) then
    return
  end

  local active = fr.GameActive
  if not active then
    return
  end

  local frameAnim = fr.Animating
  if frameAnim then
    return
  end

  local index = self.Index
  if Cards.CardsOpened[index] ~= nil then
    return
  end

  local clicked = Cards.CardsClicked or 0
  if clicked >= 2 then
    return
  end

  self:StartAnim()
  surface.PlaySound('donate/cards/flip.mp3')
  Cards.CardsClicked = clicked + 1
end

vgui.Register('Cards::Card', PANEL, 'DButton')

