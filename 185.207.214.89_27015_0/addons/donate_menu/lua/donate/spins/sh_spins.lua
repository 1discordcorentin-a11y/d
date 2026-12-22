-- oink.industries
-- lua source: addons/donate_menu/lua/donate/spins/sh_spins.lua
donate.Spins = donate.Spins or {}
donate.Spins.Stored = donate.Spins.Stored or {}

local ITEM = {}
ITEM.__index = ITEM

function donate.Spins:NewItem( id )
  id = string.lower( id )

  local t = {
    Id = id,
    Name = 'Unknown',
    Source = 'IGS'
  }

  setmetatable( t, ITEM )
  self.Stored[id] = t

  return t
end

function ITEM:SetName( name )
  self.Name = name

  return self
end

function ITEM:SetSource( source, value )
  self.Source = source
  self.Value = value

  return self
end

function ITEM:SetModel( model )
  self.Model = model

  return self
end

function ITEM:SetIcon( icon )
  self.Icon = icon

  return self
end

function ITEM:GetID()
  return self.Id
end

function ITEM:GetName()
  return self.Name
end

function ITEM:GetModel()
  return self.Model
end

function ITEM:GetIcon()
  return self.Icon
end

function ITEM:GetSource()
  return self.Source
end

function ITEM:GetValue()
  return self.Value
end
