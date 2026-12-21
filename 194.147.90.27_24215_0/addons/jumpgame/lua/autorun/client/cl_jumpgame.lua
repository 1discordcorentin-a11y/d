-- oink.industries
-- lua source: addons/jumpgame/lua/autorun/client/cl_jumpgame.lua
surface.CreateFont("Jump_Game",{
font="Tahoma",
size=60,
weight=1000,
antialias=true,
shadow=false
})

surface.CreateFont("Jump_Game_Small",{
font="Tahoma",
size=50,
weight=1000,
antialias=true,
shadow=false
})

surface.CreateFont("Jump_Game_Mini",{
font="Tahoma",
size=26,
weight=1000,
antialias=true,
shadow=false
})

local ScoreList={}

net.Receive("NaksJumpGame",function(len)
local msg=net.ReadString()
if msg=="UpdateScore"then
 ScoreList={}

local n=net.ReadFloat()
for I=1,n do
 local points=net.ReadFloat()
local name=net.ReadString()
local steamid=net.ReadString()
table.insert(ScoreList,{points,name,steamid})
end
 elseif msg=="SpawnMessage"then
 local text=net.ReadString()
notification.AddLegacy(text,NOTIFY_ERROR,3)
surface.PlaySound("buttons/button15.wav")
end
end)

timer.Simple(4,function()
net.Start("NaksJumpGame")
net.WriteString("UpdateScore")
net.SendToServer()
end)

local function FindNearestScore(myscore,ply,len)
for i=len,1,-1 do
 if ScoreList[i][1]>myscore then
 return ScoreList[i]
end
 end

 return{myscore,"Ты",ply:SteamID()}
end

hook.Add("InitPostEntity","JGHUD_Init",function()
local avatar=nil
 local lastscorelist=""
local ply=LocalPlayer()

hook.Add("PostDrawTranslucentRenderables","JGHUD",function(depth,skybox)
if skybox then return end

 local points=ply:GetNW2Float("JBScore",0)

if points>0 then
 local eyeangles=ply:EyeAngles()
local stime=SysTime()

local pos=ply:GetShootPos()+eyeangles:Forward()*(50+math.sin(stime/ 3)*4)+eyeangles:Right()*-40+eyeangles:Up()*10
 local ang=Angle(math.sin(stime/ 2),ply:GetAngles().yaw - 90+math.sin(stime/ 1.4),-eyeangles.p+90)

if!IsValid(avatar)then
 avatar=vgui.Create("AvatarImage")
avatar:SetSize(1,1)
avatar:SetPos(20,120)
lastscorelist=nil
 end

 cam.Start3D2D(pos,ang,0.05)
cam.IgnoreZ(true)

surface.SetDrawColor(0,0,0,220)
surface.SetTextColor(200,200,255)

surface.DrawRect(0,0,360,200)
surface.SetFont("Jump_Game_Small")
surface.SetTextPos(50,0)
surface.DrawText("Jump Game")

surface.SetDrawColor(0,0,0,220)
surface.SetTextPos(-surface.GetTextSize(points)/ 2+180,50)
surface.DrawText(points)

local lenght=#ScoreList

 if lenght>0 then
 local nextscore=FindNearestScore(points,ply,lenght)

if nextscore[1]<0 then
 surface.SetFont("Jump_Game_Mini")
surface.SetTextColor(200,200,255,155+100*math.sin(stime))
surface.SetTextPos(180 - surface.GetTextSize("No data")/ 2,120)
surface.DrawText("No data")
else
 surface.SetFont("Jump_Game_Mini")
surface.SetTextPos(100,150)
surface.DrawText(nextscore[1])

if nextscore[2]=="Ты"then
 surface.SetTextPos(100+math.abs(math.sin(stime*1.4)*16),120)
surface.SetTextColor(255,255,0)
else
 surface.SetTextPos(100,120)
end

 surface.DrawText(nextscore[2])

if IsValid(avatar)then
 avatar:SetSize(64,64)
avatar:PaintManual()
avatar:SetSize(1,1)

if lastscorelist~=nextscore[3]then
 lastscorelist=nextscore[3]
avatar:SetSteamID(util.SteamIDTo64(lastscorelist||"")||0,64)
ply:EmitSound("buttons/button17.wav")
end
 end
 end
 end

 cam.IgnoreZ(false)
cam.End3D2D()
else
 if IsValid(avatar)then
 avatar:Remove()
end
 end
 end)

hook.Remove("InitPostEntity","JGHUD_Init")
end)

function GetJumpGameScore()
return ScoreList
end
