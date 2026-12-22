-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_trades/shared.lua
ENT.Type      = 'anim'
ENT.Base      = 'base_anim'
ENT.PrintName = 'trade'
ENT.Author    = 'Boop'
ENT.Spawnable = false
ENT.Category  = 'RP'
ENT.PressKeyText = '[E] Open menu'

TRADE_CFG = TRADE_CFG or {}
TRADE_CFG.CRAFT_MIN = 150
TRADE_CFG.CRAFT_MAX = 100000

TRADE_CFG.FEE = 0.10

TRADE_CFG.RENT_COST = 10000

TRADE_CFG.EMPTY_TIMEOUT = 600

TRADE_CFG.DONATE_ALLOWED_CATEGORY = "Оружие"
