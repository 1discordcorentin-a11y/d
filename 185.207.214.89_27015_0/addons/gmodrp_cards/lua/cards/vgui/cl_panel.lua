-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/vgui/cl_panel.lua
local MARGIN
local PADDING
local RARITIES_SIZE
local LUCKS_SIZE
local RARITY_SIZE
local BUY_BOTTOM_SIZE
local BUY_BUTTON_SIZE
local LUCK_SIZE
local LUCK_ADD_SIZE
local CARD_WIDTH
local CARD_HEIGHT
local DISCOUNT_WIDTH
local DISCOUNT_HEIGHT

local COLOR_DISCOUNT = Color(235, 75, 75)
local COLOR_PRICE = Color(234, 193, 89)
local COLOR_TEXT = Color(65, 54, 25)
local COLOR_LUCK = Color(24, 24, 24)

local MAT_SELECTED = WebMaterial('donate/cards/selected.png', 'smooth')
local MAT_BORDER = WebMaterial('donate/border.png', 'smooth')
local MAT_CLOVER = WebMaterial('donate/cards/luck.png', 'smooth')

local MAT_SELECT_RARITY = {
  rare = WebMaterial('donate/cards/sel_rare.png', 'smooth'),
  epic = WebMaterial('donate/cards/sel_epic.png', 'smooth'),
  legendary = WebMaterial('donate/cards/sel_legendary.png', 'smooth')
}

local TEXT_SELECT_RARITY = {
  rare = 'обычные',
  epic = 'эпические',
  legendary = 'легендарные'
}

local TEXT_SELECT_INFO = {
  rare = {
    { color_white, 'может выпасть ' },
    { Color(208, 99, 221), ' эпическое' }
  },
  epic = {
    { color_white, 'может выпасть ' },
    { Color(234, 193, 89), ' легендарное' }
  },
  legendary = {
    { color_white, '80% легендарных карт' }
  }
}

local COLOR_SELECT_RARITY = {
  rare = Color(126, 147, 255),
  epic = Color(208, 99, 221),
  legendary = Color(234, 193, 89)
}

net.Receive('Cards::PlayGame', function()
  local fr = Cards.Frame
  if not IsValid(fr) then
    return
  end

  local gameActive = net.ReadBool()
  local gameRarity = net.ReadString()
  local gameOpened = net.ReadTable()
  local gameLuck = net.ReadUInt(2)

  local cards = fr.Cards
  for _, card in ipairs(cards) do
    card:SetItem(nil)
  end

  if gameActive then
    Cards.GameActive = true
    Cards.CardsOpened = gameOpened
    Cards.GameCards = gameRarity
    Cards.GameLuck = gameLuck
    Cards.CardsClicked = table.Count(gameOpened)

    for i, card in pairs(gameOpened) do
      cards[i]:SetItem(card.Id)
    end
  else
    Cards.GameActive = nil
    Cards.CardsOpened = nil
    Cards.GameCards = nil
    Cards.GameLuck = nil
    Cards.CardsClicked = 0
  end

  fr.PreviewEnabled = false
  fr.GameActive = gameActive or false
  fr.CardsOpened = gameOpened or {}
  fr.CardsSelected = gameRarity or 'rare'
  fr.LuckSelected = gameLuck or 1
end)

local PANEL = {}

PANEL.Cards = {}
PANEL.TotalCards = 10
PANEL.CardsPerRow = 5

PANEL.PreviewEnabled = false
PANEL.GameActive = Cards.GameActive or false
PANEL.CardsOpened = Cards.CardsOpened or {}
PANEL.CardsSelected = Cards.GameCards or 'rare'
PANEL.LuckSelected = Cards.GameLuck or 1

function PANEL:Init()
  MARGIN = Cards.Scale(20)
  PADDING = Cards.Scale(10)
  RARITIES_SIZE = Cards.Scale(400)
  LUCKS_SIZE = Cards.Scale(84)
  RARITY_SIZE = Cards.Scale(128)
  BUY_BOTTOM_SIZE = Cards.Scale(84)
  BUY_BUTTON_SIZE = Cards.Scale(200)
  LUCK_SIZE = Cards.Scale(195)
  LUCK_ADD_SIZE = Cards.Scale(55)
  CARD_WIDTH = Cards.Scale(245)
  CARD_HEIGHT = Cards.Scale(345)
  DISCOUNT_WIDTH = Cards.Scale(50)
  DISCOUNT_HEIGHT = Cards.Scale(21)

  self:Dock(FILL)
  self:DockMargin(ww(82), hh(50), ww(82), hh(46))

  self:AddRaritiesPanel()
  self:AddLucksPanel()
  self:AddCardsPanel()

  Cards.Frame = self
end

function PANEL:AddCardsPanel()
  local pan
  do
    pan = self:Add('EditablePanel')
    pan:Dock(FILL)
  end

  for i = 1, self.TotalCards do
    local row = math.floor((i - 1) / self.CardsPerRow)
    local col = (i - 1) % self.CardsPerRow

    local card = pan:Add('Cards::Card')
    card:SetSize(CARD_WIDTH, CARD_HEIGHT)
    card:SetPos(col * (CARD_WIDTH + MARGIN), row * (CARD_HEIGHT + MARGIN))
    card.Frame = self
    card.Index = i

    local opened = self.CardsOpened[i]
    if opened ~= nil then
      card:SetItem(opened.Id)
    end

    self.Cards[i] = card
  end
end

function PANEL:AddRaritiesPanel()
  local pan
  do
    pan = self:Add('EditablePanel')
    pan:SetWide(RARITIES_SIZE)
    pan:Dock(RIGHT)
  end

  for rarity, price in SortedPairsByValue(Cards.Config.RarityPrice) do
    local btn = pan:Add('DButton')
    btn:SetText('')
    btn:SetTall(RARITY_SIZE)
    btn:Dock(TOP)
    btn:DockMargin(0, 0, 0, MARGIN)

    btn.DoClick = function()
      local active = self.GameActive
      if active then
        IGS.ShowNotify('Сейчас идет игра', 'Ошибка')
        return
      end

      self.CardsSelected = rarity
      self:RarityChanged(rarity)
    end

    btn.Paint = function(_, w, h)
      surface.SetDrawColor(color_white)
      surface.SetMaterial(MAT_SELECT_RARITY[rarity])
      surface.DrawTexturedRect(0, 0, w, h)

      local _, hh = draw.SimpleText(TEXT_SELECT_RARITY[rarity], 'donate.bold.36', MARGIN, MARGIN,
        COLOR_SELECT_RARITY[rarity], TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
      hh = hh + MARGIN

      local info = TEXT_SELECT_INFO[rarity]
      local x = MARGIN
      for _, part in ipairs(info) do
        local tw = draw.SimpleText(part[2], 'donate.bold.18', x, h - MARGIN, part[1], TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        x = x + tw
      end

      local tw = draw.SimpleText(string.format('карты %s ', price), 'donate.bold.20', MARGIN, h - (MARGIN * 2),
        color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
      draw.SimpleText('RUB', 'donate.bold.20', MARGIN + tw, h - (MARGIN * 2), ColorAlpha(color_white, 255 * 0.25),
        TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)

      if self.CardsSelected == rarity then
        surface.SetDrawColor(color_white)
        surface.SetMaterial(MAT_SELECTED)
        surface.DrawTexturedRect(w - (MARGIN * 2), h - (MARGIN * 2), MARGIN, MARGIN)
      end
    end
  end

  local bottom
  do
    bottom = pan:Add('EditablePanel')
    bottom:SetTall(BUY_BOTTOM_SIZE)
    bottom:Dock(BOTTOM)

    bottom.Paint = function(s, w, h)
      surface.SetDrawColor(color_white)
      surface.SetMaterial(MAT_BORDER)
      surface.DrawTexturedRect(0, 0, w, h)

      local x = MARGIN
      local y = (h / 2) - (DISCOUNT_HEIGHT / 2)
      draw.RoundedBox(512, x, y, DISCOUNT_WIDTH, DISCOUNT_HEIGHT, COLOR_DISCOUNT)

      paint.startPanel(s)
      surface.Mask(function()
        paint.roundedBoxes.roundedBox(DISCOUNT_HEIGHT / 2, x, y, DISCOUNT_WIDTH, DISCOUNT_HEIGHT,
          ColorAlpha(COLOR_DISCOUNT, 0))
      end, function()
        paint.circles.drawCircle(x + (DISCOUNT_WIDTH * 1.7), y, DISCOUNT_WIDTH, DISCOUNT_WIDTH,
          { color_white, ColorAlpha(color_white, 0) })
      end)
      paint.endPanel()

      draw.SimpleText('-90%', 'donate.bold.16', x + (DISCOUNT_WIDTH / 2), y + (DISCOUNT_HEIGHT / 2), color_white,
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

      local rarityPrice = Cards.Config.RarityPrice[self.CardsSelected] or 0
      local luckPrice = Cards.Config.LuckPrice[self.LuckSelected].Price or 0
      local totalPrice = rarityPrice + luckPrice

      x = x + DISCOUNT_WIDTH + MARGIN - PADDING
      x = x + draw.SimpleText(totalPrice, 'donate.bold.24', x, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      draw.SimpleText(' ₽', 'donate.bold.24', x, h / 2, COLOR_PRICE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
  end

  local buy
  do
    buy = bottom:Add('DButton')
    buy:SetText('')
    buy:SetWide(BUY_BUTTON_SIZE)
    buy:Dock(RIGHT)
    buy:DockMargin(0, PADDING, PADDING, PADDING)

    buy.DoClick = function()
      local active = self.GameActive
      if active then
        IGS.ShowNotify('Сейчас идет игра', 'Ошибка')
        return
      end

      local gamePrice = Cards.Config.RarityPrice[self.CardsSelected]
      if gamePrice == nil then
        return
      end

      local luckInfo = Cards.Config.LuckPrice[self.LuckSelected]
      if luckInfo == nil then
        return
      end

      local luckPrice = luckInfo.Price
      local totalPrice = gamePrice + luckPrice

      if LocalPlayer():IGSFunds() < totalPrice then
        IGS.ShowNotify('У вас недостаточно средств', 'Ошибка')
        return
      end

      IGS.BoolRequest('Покупка', 'Вы уверены что хотите купить игру в карточки?', function(bool)
        if not bool then
          return
        end

        net.Start('Cards::StartGame')
        net.WriteString(self.CardsSelected)
        net.WriteUInt(self.LuckSelected, 2)
        net.SendToServer()
      end)
    end

    buy.Paint = function(s, w, h)
      draw.RoundedBox(512, 0, 0, w, h, COLOR_PRICE)

      paint.startPanel(s)
      surface.Mask(function()
        paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, ColorAlpha(COLOR_PRICE, 0))
      end, function()
        paint.circles.drawCircle(w * 2.4, -h, w * 2, w * 2, { color_white, ColorAlpha(color_white, 0) })
      end)
      paint.endPanel()

      draw.SimpleText('Купить', 'donate.bold.24', w / 2, h / 2, COLOR_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
  end
end

function PANEL:AddLucksPanel()
  local pan
  do
    pan = self:Add('EditablePanel')
    pan:SetTall(LUCKS_SIZE)
    pan:Dock(BOTTOM)
  end

  for id, info in ipairs(Cards.Config.LuckPrice) do
    local price = info.Price

    local btn = pan:Add('DButton')
    btn:SetText('')
    btn:SetWide(LUCK_SIZE + ((price > 0) and LUCK_ADD_SIZE or 0))
    btn:Dock(LEFT)
    btn:DockMargin(0, 0, MARGIN, 0)

    btn.DoClick = function()
      local active = self.GameActive
      if active then
        IGS.ShowNotify('Сейчас идет игра', 'Ошибка')
        return
      end

      self.LuckSelected = id
    end

    btn.Paint = function(s, w, h)
      local text = info.Text
      if price > 0 then
        text = text .. ' за ' .. price .. ' RUB'
      end

      if self.LuckSelected == id then
        draw.RoundedBox(512, 0, 0, w, h, COLOR_PRICE)

        paint.startPanel(s)
        surface.Mask(function()
          paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, ColorAlpha(COLOR_PRICE, 0))
        end, function()
          paint.circles.drawCircle(w * 2.4, -h, w * 2, w * 2, { color_white, ColorAlpha(color_white, 0) })
        end)
        paint.endPanel()

        surface.SetDrawColor(COLOR_TEXT)
        surface.SetMaterial(MAT_CLOVER)
        surface.DrawTexturedRect(MARGIN + PADDING, h / 2 - MARGIN / 2, MARGIN, MARGIN)

        draw.SimpleText(text, 'donate.bold.16', (MARGIN + PADDING) * 2, h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT,
          TEXT_ALIGN_CENTER)
      else
        draw.RoundedBox(512, 0, 0, w, h, ColorAlpha(color_white, 255 * 0.05))
        draw.RoundedBox(512, 1, 1, w - 2, h - 2, s:IsHovered() and ColorAlpha(color_white, 255 * 0.01) or COLOR_LUCK)

        surface.SetDrawColor(ColorAlpha(color_white, 200))
        surface.SetMaterial(MAT_CLOVER)
        surface.DrawTexturedRect(MARGIN + PADDING, h / 2 - MARGIN / 2, MARGIN, MARGIN)

        draw.SimpleText(text, 'donate.bold.16', (MARGIN + PADDING) * 2, h / 2, ColorAlpha(color_white, 200),
          TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
      end
    end
  end

  local preview
  do
    preview = pan:Add('DButton')
    preview:SetText('')
    preview:SetWide(LUCK_SIZE - (LUCK_ADD_SIZE / 2))
    preview:Dock(LEFT)
    preview:DockMargin(0, 0, MARGIN, 0)

    preview.DoClick = function()
      local active = self.GameActive
      if active then
        IGS.ShowNotify('Сейчас идет игра', 'Ошибка')
        return
      end

      local bool = not self.PreviewEnabled
      self.PreviewEnabled = bool

      if bool then
        local card = 0
        local items = {}

        for id in pairs(Cards.SortedByRarity[self.CardsSelected]) do
          card = card + 1
          items[card] = id

          if card >= self.TotalCards then
            break
          end
        end

        for i = #items, 2, -1 do
          local j = math.random(i)
          items[i], items[j] = items[j], items[i]
        end

        for i, item in ipairs(items) do
          self.Cards[i]:SetItem(item)
        end
      else
        for _, card in ipairs(self.Cards) do
          card:SetItem(nil)
        end
      end
    end

    preview.Paint = function(s, w, h)
      if self.PreviewEnabled then
        draw.RoundedBox(512, 0, 0, w, h, COLOR_PRICE)

        paint.startPanel(s)
        surface.Mask(function()
          paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, ColorAlpha(COLOR_PRICE, 0))
        end, function()
          paint.circles.drawCircle(w * 2.4, -h, w * 2, w * 2, { color_white, ColorAlpha(color_white, 0) })
        end)
        paint.endPanel()

        draw.SimpleText('предпросмотр', 'donate.bold.16', w / 2, h / 2, COLOR_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
      else
        draw.RoundedBox(512, 0, 0, w, h, ColorAlpha(color_white, 255 * 0.05))
        draw.RoundedBox(512, 1, 1, w - 2, h - 2, s:IsHovered() and ColorAlpha(color_white, 255 * 0.01) or COLOR_LUCK)
        draw.SimpleText('предпросмотр', 'donate.bold.16', w / 2, h / 2, ColorAlpha(color_white, 200), TEXT_ALIGN_CENTER,
          TEXT_ALIGN_CENTER)
      end
    end
  end

  local guide
  do
    guide = pan:Add('DButton')
    guide:SetText('')
    guide:SetWide(LUCK_SIZE - (LUCK_ADD_SIZE / 2))
    guide:Dock(LEFT)

    guide.DoClick = function()
      IGS.ShowNotify(
        'Всё очень просто!\n\nВам нужно выбрать две карточки по своему усмотрению.\n\nЕсли они будут одинаковыми - то выигрыш ваш, если нет - вы ничего не получите.',
        'Как играть в карточки?')
    end

    guide.Paint = function(s, w, h)
      draw.RoundedBox(512, 0, 0, w, h, ColorAlpha(color_white, 255 * 0.05))
      draw.RoundedBox(512, 1, 1, w - 2, h - 2, s:IsHovered() and ColorAlpha(color_white, 255 * 0.01) or COLOR_LUCK)
      draw.SimpleText('как играть', 'donate.bold.16', w / 2, h / 2, ColorAlpha(color_white, 200), TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER)
    end
  end
end

function PANEL:RarityChanged(rarity)
  local enabled = self.PreviewEnabled
  if not enabled then
    return
  end

  for _, card in ipairs(self.Cards) do
    card:SetItem(nil)
  end

  local card = 0
  local items = {}

  for id in pairs(Cards.SortedByRarity[rarity]) do
    card = card + 1
    items[card] = id

    if card >= self.TotalCards then
      break
    end
  end

  for i = #items, 2, -1 do
    local j = math.random(i)
    items[i], items[j] = items[j], items[i]
  end

  for i, item in ipairs(items) do
    self.Cards[i]:SetItem(item)
  end
end

vgui.Register('Cards::Panel', PANEL, 'EditablePanel')

