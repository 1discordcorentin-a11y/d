-- oink.industries
-- lua source: addons/swep_scuroin/lua/weapons/gmod_tool/stools/pos.lua
TOOL.AddToMenu = true
TOOL.LeftClickAutomatic = false
TOOL.Name = '#tool.pos.name'
TOOL.Category = 'Unite'

if CLIENT then
	TOOL.Information = {
		{name = "left"},
		{name = "right"}}
	language.Add('tool.pos.name', 'Позиция')
	language.Add('tool.pos.left', 'Позиция под курсором')
	language.Add('tool.pos.right', 'Позиция локального игрока')

	function TOOL.BuildCPanel(pnl)
		pnl:AddControl('label', {text = 'Волшебный инструмент для получения координат.'})
	end
end

function TOOL:LeftClick(tr)
	if SERVER or not IsFirstTimePredicted() then return end
	local pos = tr.HitPos
	self.Owner:ChatPrint(string.format('Vector(%d, %d, %d)', pos.x, pos.y, pos.z), 1)
	return true
end

function TOOL:RightClick(tr)
	if SERVER or not IsFirstTimePredicted() then return end
	local pos = self.Owner:GetPos()
	self.Owner:ChatPrint(string.format('Vector(%d, %d, %d)', pos.x, pos.y, pos.z), 1)
	return true
end

AddCSLuaFile()
