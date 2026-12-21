-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/ghostentity.lua





function ToolObj:MakeGhostEntity(model,pos,angle)

util.PrecacheModel(model)




if CLIENT&&game.SinglePlayer()then return end




 if!IsFirstTimePredicted()then return end


 self:ReleaseGhostEntity()


if!util.IsValidProp(model)then return end

 do
 self.GhostEntity=ents.CreateClientProp(model)


end


 if!IsValid(self.GhostEntity)then
 self.GhostEntity=nil
 return
 end

 self.GhostEntity:SetModel(model)
self.GhostEntity:SetPos(pos)
self.GhostEntity:SetAngles(angle)
self.GhostEntity:Spawn()


self.GhostEntity:PhysicsDestroy()



self.GhostEntity:SetMoveType(MOVETYPE_NONE)
self.GhostEntity:SetNotSolid(true)
self.GhostEntity:SetRenderMode(RENDERMODE_TRANSCOLOR)
self.GhostEntity:SetColor(Color(255,255,255,150))


self.GhostEntity.DoNotDuplicate=true


 self.GhostEntity.IsToolGhost=true

end





function ToolObj:StartGhostEntity(ent)




if CLIENT&&game.SinglePlayer()then return end

 self:MakeGhostEntity(ent:GetModel(),ent:GetPos(),ent:GetAngles())

end




function ToolObj:ReleaseGhostEntity()

if self.GhostEntity then
 if!IsValid(self.GhostEntity)then self.GhostEntity=nil return end
 self.GhostEntity:Remove()
self.GhostEntity=nil
 end


 if self.GhostEntities then

 for k,v in pairs(self.GhostEntities)do
 if IsValid(v)then v:Remove()end
 self.GhostEntities[ k]=nil
 end

 self.GhostEntities=nil
 end


 if self.GhostOffset then

 for k,v in pairs(self.GhostOffset)do
 self.GhostOffset[ k]=nil
 end

 end

end




function ToolObj:UpdateGhostEntity()

if self.GhostEntity==nil then return end
 if!IsValid(self.GhostEntity)then self.GhostEntity=nil return end

 local trace=self:GetOwner():GetEyeTrace()
if!trace.Hit then return end

 local Ang1,Ang2=self:GetNormal(1):Angle(),(trace.HitNormal*-1):Angle()
local TargetAngle=self:GetEnt(1):AlignAngles(Ang1,Ang2)

self.GhostEntity:SetPos(self:GetEnt(1):GetPos())
self.GhostEntity:SetAngles(TargetAngle)

local TranslatedPos=self.GhostEntity:LocalToWorld(self:GetLocalPos(1))
local TargetPos=trace.HitPos+(self:GetEnt(1):GetPos()- TranslatedPos)+trace.HitNormal

 self.GhostEntity:SetPos(TargetPos)

end
