-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/weld_remover.lua
TOOL.Category = "Construction"
TOOL.Name = "Weld Remover"

if CLIENT then
	language.Add("tool.weld_remover.name", "Weld Remover")
	language.Add("tool.weld_remover.desc", "Твой союзник в борьбе с лагами.")
	language.Add("tool.weld_remover.0", "Левый клик убирает все велды, правый клик убирает вообще все соединения, перезарядка всё фризит.")
end

function TOOL:LeftClick(trace)
	local ent = trace.Entity

	if not ent:IsValid() or ent:IsPlayer() then return false end

	if CLIENT then return true end

	for _, Ent in pairs(constraint.GetAllConstrainedEntities(ent)) do
		constraint.RemoveConstraints(Ent, "Weld")
	end
	
	return true
end

function TOOL:RightClick(trace)
	local ent = trace.Entity

	if not ent:IsValid() or ent:IsPlayer() then return false end

	if CLIENT then return true end

	for _, Ent in pairs(constraint.GetAllConstrainedEntities(ent)) do
		constraint.RemoveAll(Ent)
	end
	
	return true
end

function TOOL:Reload(trace)
	local ent = trace.Entity

	if not ent:IsValid() or ent:IsPlayer() then return false end

	if CLIENT then return true end

	for _, Ent in pairs(constraint.GetAllConstrainedEntities(ent)) do
		Ent:GetPhysicsObject():EnableMotion(false)
	end
	
	return true
end

function TOOL.BuildCPanel( CPanel )
	CPanel:AddControl( "Header", { Description = "#tool.weld_remover.desc" } )
end
