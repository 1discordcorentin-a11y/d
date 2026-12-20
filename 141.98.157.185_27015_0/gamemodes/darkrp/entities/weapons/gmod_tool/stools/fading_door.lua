-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/fading_door.lua
--[[

	STool: Fading Door

	Version: r0007

	Author: http://www.steamcommunity.com/id/zapk

	Released on: June.6.2013

	Legacy Download: http://www.mediafire.com/download/o90y4tesxzyyd17

--]]



--[[ Tool Related Settings ]]--

TOOL.Category = "Construction";
TOOL.Name = "#Fading Door";

TOOL.ClientConVar["key"] = "5"
TOOL.ClientConVar["toggle"] = "0"
TOOL.ClientConVar["reversed"] = "0"
TOOL.ClientConVar["noeffect"] = "0"

local function checkTrace(tr)
	return (tr.Entity and tr.Entity:IsValid() and not (tr.Entity:IsPlayer() or tr.Entity:IsNPC() or tr.Entity:IsVehicle() or tr.HitWorld));
end

if (CLIENT) then
	language.Add( "Tool.fading_door.name", "Fading Door" );
	language.Add( "Tool.fading_door.desc", "Makes an object fade away when activated by the player." );
	language.Add( "Tool.fading_door.0", "Click on an object to make it a fading door." );
	language.Add( "Undone_fading_door", "Undone Fading Door" );

	function TOOL:BuildCPanel()
		self:AddControl("Header",   {Text = "#Tool.fading_door.name", Description = "#Tool.fading_door.desc"});
		self:AddControl("CheckBox", {Label = "Start Faded", Command = "fading_door_reversed"});
		self:AddControl("CheckBox", {Label = "Toggle", Command = "fading_door_toggle"});
		self:AddControl("Numpad",   {Label = "Fade", ButtonSize = "22", Command = "fading_door_key"});
	end

	TOOL.LeftClick = checkTrace;
	return;
end

local function fadeActivate(self)
	local owner = self:CPPIGetOwner()
	if IsValid(self) and owner and IsValid(owner) then
		local name = "no owner"
		if isentity(owner) then
			name = owner:Nick() .. "(" .. owner:SteamID() .. ")"
		end
		print("FADE: Active - " .. name)
	end

	self.fadeActive = true;
	self.fadeMaterial = self:GetMaterial();
	self:SetMaterial("sprites/heatwave")
	self:DrawShadow(false)
	self:SetNotSolid(true)
	local phys = self:GetPhysicsObject();
	if (IsValid(phys)) then
		self.fadeMoveable = phys:IsMoveable();
		phys:EnableMotion(false);
	end
	if (WireLib) then
		Wire_TriggerOutput(self,  "FadeActive",  1);
	end
end

local function fadeDeactivate(self)
	local owner = self:CPPIGetOwner()
	if IsValid(self) and owner and IsValid(owner) then
		local name = "no owner"
		if isentity(owner) then
			name = owner:Nick() .. "(" .. owner:SteamID() .. ")"
		end
		print("FADE: Deactivate - " .. name)
	end

	self.fadeActive = false;
	self:SetMaterial(self.fadeMaterial or "");
	self:DrawShadow(true);
	self:SetNotSolid(false)
	local phys = self:GetPhysicsObject();
	if (IsValid(phys)) then
		phys:EnableMotion(self.fadeMoveable or false);
	end

	if (WireLib) then

		Wire_TriggerOutput(self,  "FadeActive",  0);

	end

end

local function fadeToggleActive(self)
	if self.inUse then return end
	print("FADE: Toggle")
	if (self.fadeActive) then
		self.inUse = true 
		timer.Simple(4, function()
			self.inUse = false
			if self.fadeActive then 
				self:fadeDeactivate()
			end
		end)
	else
		self:fadeActivate();
	end
end

local function onUp(ply, ent)
	if (not (ent:IsValid() and ent.fadeToggleActive and not ent.fadeToggle)) then
		return;
	end
	ent:fadeToggleActive();
end

numpad.Register("Fading Door onUp", onUp);

local function onDown(ply, ent)
	if (not (ent:IsValid() and ent.fadeToggleActive)) then
		return;
	end
	ent:fadeToggleActive();
end

numpad.Register("Fading Door onDown", onDown);



-- I hate wire.

local function getWireInputs(ent)

	local inputs = ent.Inputs;

	local names, types, descs = {}, {}, {};

	if (inputs) then

		local num;

		for _, data in pairs(inputs) do

			num = data.Num;

			names[num] = data.Name;

			types[num] = data.Type;

			descs[num] = data.Desc;

		end

	end

	return names, types, descs;

end

local function doWireInputs(ent)

	local inputs = ent.Inputs;

	if (not inputs) then

		Wire_CreateInputs(ent, {"Fade"});

		return;

	end

	local names, types, descs = {}, {}, {};

	local num;

	for _, data in pairs(inputs) do

		num = data.Num;

		names[num] = data.Name;

		types[num] = data.Type;

		descs[num] = data.Desc;

	end

	table.insert(names, "Fade");

	WireLib.AdjustSpecialInputs(ent, names, types, descs);

end



local function doWireOutputs(ent)

	local outputs = ent.Outputs;

	if (not outputs) then

		Wire_CreateOutputs(ent, {"FadeActive"});

		return;

	end

	local names, types, descs = {}, {}, {};

	local num;

	for _, data in pairs(outputs) do

		num = data.Num;

		names[num] = data.Name;

		types[num] = data.Type;

		descs[num] = data.Desc;

	end

	table.insert(names, "FadeActive");

	WireLib.AdjustSpecialOutputs(ent, names, types, descs);

end



local function TriggerInput(self, name, value, ...)

	if (name == "Fade") then

		if (value == 0) then

			if (self.fadePrevWireOn) then

				self.fadePrevWireOn = false;

				if (not self.fadeToggle) then

					self:fadeToggleActive();

				end

			end

		else

			if (not self.fadePrevWireOn) then

				self.fadePrevWireOn = true;

				self:fadeToggleActive();

			end

		end

	elseif (self.fadeTriggerInput) then

		return self:fadeTriggerInput(name, value, ...);

	end

end



local function PreEntityCopy(self)

	local info = WireLib.BuildDupeInfo(self)

	if (info) then

		duplicator.StoreEntityModifier(self, "WireDupeInfo", info);

	end

	if (self.fadePreEntityCopy) then

		self:fadePreEntityCopy();

	end

end



local function PostEntityPaste(self, ply, ent, ents)

	if (self.EntityMods and self.EntityMods.WireDupeInfo) then

		WireLib.ApplyDupeInfo(ply, self, self.EntityMods.WireDupeInfo, function(id) return ents[id]; end);

	end

	if (self.fadePostEntityPaste) then

		self:fadePostEntityPaste(ply, ent, ents);

	end

end

	



local function onRemove(self)
	numpad.Remove(self.fadeUpNum);
	numpad.Remove(self.fadeDownNum);
end



-- Handling Duplications

local function dooEet(ply, ent, stuff)

	if (ent.isFadingDoor) then

		ent:fadeDeactivate();

		onRemove(ent)

	else

		ent.isFadingDoor = true;

		ent.fadeActivate = fadeActivate;

		ent.fadeDeactivate = fadeDeactivate;

		ent.fadeToggleActive = fadeToggleActive;

		ent:CallOnRemove("Fading Door", onRemove);

		if (WireLib) then

			doWireInputs(ent);

			doWireOutputs(ent);

			ent.fadeTriggerInput = ent.fadeTriggerInput or ent.TriggerInput;

			ent.TriggerInput = TriggerInput;

			if (not ent.IsWire) then -- Dupe Support

				ent.fadePreEntityCopy = ent.PreEntityCopy;

				ent.PreEntityCopy = PreEntityCopy;

				ent.fadePostEntityPaste = ent.PostEntityPaste;

				ent.PostEntityPaste = PostEntityPaste;

			end				

		end

	end

	ent.fadeUpNum = numpad.OnUp(ply, stuff.key, "Fading Door onUp", ent);

	ent.fadeDownNum = numpad.OnDown(ply, stuff.key, "Fading Door onDown", ent);
	ent.fadeKey = stuff.key

	ent.fadeToggle = stuff.toggle;

	if (stuff.reversed) then

		ent:fadeActivate();

	end

	duplicator.StoreEntityModifier(ent, "Fading Door", stuff);

	return true;

end



duplicator.RegisterEntityModifier("Fading Door", dooEet);



if (not FadingDoor) then

	local function legacy(ply, ent, data)

		return dooEet(ply, ent, {

			key      = data.Key;

			toggle   = data.Toggle;

			reversed = data.Inverse;

			noeffect = data.NoEffect;

		});

	end

	duplicator.RegisterEntityModifier("FadingDoor", legacy);

end



local function doUndo(undoData, ent)
	if (IsValid(ent)) then
		local owner = ent:CPPIGetOwner()
		if IsValid(owner) and owner.FadingDoors then
			owner.FadingDoors = owner.FadingDoors - 1
		end
		onRemove(ent);
		ent:fadeDeactivate();
		ent.isFadingDoor = false;
	end
end

function TOOL:LeftClick(tr)
	if (not checkTrace(tr)) then
		return false;
	end
	local ent = tr.Entity;
	local ply = self:GetOwner();

	local base = 6
	if ( ply.HasItem and ply:HasItem( "extra_buttons" ) ) then
		base = base + 5
	end

	if ply.FadingDoors and ply.FadingDoors >= base then ply:ChatPrint("You have hit your fading door limit.") return end

	dooEet(ply, ent, {
		key      = self:GetClientNumber("key");
		toggle   = self:GetClientNumber("toggle") == 1;
		reversed = self:GetClientNumber("reversed") == 1;
	});

	undo.Create("fading_door");
		undo.AddFunction(doUndo, ent);
		undo.SetPlayer(ply);
	undo.Finish();

	if !ply.FadingDoors then
		ply.FadingDoors = 0
	end
	ply.FadingDoors = ply.FadingDoors + 1

	return true
end

hook.Add("EntityRemoved", "FadingDoor.LimitReset", function(ent)
	if ent.isFadingDoor then
		local owner = ent:CPPIGetOwner()
		if IsValid(owner) and owner.FadingDoors then
			owner.FadingDoors = owner.FadingDoors - 1
		end
	end
end)
