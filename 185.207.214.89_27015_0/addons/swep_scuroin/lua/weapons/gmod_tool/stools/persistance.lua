-- oink.industries
-- lua source: addons/swep_scuroin/lua/weapons/gmod_tool/stools/persistance.lua
TOOL.AddToMenu = true
TOOL.LeftClickAutomatic = false
TOOL.Name = '#tool.persisance.name'
TOOL.Category = 'Unite'

if CLIENT then
	TOOL.Information = {
		{name = "left"},
		{name = "right"}}
	language.Add('tool.persisance.name', 'Постоянность')
	language.Add('tool.persisance.left', 'Сделать постоянным')
	language.Add('tool.persisance.right', 'Убрать постоянность')

	function TOOL.BuildCPanel(pnl)
		pnl:AddControl('label', {text = 'Волшебный инструмент для сохранения объектов на карте.'})
	end
end

function TOOL:LeftClick(tr)
	if CLIENT then return end
	local pl = self:GetOwner()
	if not pl:IsSuperAdmin() then return end
	local ent = tr.Entity
	if IsValid(ent) and not ent:CreatedByMap() then
		ent:SetPersistent(true)
		pl:SendNotify(tostring(ent) .. ' сделан постоянным', 2)
		return true
	end
end

function TOOL:RightClick(tr)
	if CLIENT then return end
	local pl = self:GetOwner()
	if not pl:IsSuperAdmin() then return end
	local ent = tr.Entity
	if IsValid(ent) and not ent:CreatedByMap() then
		ent:SetPersistent(false)
		pl:SendNotify(tostring(ent) .. ' более не постоянный', 1)
		return true
	end
end

AddCSLuaFile()
