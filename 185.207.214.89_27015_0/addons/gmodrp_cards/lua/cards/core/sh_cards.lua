-- oink.industries
-- lua source: addons/gmodrp_cards/lua/cards/core/sh_cards.lua
Cards.Stored = Cards.Stored or {}
Cards.SortedByRarity = Cards.SortedByRarity or {}

local CARD = {}
CARD.__index = CARD

function Cards:NewCard( id )
  id = string.lower( id )

  local t = {
    Id = id,
    Name = 'Unknown',
    Source = 'IGS',
    Rarity = 'rare'
  }

  setmetatable( t, CARD )
  self.Stored[id] = t

  return t
end

function CARD:SetName( name )
  self.Name = name

  return self
end

function CARD:SetSource( source, value )
  self.Source = source
  self.Value = value

  return self
end

function CARD:SetModel( model )
  self.Model = model

  return self
end

function CARD:SetIcon( icon )
  self.Icon = icon

  return self
end

function CARD:SetRarity( rarity )
  self.Rarity = rarity

  Cards.SortedByRarity[rarity] = Cards.SortedByRarity[rarity] or {}
  Cards.SortedByRarity[rarity][self:GetID()] = self

  return self
end

function CARD:GetID()
  return self.Id
end

function CARD:GetName()
  return self.Name
end

function CARD:GetModel()
  return self.Model
end

function CARD:GetIcon()
  return self.Icon
end

function CARD:GetSource()
  return self.Source
end

function CARD:GetValue()
  return self.Value
end

function CARD:GetRarity()
  return self.Rarity
end
