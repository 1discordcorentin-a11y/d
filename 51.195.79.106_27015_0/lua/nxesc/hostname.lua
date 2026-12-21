-- oink.industries
-- lua source: lua/nxesc/hostname.lua
local PANEL = {}

surface.CreateFont("NxEsc-Title", {
	font = "Roboto",
	extended = true,
	size = yscale(46),
	weight = 300,
	antialias = true,
})

local white = Color(200, 200, 200, 200)

function PANEL:Init()
	self:SetContentAlignment(4)
	self:SetFont("NxEsc-Title")
	self:SetText(GetHostName())
	--self:SizeToContents()
	self:SetColor(white)
end

function PANEL:Think()
	self:SetText(GetHostName())
	--self:SizeToContents()
end

derma.DefineControl("NxEscHostname", "", PANEL, "DLabel")
