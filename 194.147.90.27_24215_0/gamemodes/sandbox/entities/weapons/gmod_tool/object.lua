-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/object.lua

function ToolObj:UpdateData()

self:SetStage(self:NumObjects())

end

function ToolObj:SetStage(i)





end

function ToolObj:GetStage()
return self:GetWeapon():GetNWInt("Stage",0)
end

function ToolObj:SetOperation(i)





end

function ToolObj:GetOperation()
return self:GetWeapon():GetNWInt("Op",0)
end



function ToolObj:ClearObjects()

self:ReleaseGhostEntity()
self.Objects={}
self:SetStage(0)
self:SetOperation(0)

end






function ToolObj:GetEnt(i)

if!self.Objects[i]then return NULL end

 return self.Objects[i].Ent
end







function ToolObj:GetPos(i)

if self.Objects[i].Ent:EntIndex()==0 then
 return self.Objects[i].Pos
 else
 if IsValid(self.Objects[i].Phys)then
 return self.Objects[i].Phys:LocalToWorld(self.Objects[i].Pos)
else
 return self.Objects[i].Ent:LocalToWorld(self.Objects[i].Pos)
end
 end

end


function ToolObj:GetLocalPos(i)
return self.Objects[i].Pos
end


function ToolObj:GetBone(i)
return self.Objects[i].Bone
end

function ToolObj:GetNormal(i)
if self.Objects[i].Ent:EntIndex()==0 then
 return self.Objects[i].Normal
 else
 local norm
 if IsValid(self.Objects[i].Phys)then
 norm=self.Objects[i].Phys:LocalToWorld(self.Objects[i].Normal)
else
 norm=self.Objects[i].Ent:LocalToWorld(self.Objects[i].Normal)
end

 return norm - self:GetPos(i)
end
end


function ToolObj:GetPhys(i)

if self.Objects[i].Phys==nil then
 return self:GetEnt(i):GetPhysicsObject()
end

 return self.Objects[i].Phys
end



function ToolObj:SetObject(i,ent,pos,phys,bone,norm)

self.Objects[i]={}
self.Objects[i].Ent=ent
 self.Objects[i].Phys=phys
 self.Objects[i].Bone=bone
 self.Objects[i].Normal=norm


 if ent:EntIndex()==0 then

 self.Objects[i].Phys=nil
 self.Objects[i].Pos=pos

 else

 norm=norm+pos


 if IsValid(phys)then
 self.Objects[i].Normal=self.Objects[i].Phys:WorldToLocal(norm)
self.Objects[i].Pos=self.Objects[i].Phys:WorldToLocal(pos)
else
 self.Objects[i].Normal=self.Objects[i].Ent:WorldToLocal(norm)
self.Objects[i].Pos=self.Objects[i].Ent:WorldToLocal(pos)
end

 end



end



function ToolObj:NumObjects()

do

 return self:GetStage()

end



end



function ToolObj:GetHelpText()

return "#tool.".. GetConVarString("gmod_toolmode").. ".".. self:GetStage()

end
