-- oink.industries
-- lua source: addons/jumpgame/lua/entities/ent_jumpgame/shared.lua
ENT.Type="anim"
ENT.Base="base_gmodentity"

ENT.PrintName="JumpGame"
ENT.Author="Nak"
ENT.Contact="Через Steam"
ENT.Information="Мини-игра"
ENT.Instructions="Эмм .. прыгать?"
ENT.Category="#spawnmenu.category.fun_games"

ENT.Editable=true
ENT.Spawnable=true
ENT.AdminOnly=false
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT

function ENT:SpawnFunction(ply,tr,ClassName)
if IsValid(ply)&&type(ply)=="Player"then
 if IsValid(ply.MyJGGame)then
 net.Start("NaksJumpGame")
net.WriteString("SpawnMessage")
net.WriteString("Максимум 1 платформа на игрока.")
net.Send(ply)
return
 end
 end

 if!tr.Hit then return end

 local SpawnPos=tr.HitPos

 local ent=ents.Create(ClassName)
ent:SetPos(SpawnPos)
ent:Spawn()
ent.Player=nil
 ply.MyJGGame=ent
 return ent

end
