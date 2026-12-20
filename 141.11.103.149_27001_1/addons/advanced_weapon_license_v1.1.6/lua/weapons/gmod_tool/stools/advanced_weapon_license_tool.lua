-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/weapons/gmod_tool/stools/advanced_weapon_license_tool.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

AddCSLuaFile()

TOOL.Category = "Advanced Weapon License"
TOOL.Name = "Target-Setup"
TOOL.Author = "Kobralost"
TOOL.AWLId = 1 

if CLIENT then 
	TOOL.Information = {
		{ name = "left" },
		{ name = "reload" },
	}
	language.Add("tool.advanced_weapon_license_tool.name", "Target Setup")
	language.Add("tool.advanced_weapon_license_tool.desc", "Create test for the weapon license")
	language.Add("tool.advanced_weapon_license_tool.left", "Left-Click for place target or spawn" )
	language.Add("tool.advanced_weapon_license_tool.reload", "Reload for change the entity to spawn" )
end 

function TOOL:Deploy()
	if not AWLicense.AdminRank[self:GetOwner():GetUserGroup()] then return end 
	self.AWLId = 1 
	AWLDeployTool = true 
	if SERVER then 
		self:GetOwner().AWLTable["Target"] = nil 
		self:GetOwner().AWLTable["TestSpawn"] = nil 
	end 
end

function TOOL:LeftClick(trace)
	if not AWLicense.AdminRank[self:GetOwner():GetUserGroup()] then return end 

	self:GetOwner().AntiSpam = self:GetOwner().AntiSpam or CurTime()
	if self:GetOwner().AntiSpam > CurTime() then return end 
	self:GetOwner().AntiSpam = CurTime() + 0.5

	local ply = self:GetOwner()
	if SERVER then
		if not IsValid( ply ) && not ply:IsPlayer() then return end  
		if not istable(ply.AWLTable) then ply.AWLTable = {} end 
		if not istable(ply.AWLTable) then ply.AWLTable = {} end 
		if not istable(ply.AWLTable["Target"]) then ply.AWLTable["Target"] = {} end 
		
		local position = trace.HitPos
		local angle = ply:GetAngles()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

		local AWLEnt = ents.Create( self.AWLId == 1 and "awl_target" or "awl_testpos" )
		AWLEnt:SetPos(position + Vector(0, 0, 0))
		AWLEnt:SetAngles(Angle(0, angle.Yaw + 90, 0))
		AWLEnt:Spawn()
		AWLEnt:Activate() 

		if self.AWLId == 1 then 
			ply.AWLTable["Target"][#ply.AWLTable["Target"] + 1] = AWLEnt
		else 
			if IsValid(ply.AWLTable["TestSpawn"]) then ply.AWLTable["TestSpawn"]:Remove() end 
			ply.AWLTable["TestSpawn"] = AWLEnt
		end 
	else 
		if not AWLDeployTool then AWLDeployTool = true end 		
	end
end 

function TOOL:CreateAWLEnt()	
	if CLIENT then
		if not IsValid(self.AWLEnt) then
 			self.AWLEnt = ClientsideModel(( self.AWLId == 1 ) and "models/advanced_weapon_license/large.mdl" or "models/hunter/blocks/cube05x05x05.mdl", RENDERGROUP_OPAQUE)
			self.AWLEnt:SetModel(( self.AWLId == 1 ) and "models/advanced_weapon_license/large.mdl" or "models/hunter/blocks/cube05x05x05.mdl")
			self.AWLEnt:SetMaterial("models/wireframe")
			self.AWLEnt:SetPos(Vector(0,0,0))
			self.AWLEnt:SetAngles(Angle(0,0,0))
			self.AWLEnt:Spawn()
			self.AWLEnt:Activate()	
			self.AWLEnt.Ang = Angle(0,0,0)
			self.AWLEnt:SetRenderMode(RENDERMODE_TRANSALPHA)
			self.AWLEnt:SetColor(AWLicense.Colors["white200"])
		end
	end 
end

function TOOL:Think() 
	if not AWLicense.AdminRank[self:GetOwner():GetUserGroup()] then return end 
	if IsValid(self.AWLEnt) then
		ply = self:GetOwner()
		trace = util.TraceLine(util.GetPlayerTrace(ply))
		ang = ply:GetAimVector():Angle() 
		Pos = Vector(trace.HitPos.X, trace.HitPos.Y, trace.HitPos.Z)
		Ang = Angle(0, ang.Yaw + 90, 0) + self.AWLEnt.Ang
		self.AWLEnt:SetPos(Pos)
		self.AWLEnt:SetAngles(Ang)
	else 
		self:CreateAWLEnt() 
	end 
end 

function TOOL:Holster()
	if not AWLicense.AdminRank[self:GetOwner():GetUserGroup()] then return end 
	if IsValid(self.AWLEnt) then 
		self.AWLEnt:Remove()
	end 
	if SERVER then 
		if istable(self:GetOwner().AWLTable["Target"]) then 
			for k,v in pairs(self:GetOwner().AWLTable["Target"]) do 
				if IsValid(v) then 
					v:Remove()
					self:GetOwner().AWLTable["Target"][k] = nil 
				end 
			end 
		end
		if IsValid(self:GetOwner().AWLTable["TestSpawn"]) then self:GetOwner().AWLTable["TestSpawn"]:Remove() end 
	end 
	AWLDeployTool = false 
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function TOOL:Reload()
	if not IsFirstTimePredicted() then return end
	if not AWLicense.AdminRank[self:GetOwner():GetUserGroup()] then return end 
	
	self.AWLId = self.AWLId == 1 and 2 or 1 
	if CLIENT then self.AWLEnt:Remove() end 
end 

if SERVER then 
	concommand.Add("awl_savetarget", function( ply, cmd, args )
		if not AWLicense.AdminRank[ply:GetUserGroup()] then return end 

		if not istable(ply.AWLTable["Target"]) or #ply.AWLTable["Target"] == 0 then ply:AWLNotify(AWLicense.GetSentence("tool02"), 5) return end 
		if not IsValid(ply.AWLTable["TestSpawn"]) then ply:AWLNotify(AWLicense.GetSentence("tool01"), 5) return end 

		local AWLVect, AWLAng = "", ""
		for k,v in pairs(ply.AWLTable["Target"]) do
			if not IsValid(v) then continue end 

			AWLVect = AWLVect..(AWLVect != "" and "$¤&!" or "")..tostring(v:GetPos())
			AWLAng = AWLAng..(AWLAng != "" and "$¤&!" or "")..tostring(v:GetAngles())
			v:Remove() 
		end 
		
		AWLicense.SQLQuery("SELECT * FROM awl_target", function(tbl)
			AWLicense.SQLQuery("INSERT INTO awl_target ( Map, TestId, Vector, Angle, TestPos, TestAng ) VALUES ('"..(game.GetMap()).."', '"..(#tbl+1).."', "..SQLStr(AWLVect)..", "..SQLStr(AWLAng)..", "..SQLStr(tostring(ply.AWLTable["TestSpawn"]:GetPos()))..", "..SQLStr(tostring(ply.AWLTable["TestSpawn"]:GetAngles()))..")") 
			ply.AWLTable["TestSpawn"]:Remove()
			ply.AWLTable["Target"] = nil 
			ply.AWLTable["TestSpawn"] = nil 
			AWLicense.ReloadEntity()
		end )
	end)

	concommand.Add("awl_savecomputer", function( ply, cmd, args )
		if not AWLicense.AdminRank[ply:GetUserGroup()] then return end 

		local AWLVect, AWLAng = "", ""
		for k,v in pairs(ents.FindByClass("awl_computer")) do
			if not IsValid(v) then continue end 

			AWLVect = AWLVect..(AWLVect != "" and "$¤&!" or "")..tostring(v:GetPos())
			AWLAng = AWLAng..(AWLAng != "" and "$¤&!" or "")..tostring(v:GetAngles())
			v:Remove()
		end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92f345c3b4728531517fbf8e1718d13d5ea191821e27d5e5c74797e367c212bd
		
		AWLicense.SQLQuery("SELECT * FROM awl_computers", function(tbl)
			AWLicense.SQLQuery("INSERT INTO awl_computers ( Map, Vector, Angle ) VALUES ('"..(game.GetMap()).."', "..SQLStr(AWLVect)..", "..SQLStr(AWLAng)..")") 
			AWLicense.ReloadEntity()
		end)
	end)

	concommand.Add("awl_reloadtarget", function( ply, cmd, args )
		if not AWLicense.AdminRank[ply:GetUserGroup()] then return end 
		AWLicense.ReloadEntity()
	end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

	concommand.Add("awl_removetarget", function( ply, cmd, args )
		if not AWLicense.AdminRank[ply:GetUserGroup()] then return end 
		for k,v in pairs(ents.FindByClass("awl_target")) do if IsValid(v) then v:Remove() end end 
		AWLicense.SQLQuery("DROP TABLE awl_target")
		AWLicense.SQLQuery("CREATE TABLE IF NOT EXISTS awl_target(Map TEXT, TestId INT, Vector TEXT, Angle TEXT, TestPos TEXT, TestAng TEXT)")
	end)
end 

function TOOL.BuildCPanel( CPanel )
	CPanel:AddControl("label", {
	Text = "Save Target and SpawnPoint" })
	CPanel:Button("Save Entities", "awl_savetarget")

	CPanel:AddControl("label", {
	Text = "Reload Target and SpawnPoint" })
	CPanel:Button("Reload Entities", "awl_reloadtarget")

	CPanel:AddControl("label", {
	Text = "Remove Target an SpawnPoint" })
	CPanel:Button("Remove Entities", "awl_removetarget")
end

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

