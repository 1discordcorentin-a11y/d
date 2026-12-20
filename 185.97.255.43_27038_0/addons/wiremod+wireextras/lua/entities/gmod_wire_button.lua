-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/entities/gmod_wire_button.lua
AddCSLuaFile()
DEFINE_BASECLASS( "base_wire_entity" )
ENT.PrintName       = "Wire Button"
ENT.WireDebugName	= "Button"

function ENT:SetupDataTables()
	self:NetworkVar( "Bool", 0, "On" )
end

if CLIENT then
	local halo_ent, halo_blur

	function ENT:Initialize()
		self.PosePosition = 0.0
	end

	function ENT:Think()
		baseclass.Get("gmod_button").UpdateLever(self)
	end

	function ENT:Draw()
		self:DoNormalDraw(true,false)
		local ply = LocalPlayer()
		if IsValid(ply) and ply:GetEyeTrace().Entity == self and EyePos():DistToSqr( self:GetPos() ) < 512^2 then
			local cv = GetConVar("wire_drawoutline")
			if cv and cv:GetFloat() ~= 0 then
				if self:GetOn() then
					halo_ent = self
					halo_blur = 4 + math.sin(CurTime()*20)*2
				else
					self:DrawEntityOutline()
				end
			end
		end
		Wire_Render(self)
	end

	hook.Add("PreDrawHalos", "Wiremod_button_overlay_halos", function()
		if halo_ent then
			halo.Add({halo_ent}, Color(255,100,100), halo_blur, halo_blur, 1, true, true)
			halo_ent = nil
		end
	end)

	return  -- No more client
end

ENT.OutputEntID = false
ENT.EntToOutput = NULL

local anims = {
	-- ["model"] = { on_anim, off_anim }
	["models/props/switch001.mdl"] = { 2, 1 },
	["models/props_combine/combinebutton.mdl"] = { 3, 2 },
	["models/props_mining/control_lever01.mdl"] = { 1, 4 },
	["models/props_mining/freightelevatorbutton01.mdl"] = { 1, 2 },
	["models/props_mining/freightelevatorbutton02.mdl"] = { 1, 2 },
	["models/props_mining/switch01.mdl"] = { 1, 2 },
	["models/bull/buttons/rocker_switch.mdl"] = { 1, 2 },
	["models/bull/buttons/toggle_switch.mdl"] = { 1, 2 },
	["models/bull/buttons/key_switch.mdl"] = { 1, 2 },
	["models/props_mining/switch_updown01.mdl"] = { 2, 3 },
}

function ENT:Initialize()
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_VPHYSICS )
	self:SetSolid( SOLID_VPHYSICS )
	self:SetUseType( SIMPLE_USE )

	WireLib.CreateOutputs(self, { "Out" })
	WireLib.CreateInputs(self, { "Set" })
	local anim = anims[self:GetModel() or ""]
	if anim then self:SetSequence(anim[2]) end
end

function ENT:TriggerInput(iname, value)
	if iname == "Set" then
		if (self.toggle) then
			self:Switch(value ~= 0 and value ~= false and value ~= nil)
			self.PrevUser = nil
			self.podpress = nil
		end
	end
end

function ENT:Use(ply, caller)
	if (not IsValid(ply) or not ply:IsPlayer()) then return end
	if IsValid(self.PrevUser) then return end
	if self.OutputEntID then
		self.EntToOutput = ply
	end
	if (self:GetOn()) then
		if (self.toggle) then self:Switch(false) end

		return
	end
	if IsValid(caller) and caller:GetClass() == "gmod_wire_pod" then
		self.podpress = true
	end

	self:Switch(true)
	self.PrevUser = ply
end

function ENT:Think()
	BaseClass.Think(self)

	if ( self:GetOn() ) then
		if (not IsValid(self.PrevUser))
		or (not self.podpress and not self.PrevUser:KeyDown(IN_USE))
		or (self.podpress and not self.PrevUser:KeyDown( IN_ATTACK )) then
		    if (not self.toggle) then
				self:Switch(false)
			end

			self.PrevUser = nil
			self.podpress = nil
		end

		self:NextThink(CurTime()+0.05)
		return true
	end
end

function ENT:Setup(toggle, value_off, value_on, description, entityout)
	self.toggle = toggle
	self.value_off = value_off or 0
	self.value_on = value_on or 0
	self.entityout = entityout

	if entityout then
		WireLib.AdjustOutputs(self, {
			"Out (The button's main output) [NORMAL]",
			"EntID (The entity ID of the player who pressed the button) [NORMAL]" ,
			"Entity (The player who pressed the button) [ENTITY]"
		})
		Wire_TriggerOutput(self, "EntID", 0)
		Wire_TriggerOutput(self, "Entity", NULL)
		self.OutputEntID=true
	else
		Wire_AdjustOutputs(self, { "Out" })
		self.OutputEntID=false
	end

	if toggle then
		Wire_AdjustInputs(self, { "Set" })
	else
		Wire_AdjustInputs(self, {})
	end
	self:Switch(self:GetOn())
end

function ENT:Switch(on)
	if (not IsValid(self)) then return end

	self:SetOn( on )
	local mdl = self:GetModel()
	local anim = anims[mdl or ""]

	if (on) then
		self:ShowOutput(self.value_on or 0)
		self.Value = self.value_on or 0

		if anim then self:SetSequence(anim[1]) end
	else
		self:ShowOutput(self.value_off or 0)
		self.Value = self.value_off or 0

		if anim then self:SetSequence(anim[2]) end

		if self.OutputEntID then self.EntToOutput = NULL end
	end

	Wire_TriggerOutput(self, "Out", self.Value)
	if self.OutputEntID then
		local ent = self.EntToOutput
		local entID = 0
		if IsValid(ent) then
			entID = ent:EntIndex()
		end
		Wire_TriggerOutput(self, "EntID", entID)
		Wire_TriggerOutput(self, "Entity", ent or NULL)
	end
	return true
end

function ENT:ShowOutput(value)
	self:SetOverlayText( "(" .. (self.value_off or 0) .. " - " .. (self.value_on or 0) .. ") = " .. (value or 0) )
end

duplicator.RegisterEntityClass("gmod_wire_button", WireLib.MakeWireEnt, "Data", "toggle", "value_off", "value_on", "description", "entityout" )
