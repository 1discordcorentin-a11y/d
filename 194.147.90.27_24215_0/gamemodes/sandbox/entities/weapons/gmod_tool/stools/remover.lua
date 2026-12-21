-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/remover.lua

TOOL.Category="Construction"
TOOL.Name="#tool.remover.name"

TOOL.Information={
{name="left"},
{name="right"},
{name="reload"}
}

local function DoRemoveEntity(ent)

if!IsValid(ent)||ent:IsPlayer()then return false end


 do return true end




















end




function TOOL:LeftClick(trace)

if DoRemoveEntity(trace.Entity)then





 return true

 end

 return false

end




function TOOL:RightClick(trace)

local entity=trace.Entity
 if!IsValid(entity)||entity:IsPlayer()then return false end


 do return true end

















end




function TOOL:Reload(trace)

if!IsValid(trace.Entity)||trace.Entity:IsPlayer()then return false end
 do return true end



end

function TOOL.BuildCPanel(CPanel)

CPanel:Help("#tool.remover.desc")

end
