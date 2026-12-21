-- oink.industries
-- lua source: addons/proper_clipping/lua/weapons/gmod_tool/stools/proper_clipping_physicize.lua
TOOL.Category="Construction"
TOOL.Name="#Tool.proper_clipping_physicize.name"

do
 language.Add("Tool.proper_clipping_physicize.name","Proper Clipping Physicize")
language.Add("Tool.proper_clipping_physicize.desc","Convert non-physics clips to physics")

language.Add("Tool.proper_clipping_physicize.left","Convert")

TOOL.Information={
{stage=0,name="left"}
}
end

function TOOL:LeftClick(tr)
local ent=tr.Entity
 if!ent.Clipped then return end
 do return true end











































end
