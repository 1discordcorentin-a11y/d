-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/client/cl_deathnotice.lua
hook.Add("PostGamemodeLoaded","CustomDeathNotice_Init",function()
local hud_deathnotice_time=GetConVar("hud_deathnotice_time")
local cl_drawhud=GetConVar("cl_drawhud")
local cbdraw=classicbox.cbdraw
 local deaths={}

local function getDeathColor(teamid)
return teamid==-1&&Color(250,50,50)||teamid==-2&&Color(50,200,50)||team.GetColor(teamid)
end

 function GAMEMODE:AddDeathNotice(attacker,team1,inflictor,victim,team2,flags)
if#deaths>=5 then table.remove(deaths,1)end
 if inflictor=="suicide"then attacker=nil end

 table.insert(deaths,{
time=CurTime(),
left=attacker&&ec_markup.Parse(tostring(attacker),nil,true,getDeathColor(team1),"CustomDeathNotice","CustomDeathNotice_Shadow"),
right=ec_markup.Parse(tostring(victim),nil,true,getDeathColor(team2),"CustomDeathNotice","CustomDeathNotice_Shadow"),
icon=inflictor
})
end

 cbdraw.CreateFont("CustomDeathNotice",{
font="Roboto",
size=18,
shadow=true
},1)

local function DrawDeath(x,y,death,time)
surface.SetAlphaMultiplier((death.time+time)- CurTime())


local w,h=killicon.GetSize(death.icon)
killicon.Render(x - w/ 2,y,death.icon)


if death.left then
 death.left:Draw(x - w/ 2 - 16 - death.left:GetWide(),y+h/ 2 - death.left:GetTall()/ 2)
end

 death.right:Draw(x+w/ 2+16,y+h/ 2 - death.right:GetTall()/ 2)
surface.SetAlphaMultiplier(1)

return math.ceil(y+h*0.75)
end

 function GAMEMODE:DrawDeathNotice(x,y)
if!cl_drawhud:GetBool()then return end
 local time=hud_deathnotice_time:GetFloat()
local reset=deaths[1]~=nil

 x=x*ScrW()
y=y*ScrH()

for k,death in ipairs(deaths)do
 if death.time+time>CurTime()then
 if death.lerp then
 death.lerp.x=x*0.3+death.lerp.x*0.7
 death.lerp.y=y*0.3+death.lerp.y*0.7
 else
 death.lerp={x=x,y=y}
end

 y=DrawDeath(math.floor(x),math.floor(y),death,time)
reset=false
 end
 end

 if reset then
 deaths={}
end
 end


 local function HandleAchievements(victim_type)
for _,tab in ipairs(list.GetForEdit("NPC"))do
 if tab.Name==victim_type then
 victim_type=tab.Class
 break
 end
 end

 if string.StartsWith(victim_type,"#")then
 victim_type=string.sub(victim_type,2)
end

 if IsEnemyEntityName(victim_type)then
 achievements.IncBaddies()
elseif IsFriendEntityName(victim_type)then
 achievements.IncGoodies()
else
 achievements.IncBystander()
end
 end


 net.Receive("DeathNoticeEvent",function()
local attacker
 local attacker_type=net.ReadUInt(2)

if attacker_type==1 then
 attacker=net.ReadString()
elseif attacker_type==2 then
 attacker=net.ReadEntity()
end

 local inflictor=net.ReadString()

local victim
 local victim_type=net.ReadUInt(2)

if victim_type==1 then
 victim=net.ReadString()
elseif victim_type==2 then
 victim=net.ReadEntity()
end

 local flags=net.ReadUInt(8)

local team_a,team_v=-1,-1
 if bit.band(flags,DEATH_NOTICE_FRIENDLY_VICTIM)~=0 then team_v=-2 end
 if bit.band(flags,DEATH_NOTICE_FRIENDLY_ATTACKER)~=0 then team_a=-2 end

 if isentity(attacker)&&attacker:IsValid()then
 if attacker==LocalPlayer()&&isstring(victim)then
 HandleAchievements(victim)
end

 if attacker:IsPlayer()then
 team_a=attacker:Team()
attacker=attacker:RichNick()
else
 attacker=attacker:GetClass()
end
 end

 if isentity(victim)&&victim:IsValid()then
 if victim:IsPlayer()then
 team_v=victim:Team()
victim=victim:RichNick()
else
 victim=victim:GetClass()
end
 end

 hook.Run("AddDeathNotice",attacker,team_a,inflictor,victim,team_v,flags)
end)
end)
