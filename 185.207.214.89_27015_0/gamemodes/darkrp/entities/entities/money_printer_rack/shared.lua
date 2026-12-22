-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/money_printer_rack/shared.lua
ENT.Type 			= 'anim'
ENT.Base 			= 'base_rp'
ENT.PrintName 		= 'Money Printer Rack'
ENT.Author 			= 'aStonedPenguin'
ENT.Spawnable 		= false
ENT.PressKeyText	= 'Чтобы вытащить принтер'


function ENT:SetupDataTables()
	self:NetworkVar('Int', 1, 'Printers')
end
