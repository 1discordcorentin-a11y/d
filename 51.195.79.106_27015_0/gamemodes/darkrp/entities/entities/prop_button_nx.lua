-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/prop_button_nx.lua
-- prop_button entity by grinchfox
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Scripted button"
ENT.AdminSpawnable = true

local specificModel =
{
	["models/props_lab/freightelevatorbutton.mdl"] =
	{
		localledorigin = Vector(1,0,9.5),
		localledoriginoff = Vector(1,0,13.5)
	}
}

function ENT:SetupDataTables()
	self:NetworkVar("Bool",0,"Toggleable")
	self:NetworkVar("Bool",1,"ToggleState")
	self:NetworkVar("Vector",0,"LEDColor")
	self:NetworkVar("Vector",1,"LEDColorOff")
end

function ENT:LoadSpecificValues()
		local spec = specificModel[ self:GetModel() ]
		if spec then
			for k,v in pairs(spec) do self[k] = v end
		end
end

if SERVER then

	ENT.Model = Model"models/props_interiors/pot01a.mdl"

	function ENT:Initialize()
		--self:SetModel(self.Model)
		if self.model then self:SetModel(self.model) end
		self:SetUseType( SIMPLE_USE )
		self:SetMoveType( MOVETYPE_NONE )
		self:PhysicsInit( SOLID_VPHYSICS)
		--self:SetSolid( SOLID_VPHYSICS )
		self:SetMoveType(MOVETYPE_NONE)
		self:LoadSpecificValues()
		self:SetLEDColor(Vector(self.color.r,self.color.g,self.color.b)/255)
		self:SetLEDColorOff(Vector(self.coloroff.r,self.coloroff.g,self.coloroff.b)/255)
		self:SetToggleable(self.toggle)
		self.toggleState = self:HasSpawnFlags(2)
		self:SetToggleState( self.toggleState )
		local phys = self:GetPhysicsObject()
		if phys:IsValid() then
			phys:EnableMotion(false)
		end
	end

	function ENT:Use( act )
		if self.nextUse and (self.nextUse > CurTime()) then return end
		self.nextUse = CurTime() + (self.delay or 0)

		self:TriggerOutput("OnPressed", act)

		if self.toggle then
			self:TriggerOutput(self.toggleState and "OnTurnedOn" or "OnTurnedOff", act)
			self.toggleState = not self.toggleState
			self:SetToggleState( self.toggleState )
		end

		-- emit sound
		local sound = self.toggle and (self.toggleState and self.soundon or self.soundoff) or self.sound
		if sound then
			self:EmitSound(sound)
		end
	end

	function ENT:KeyValue( key, value )
		if table.iHasValue({
			"OnPressed",
			"OnTurnedOff",
			"OnTurnedOn"
		},key) then
			self:StoreOutput( key, value )
		elseif table.iHasValue({
			"sound",
			"soundon",
			"soundoff",
			"model"
		},key) then
			self[key]=value
		elseif table.iHasValue({
			"color",
			"coloroff"
		},key) then
			self[key] = Color(string.match(value,"(%d+)%s+(%d+)%s+(%d+)"))
		elseif key == "ledorigin" then
			self.ledorigin = Vector(string.match(value,"([0-9-.]+)%s+([0-9-.]+)%s+([0-9-.]+)"))
		elseif key == "delay" then
			self.delay = tonumber(value)
		elseif key == "toggle" then
			self.toggle = tonumber(value)>0
		elseif key == "spawnflags" then
			self.toggle = (bit.band(tonumber(value),0x1) == 1)
		end
	end

else -- CLIENT
	function ENT:Initialize()
		self:LoadSpecificValues()
	end

	local mat_halo = Material"sprites/light_glow02_add"
	local col_red = Color(255,64,0,255)

	function ENT:Draw()
		self:DrawModel()

		if not self:HasSpawnFlags(4) then return end -- Dont draw LED if not se

		local vcolor = self:GetLEDColor()*255
		local vcoloroff = self:GetLEDColorOff()*255
		self.color = Color(vcolor.r, vcolor.g, vcolor.b )
		self.coloroff = Color(vcoloroff.r, vcoloroff.g, vcoloroff.b )
		self.toggleState = self:GetToggleState()
		self.toggle = self:GetToggleable()

		render.SetMaterial(mat_halo)
		render.DrawSprite(
			self.toggle and not self.toggleState and self.localledoriginoff and self:LocalToWorld(self.localledoriginoff)
			or self.localledorigin and self:LocalToWorld(self.localledorigin) or self.ledorigin or self:GetPos(), -- drugs
			8,8,
			self.toggle and not self.toggleState and self.coloroff or self.color or col_red
		)

	end

end

