-- oink.industries
-- lua source: lua/entities/instrument_drum/cl_init.lua
include("shared.lua")

ENT.AllowAdvancedMode = false

// For drawing purposes
// Override by adding MatWidth/MatHeight to key data
ENT.DefaultMatWidth = 32
ENT.DefaultMatHeight = 128
// Override by adding TextX/TextY to key data
ENT.DefaultTextX = 11
ENT.DefaultTextY = 100
ENT.DefaultTextColor = Color( 150, 150, 150, 150 )
ENT.DefaultTextColorActive = Color( 80, 80, 80, 150 )
ENT.DefaultTextInfoColor = Color( 46, 20, 6, 255 )

ENT.MaterialDir	= "gmod_tower/instruments/piano/piano_note_"

ENT.KeyMaterials = {
	["left"] = ENT.MaterialDir .. "left",
	["leftmid"] = ENT.MaterialDir .. "leftmid",
	["right"] = ENT.MaterialDir .. "right",
	["rightmid"] = ENT.MaterialDir .. "rightmid",
	["middle"] = ENT.MaterialDir .. "middle",
	["top"] = ENT.MaterialDir .. "top",
	["full"] = ENT.MaterialDir .. "full",
}

ENT.MainHUD = {
	Material = "yukitheater/instruments/drum/drum",
	X = ( ScrW() / 2 ) - ( 415 / 2 ),
	Y = ScrH() - 400,
	TextureWidth = 390,
	TextureHeight = 390,
	Width = 336,
	Height = 336,
}

ENT.BrowserHUD = {
	URL = "http://www.gmtower.org/apps/instruments/piano.php?",
	Show = false, // display the sheet music?
	X = ( ScrW() / 2 ),
	Y = ENT.MainHUD.Y - 190,
	Width = 450,
	Height = 250,
	AdvWidth = 600,
}

function ENT:CtrlMod()
	self:ToggleAdvancedMode()
end

function ENT:ShiftMod(state)
	self:ToggleShiftMode(state)
end
