-- oink.industries
-- lua source: addons/capture_the_flag_entities_3043647386/lua/entities/ctf_flag.lua
AddCSLuaFile()

ENT.Base="base_gmodentity"
ENT.Type="anim"
ENT.Spawnable=true
ENT.Author="drlol"
ENT.PrintName="Флаг CTF"
ENT.Category="Capture the Flag"
ENT.Purpose="Пустой флаг для CTF"

--------------------------------------------------
-- БЕЗОПАСНОЕ УДАЛЕНИЕ ENTITY
--------------------------------------------------
local function SafeRemove(ent)
	if not IsValid(ent) then return end
	timer.Simple(0,function()
		if IsValid(ent) then ent:Remove() end
	end)
end


--------------------------------------------------
-- СОЗДАНИЕ ВИЗУАЛЬНОГО ФЛАГА
--------------------------------------------------
function ENT:CreateFlag(ply)

	local targ = self
	if ply ~= nil then targ = ply end

	local ang = targ:GetAngles()
	targ.flag_parts = {}

	-- ===== СТОЙКА =====
	local pole = ents.Create("prop_dynamic")
	if not IsValid(pole) then return end

	pole:SetModel("models/hunter/plates/plate175.mdl")
	pole:SetMaterial("models/debug/debugwhite")
	pole:SetColor(Color(70,70,70))
	pole:Spawn()

	pole:SetParent(targ)
	pole:SetLocalPos(Vector(0,1.5,30))
	pole:SetLocalAngles(Angle(ang.x, ang.y, 90))

	if targ ~= self then
		pole:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	end

	targ.flag_parts.pole = pole


	-- ===== ПОЛОТНО =====
	local flag = ents.Create("prop_dynamic")
	if not IsValid(flag) then return end

	flag:SetModel("models/hunter/plates/plate05x075.mdl")
	flag:SetMaterial("models/debug/debugwhite")
	flag:SetColor(Color(255,255,255))
	flag:Spawn()

	flag:SetParent(targ)
	flag:SetLocalPos(Vector(0,-13,58))
	flag:SetLocalAngles(Angle(90, ang.y, ang.z))

	if targ ~= self then
		flag:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	end

	targ.flag_parts.flag = flag

end


--------------------------------------------------
-- INIT
--------------------------------------------------
function ENT:Initialize()

	self:SetModel("models/xeon133/slider/slider_stand_12x12x24.mdl")
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetMaterial("phoenix_storms/metalfloor_2-3")

	if SERVER then
		self:SetUseType(SIMPLE_USE)
		self:PhysicsInit(SOLID_VPHYSICS)

		local phys=self:GetPhysicsObject()
		if phys:IsValid() then
			phys:Wake()
			phys:EnableMotion(false)
			self:Activate()
		end

		timer.Simple(0,function()
			if IsValid(self) then self:CreateFlag() end
		end)
	end

end


--------------------------------------------------
-- NETWORK VARS
--------------------------------------------------
function ENT:SetupDataTables()

	self:NetworkVar("Bool",0,"HasTeam")
	self:NetworkVar("Bool",1,"Captured")
	self:NetworkVar("String",0,"TeamName")
	self:NetworkVar("Vector",0,"TeamColor")
	self:NetworkVar("String",1,"FlagOwner")
	self:NetworkVar("Int",0,"Points")

	if SERVER then
		self:SetHasTeam(false)
		self:SetCaptured(false)
		self:SetTeamName("НЕТ")
		self:SetTeamColor(Vector(1,1,1))
		self:SetFlagOwner("0")
		self:SetPoints(0)
	end

end


--------------------------------------------------
-- SERVER
--------------------------------------------------
if SERVER then


function ENT:Use(ply)

	if not self:GetHasTeam() then

		if ply.ctf_team then 
			ctf_chatmsg({Color(255,70,70),"Вы должны покинуть текущую команду перед созданием новой"},ply)
			return
		end

		net.Start("ctf_flags_setupteam")
		net.WriteEntity(self)
		net.Send(ply)

	else

		if ply.ctf_team==self then

			ctf_chatmsg({
				Color(255,70,70),
				"Вы покинули команду ",
				self:GetTeamColor():ToColor(),
				self:GetTeamName()
			},ply)

			ply.ctf_team=nil

			net.Start("ctf_flags_leaveteam")
			net.WriteEntity(ply)
			net.Broadcast()
			return
		end

		if ply.ctf_team then
			ctf_chatmsg({Color(255,70,70),"Вы должны покинуть текущую команду перед вступлением в новую"},ply)
			return
		end

		net.Start("ctf_flags_jointeam")
		net.WriteEntity(ply)
		net.WriteEntity(self)
		net.Broadcast()

		ply.ctf_team=self

		ctf_chatmsg({
			Color(70,255,70),
			"Вы вступили в команду ",
			self:GetTeamColor():ToColor(),
			self:GetTeamName()
		},ply)
	end

end


function ENT:OnRemove()

	for _,v in ipairs(player.GetAll()) do

		if v.ctf_team==self then
			v.ctf_team=nil
			net.Start("ctf_flags_leaveteam")
			net.WriteEntity(v)
			net.Broadcast()
		end

		if v.ctf_captured==self then
			v.ctf_captured=nil

			if v.flag_parts then
				SafeRemove(v.flag_parts.pole)
				SafeRemove(v.flag_parts.flag)
			end

			net.Start("ctf_flags_droppedflag")
			net.WriteEntity(v)
			net.Broadcast()
		end
	end

end


function ENT:StartTouch(ent)

	if not ent:IsPlayer() or not ent.ctf_team then return end

	-- СДАЛ ФЛАГ
	if ent.ctf_team==self then

		if not ent.ctf_captured then return end
		local captured=ent.ctf_captured

		if captured.flag_parts then
			if IsValid(captured.flag_parts.pole) then captured.flag_parts.pole:SetNoDraw(false) end
			if IsValid(captured.flag_parts.flag) then captured.flag_parts.flag:SetNoDraw(false) end
		end

		captured:SetCaptured(false)

		ctf_globalmsg(Color(0,255,255),
		self:GetTeamName().." захватили флаг команды "..captured:GetTeamName())

		self:SetPoints(self:GetPoints()+1)
		ent.ctf_captured=nil

		if ent.flag_parts then
			SafeRemove(ent.flag_parts.pole)
			SafeRemove(ent.flag_parts.flag)
		end

		net.Start("ctf_flags_droppedflag")
		net.WriteEntity(ent)
		net.Broadcast()
		return
	end


	-- УКРАЛ ФЛАГ
	if self:GetCaptured() then return end
	if ent.ctf_captured then return end

	if self.flag_parts then
		if IsValid(self.flag_parts.pole) then self.flag_parts.pole:SetNoDraw(true) end
		if IsValid(self.flag_parts.flag) then self.flag_parts.flag:SetNoDraw(true) end
	end

	self:SetCaptured(true)

	ctf_globalmsg(Color(150,38,255),
	"Кто-то захватил флаг команды "..self:GetTeamName().."!")

	ent.ctf_captured=self
	self:CreateFlag(ent)

	local ang=ent:GetAngles()

	if ent.flag_parts then
		if IsValid(ent.flag_parts.flag) then
			ent.flag_parts.flag:SetAngles(Angle(ang.x+90,ang.y,ang.z))
			ent.flag_parts.flag:SetPos(Vector(-20,-14.5,31))
			ent.flag_parts.flag:SetColor(self:GetTeamColor():ToColor())
		end
		if IsValid(ent.flag_parts.pole) then
			ent.flag_parts.pole:SetPos(Vector(-20,0,3))
		end
	end

	net.Start("ctf_flags_capturedflag")
	net.WriteEntity(ent)
	net.WriteEntity(self)
	net.Broadcast()

end

end


--------------------------------------------------
-- CLIENT
--------------------------------------------------
if CLIENT then

function ENT:Draw()

	local ply=LocalPlayer()
	self:DrawModel()

	local team_name="Нажмите E чтобы создать команду"
	local team_col=self:GetTeamColor():ToColor()

	if self:GetHasTeam() then
		team_name=self:GetTeamName()
	end

	local player_count=0
	if self:GetHasTeam() then
		for _,v in ipairs(player.GetAll()) do
			if v.ctf_team==self then player_count=player_count+1 end
		end
	end

	local ang=Angle(0,EyeAngles().y,0)
	ang:RotateAroundAxis(ang:Up(),-90)
	ang:RotateAroundAxis(ang:Forward(),90)

	local pos=self:GetPos()+Vector(0,0,90)

	cam.Start3D2D(pos,ang,.5)

	draw.SimpleTextOutlined(team_name,"TargetID",0,0,team_col,TEXT_ALIGN_CENTER,0,1,Color(0,0,0))

	if self:GetHasTeam() then

		draw.SimpleTextOutlined("Игроков: "..player_count,"DermaDefaultBold",0,-30,team_col,TEXT_ALIGN_CENTER,0,1,Color(0,0,0))

		if ply.ctf_team==nil then
			draw.SimpleTextOutlined("Нажмите E чтобы вступить","TargetIDSmall",0,-15,team_col,TEXT_ALIGN_CENTER,0,1,Color(0,0,0))
		end

		draw.SimpleTextOutlined(self:GetPoints().." очков","DermaDefault",0,20,team_col,TEXT_ALIGN_CENTER,0,1,Color(0,0,0))
	end

	cam.End3D2D()

	if self:GetHasTeam() and not self:GetCaptured() and ply.ctf_team~=nil and ply.ctf_team~=self then
		render.SetColorMaterial()
		render.DrawSphere(self:GetPos()+Vector(0,0,30),70,20,20,
		Color(team_col.r,team_col.g,team_col.b,40))
	end

end

end
