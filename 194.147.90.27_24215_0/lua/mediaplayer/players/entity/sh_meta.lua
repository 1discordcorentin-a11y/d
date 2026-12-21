-- oink.industries
-- lua source: lua/mediaplayer/players/entity/sh_meta.lua




















local EntityMeta=FindMetaTable("Entity")
if!EntityMeta then return end

function EntityMeta:GetMediaPlayer()
return self._mp
end







function EntityMeta:InstallMediaPlayer(mp,mpId)
if!istable(mp)then
 local mpType=isstring(mp)&&mp||"entity"

if!MediaPlayer.IsValidType(mpType)then
 ErrorNoHalt("ERROR: Attempted to install invalid mediaplayer type onto an entity!\n")
ErrorNoHalt("ENTITY: ".. tostring(self).. "\n")
ErrorNoHalt("TYPE: ".. tostring(mpType).. "\n")
mpType="entity"
end

 local mpId=mpId||"Entity".. self:EntIndex()
mp=MediaPlayer.Create(mpId,mpType)
end

 self._mp=mp
 self._mp:SetEntity(self)

local creator=self.GetCreator&&self:GetCreator()
if IsValid(creator)then
 self._mp:SetOwner(creator)
end

 if isfunction(self.SetupMediaPlayer)then
 self:SetupMediaPlayer(mp)
end

 return mp
end

local DefaultConfig={
offset=Vector(0,0,0),
angle=Angle(0,90,90),

width=64,
height=64*9/ 16
}

function EntityMeta:GetMediaPlayerPosition()
local cfg=self.PlayerConfig||DefaultConfig

 local w=(cfg.width||DefaultConfig.width)
local h=(cfg.height||DefaultConfig.height)
local angles=(cfg.angle||DefaultConfig.angle)

local pos,ang

 if cfg.attachment then
 local idx=self:LookupAttachment(cfg.attachment)
if!idx||idx==0 then
 local err=string.format("MediaPlayer:Entity.Draw: Invalid attachment '%s'\n",cfg.attachment)
Error(err)
end


 local attach=self:GetAttachment(idx)
pos=attach.pos
 ang=attach.ang
 else

 pos=(CLIENT&&self:GetRenderOrigin())||self:GetPos()
end


 if cfg.offset then
 pos=pos+
self:GetForward()*cfg.offset.x+
self:GetRight()*cfg.offset.y+
self:GetUp()*cfg.offset.z
 end


 ang=ang||((CLIENT&&self:GetRenderAngles())||self:GetAngles())

ang:RotateAroundAxis(ang:Right(),angles.p)
ang:RotateAroundAxis(ang:Up(),angles.y)
ang:RotateAroundAxis(ang:Forward(),angles.r)

return w,h,pos,ang
end
