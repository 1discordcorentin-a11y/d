-- oink.industries
-- lua source: addons/primitive/lua/primitive/core/tool.lua






local preregister={}

preregister.smartweld=function(tool)
if tool.AllowedBaseClasses then
 tool.AllowedBaseClasses.primitive_base=true
 end
end

hook.Add("PreRegisterSWEP","Primitive_ToolRegister",function(swep,class)

if class=="gmod_tool"&&swep.Tool then
 local tools=swep.Tool

 for k,v in pairs(preregister)do
 if tools[k]then v(tools[k])end
 end
 end

end)



local toolblock={makespherical=true,advresizer=true,forge=true,poly=true,resizer=true,wire_clutch=true,wire_hydraulic=true}
local tooldetour={}
local antispam=SysTime()

hook.Add("CanTool","Primitive_ToolBlock",function(ply,tr,toolname,tool,button)

if toolblock[toolname]then
 local ent=tr.Entity

 if!ent||!ent.IsPrimitive||!IsValid(ent)then return end
 if!scripted_ents.IsBasedOn(ent:GetClass(),"primitive_base")then return end

 if CLIENT&&IsValid(ply)&&SysTime()- antispam>0.1 then
 antispam=SysTime()
chat.AddText(string.format("'%s' cannot be used on %s",toolname,ent))
end

 return false
 end

 if tooldetour[toolname]then
 local ent=tr.Entity

 if!ent||!ent.IsPrimitive||!IsValid(ent)then return end
 if!scripted_ents.IsBasedOn(ent:GetClass(),"primitive_base")then return end





 return tooldetour[toolname].func(tooldetour[toolname],ply,tr,tool,button)
end

end)










tooldetour.stacker_improved={buttons={},func=function(self,ply,tr,tool,button)
if self.buttons[button]then return self.buttons[button](self,ply,tr,tool)end
end}

tooldetour.stacker_improved.buttons[1]=function(self,ply,tr,tool,isRightClick)
if ply:KeyDown(IN_USE)||(tool:GetUseShiftKey()&&ply:KeyDown(IN_SPEED))then
 do return false end





 end

 do return true end



























































































































end

tooldetour.stacker_improved.buttons[2]=function(self,ply,tr,tool)
if ply:KeyDown(IN_USE)||(tool:GetUseShiftKey()&&ply:KeyDown(IN_SPEED))then
 do return false end







 end

 return self.buttons[1](self,ply,tr,tool,true)
end

tooldetour.stacker_improved.buttons[3]=function(self,ply,tr,tool)
do return false end












end



tooldetour.stacker={buttons={},func=function(self,ply,tr,tool,button)
if self.buttons[button]then return self.buttons[button](self,ply,tr,tool)end
end}

tooldetour.stacker.buttons[1]=function(self,ply,tr,tool,isRightClick)
do return true end



















































































end
