-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/weapons/gmod_tool/stools/realistic_police_camera_tool.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

AddCSLuaFile()
TOOL.Category = "Realistic Police"
TOOL.Name = "Camera-Setup"
TOOL.Author = "Kobralost"
RPTDeployTool = false  
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

if CLIENT then 
	TOOL.Information = {
		{ name = "left" },
		{ name = "right" },
	}
	language.Add("tool.realistic_police_camera_tool.name", "Camera Setup")
	language.Add("tool.realistic_police_camera_tool.desc", "Create or modify Position of your Camera")
	language.Add("tool.realistic_police_camera_tool.left", "Left-Click to place the camera in your server" )
	language.Add("tool.realistic_police_camera_tool.right", "Right-Click to delete the camera on your server" )
end 

function TOOL:Deploy()
	RPTDeployTool = true 
end

function TOOL:LeftClick(trace)
	if not Realistic_Police.AdminRank[self:GetOwner():GetUserGroup()] then return end
	
	self:GetOwner().AntiSpam = self:GetOwner().AntiSpam or CurTime()
	if self:GetOwner().AntiSpam > CurTime() then return end 
	self:GetOwner().AntiSpam = CurTime() + 0.5

	local ply = self:GetOwner()
	if SERVER then
		if not IsValid( ply ) && not ply:IsPlayer() then return end  
		local trace = ply:GetEyeTrace()
		local position = trace.HitPos
		local angle = ply:GetAngles()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
		
		local rpt_createent = ents.Create( "realistic_police_camera" )
		rpt_createent:SetPos(position + Vector(0, 0, 0))
		rpt_createent:SetAngles(Angle(0, angle.Yaw - 90, 0))
		rpt_createent:Spawn()
		rpt_createent:Activate()
		rpt_createent.RPTCam = true 

		timer.Simple(0.1, function()
			net.Start("RealisticPolice:NameCamera")	
				net.WriteEntity(rpt_createent)
			net.Send(self:GetOwner())
		end ) 
	else 
		if not RPTDeployTool then RPTDeployTool = true end 		
	end
end 

function TOOL:RightClick()	
	self:GetOwner().AntiSpam = self:GetOwner().AntiSpam or CurTime()
	if self:GetOwner().AntiSpam > CurTime() then return end 
	self:GetOwner().AntiSpam = CurTime() + 0.01

	if SERVER then 
		local TraceEntity = self:GetOwner():GetEyeTrace().Entity 
		if IsValid(TraceEntity) && TraceEntity:GetClass() == "realistic_police_camera" then 
			TraceEntity:Remove()
		else 
			if IsValid(ents.FindByClass("realistic_police_camera")[#ents.FindByClass("realistic_police_camera")]) then 
				ents.FindByClass("realistic_police_camera")[#ents.FindByClass("realistic_police_camera")]:Remove()
			end 
		end  
		Realistic_Police.SaveEntity() 		 
	end 
end 

function TOOL:CreateRPTEnt()	
	if CLIENT then
		if IsValid(self.RPTEnt) then else
 			self.RPTEnt = ClientsideModel("models/wasted/wasted_kobralost_camera.mdl", RENDERGROUP_OPAQUE)
			self.RPTEnt:SetModel("models/wasted/wasted_kobralost_camera.mdl")
			self.RPTEnt:SetMaterial("models/wireframe")
			self.RPTEnt:SetPos(Vector(0,0,0))
			self.RPTEnt:SetAngles(Angle(0,0,0))
			self.RPTEnt:Spawn()
			self.RPTEnt:Activate()	
			self.RPTEnt.Ang = Angle(0,0,0)
			self.RPTEnt:SetRenderMode(RENDERMODE_TRANSALPHA)
			self.RPTEnt:SetColor(Realistic_Police.Colors["white"])
		end
	end 
end

function TOOL:Think() 
	if IsValid(self.RPTEnt) then
		ply = self:GetOwner()
		trace = util.TraceLine(util.GetPlayerTrace(ply))
		ang = ply:GetAimVector():Angle() 
		Pos = Vector(trace.HitPos.X, trace.HitPos.Y, trace.HitPos.Z)
		Ang = Angle(0, ang.Yaw - 90, 0) + self.RPTEnt.Ang
		self.RPTEnt:SetPos(Pos)
		self.RPTEnt:SetAngles(Ang)
	else 
		self:CreateRPTEnt() 
	end 
end 

function TOOL:Holster()
	if IsValid(self.RPTEnt) then 
		self.RPTEnt:Remove()
	end 
	RPTDeployTool = false 
end

hook.Add("HUDPaint", "RPT:HUDPaint", function()
	if RPTDeployTool then 
		for k,v in pairs(ents.FindByClass("realistic_police_camera")) do 
			local tscreen = v:GetPos():ToScreen()		
			draw.SimpleText( k, "rpt_font_2", tscreen.x, tscreen.y + 20, Realistic_Police.Colors["white"],1,1) 	
			draw.SimpleText( "☑" , "rpt_font_2", tscreen.x, tscreen.y, Realistic_Police.Colors["white"],1,1)  
		end 
	end 
end)

function TOOL.BuildCPanel( CPanel )
	CPanel:AddControl("label", {
	Text = "Save Realistic Police Entities" })
	CPanel:Button("Save Entities", "rpt_save")

	CPanel:AddControl("label", {
	Text = "Remove all Entities in The Data" })
	CPanel:Button("Remove Entities Data", "rpt_removedata")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a44959cdfc90fd50eb394e27e47f1a3ee73aa3103c6127417360e260f42f9bc

	CPanel:AddControl("label", {
	Text = "Remove all Entities in The Map" })
	CPanel:Button("Remove Entities Map", "rpt_cleaupentities")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38

	CPanel:AddControl("label", {
	Text = "Reload all Entities in The Map" })
	CPanel:Button("Reload Entities Map", "rpt_reloadentities")
end

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

