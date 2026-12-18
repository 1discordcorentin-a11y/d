-- oink.industries
-- lua source: addons/methsystem/lua/entities/eml_buyer_text/cl_init.lua
include("shared.lua");

surface.CreateFont("methFontAddicted", {
	font = "Arial",
	size = 35,
	weight = 600,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
});

function ENT:Initialize()	

end;

function ENT:Draw()
	local npc = self:GetParent()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(IsValid(npc) and npc or self, EML_Meth_Salesman_Name) end
end

-- maxAmount = 60
-- amount = x


