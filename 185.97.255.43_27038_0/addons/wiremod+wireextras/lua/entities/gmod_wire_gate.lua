-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/entities/gmod_wire_gate.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName = "Wire Gate"
ENT.WireDebugName = "Gate"

if CLIENT then return end -- No more client

local Wire_EnableGateInputValues = CreateConVar("Wire_EnableGateInputValues", 1, FCVAR_ARCHIVE)

function ENT:Initialize()
	self:PhysicsInit(SOLID_VPHYSICS)
	WireLib.CreateInputs(self, {})
	WireLib.CreateOutputs(self, {})
end

function ENT:Setup(action, noclip)
	local gate = GateActions[action]
	if not gate or gate.is_banned then return end

	self.Updating = true
	self.action = action
	self.WireDebugName = gate.name

	WireLib.AdjustSpecialInputs(self, gate.inputs, gate.inputtypes)

	if gate.outputs then
		WireLib.AdjustSpecialOutputs(self, gate.outputs, gate.outputtypes)
	else
		WireLib.AdjustSpecialOutputs(self, { "Out" }, gate.outputtypes)
	end

	if gate.reset then
		gate.reset(self)
	end

	local ReadCell = gate.ReadCell

	if ReadCell then
		function self:ReadCell(address)
			return ReadCell(gate, self, address)
		end
	else
		self.ReadCell = nil
	end

	local WriteCell = gate.WriteCell

	if WriteCell then
		function self:WriteCell(address, value)
			return WriteCell(gate, self, address, value)
		end
	else
		self.WriteCell = nil
	end

	if noclip then
		self:SetCollisionGroup(COLLISION_GROUP_WORLD)
	end

	self.noclip = noclip
	self.Action = gate
	self.PrevValue = nil
	self.Updating = nil

	self:CalcOutput()
end

function ENT:OnInputWireLink(iname, itype, src, oname, otype)
	local action = self.Action

	if action and action.OnInputWireLink then
		action.OnInputWireLink(self, iname, itype, src, oname, otype)
	end
end

function ENT:OnOutputWireLink(oname, otype, dst, iname, itype)
	local action = self.Action

	if action and action.OnOutputWireLink then
		action.OnOutputWireLink(self, oname, otype, dst, iname, itype)
	end
end

function ENT:TriggerInput(iname, value, iter)
	local selfTbl = self:GetTable()
	if selfTbl.Updating then return end

	local action = selfTbl.Action
	if not action or action.timed then return end

	selfTbl.CalcOutput(self, iter, selfTbl)
end

function ENT:Think()
	BaseClass.Think(self)

	local selfTbl = self:GetTable()
	local action = selfTbl.Action

	if action and action.timed then
		selfTbl.CalcOutput(self, nil, selfTbl)
		self:NextThink(CurTime() + 0.02)

		return true
	end
end

function ENT:CalcOutput(iter, selfTbl)
	selfTbl = selfTbl or self:GetTable()
	local action = selfTbl.Action

	if action and action.output then
		local entOutputs = selfTbl.Outputs
		if not entOutputs then return end

		local inputs = selfTbl.GetActionInputs(self, nil, selfTbl)
		local numInputs = action.inputs and #action.inputs or 0

		if action.outputs then
			local result = { action.output(self, unpack(inputs, 1, numInputs)) }

			for k, v in ipairs(action.outputs) do
				local outPort = entOutputs[v]
				if outPort then
					local res = result[k]
					if res == nil then res = WireLib.GetDefaultForType(outPort.Type) end
					WireLib.TriggerOutput(self, v, res, iter)
				end
			end
		else
			local outPort = entOutputs.Out
			if outPort then
				local value = action.output(self, unpack(inputs, 1, numInputs))
				if value == nil then value = WireLib.GetDefaultForType(outPort.Type) end
				WireLib.TriggerOutput(self, "Out", value, iter)
			end
		end
	end
end

function ENT:PrepareOverlayData()
	local selfTbl = self:GetTable()
	local action = selfTbl.Action
	local txt

	if action then
		txt = (action.name or "No Name")

		if action.label then
			local inputs = selfTbl.GetActionInputs(self, Wire_EnableGateInputValues:GetBool(), selfTbl)
			local ok, labelTxt = pcall(action.label, selfTbl.GetActionOutputs(self, selfTbl), unpack(inputs, 1, action.inputs and #action.inputs or 0))
			if ok then
				txt = txt .. "\n" .. tostring(labelTxt)
			else
				txt = txt .. "\n[Label Error]"
			end
		end
	else
		txt = "Invalid gate!"
	end

	self:SetOverlayText(txt)
end

function ENT:OnRestore()
	self.Action = GateActions[self.action]
	BaseClass.OnRestore(self)
end

function ENT:GetActionInputs(as_names, selfTbl)
	selfTbl = selfTbl or self:GetTable()
	local args = {}
	local action = selfTbl.Action
	if not action or not action.inputs then return args end

	local entInputs = selfTbl.Inputs
	if not entInputs then return args end

	if action.compact_inputs then
		local action_inputs = action.inputs

		for k, v in ipairs(action_inputs) do
			local input = entInputs[v]
			if not input then
				args[k] = as_names and v or 0
			elseif IsValid(input.Src) then
				if as_names then
					table.insert(args, input.Src.WireName or input.Src.WireDebugName or v)
				else
					table.insert(args, input.Value)
				end
			end
		end

		for i = #args + 1, action.compact_inputs do
			if as_names then
				args[i] = action_inputs[i] or "*Not enough inputs*"
			else
				local inName = action_inputs[i]
				local input = inName and entInputs[inName]
				args[i] = input and WireLib.GetDefaultForType(input.Type) or 0
			end
		end
	else
		for k, v in ipairs(action.inputs) do
			local input = entInputs[v]
			if not input then
				args[k] = as_names and v or 0
			else
				if as_names then
					args[k] = IsValid(input.Src) and (input.Src.WireName or input.Src.WireDebugName) or v
				else
					args[k] = IsValid(input.Src) and input.Value or WireLib.GetDefaultForType(input.Type)
				end
			end
		end
	end

	return args
end

function ENT:GetActionOutputs(selfTbl)
	selfTbl = selfTbl or self:GetTable()
	local outputs = selfTbl.Outputs
	if not outputs then return {} end

	local action = selfTbl.Action
	if not action then return {} end
	
	local action_outputs = action.outputs

	if action_outputs then
		local result = {}
		for _, v in ipairs(action_outputs) do
			local outPort = outputs[v]
			if outPort then
				result[v] = outPort.Value or WireLib.GetDefaultForType(outPort.Type)
			end
		end
		return result
	end

	local outPort = outputs.Out
	if outPort then
		return outPort.Value or WireLib.GetDefaultForType(outPort.Type)
	end
	
	return 0
end

function WireLib.MakeWireGate(ply, pos, ang, model, action, noclip)
	if not GateActions then return end
	local gate = GateActions[action]
	if not gate or gate.is_banned then return end

	return WireLib.MakeWireEnt(ply, { Class = "gmod_wire_gate", Pos = pos, Angle = ang, Model = model }, action, noclip)
end

duplicator.RegisterEntityClass("gmod_wire_gate", WireLib.MakeWireGate, "Pos", "Ang", "Model", "action", "noclip")
