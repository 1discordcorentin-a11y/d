-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/fading_door.lua
if SERVER then
	CreateConVar("sbox_maxfading_doors", 50)
end

TOOL.Category = "RP"
TOOL.Name = "#tool.fading_door.name"

local Materials = {
	-- "sprites/heatwave",
	"models/wireframe",
	"models/effects/comball_tape",
	-- "models/effects/splodearc_sheet",
	"models/effects/vol_light001",
	"models/props_combine/stasisshield_sheet",
	-- "models/props_combine/portalball001_sheet",
	-- "models/props_combine/com_shield001a",
	"models/props_c17/frostedglass_01a",
}

local Sounds = {
	[1] = Sound("doors/doorstop1.wav"),
	[2] = Sound("npc/turret_floor/retract.wav"),
	[3] = Sound("npc/roller/mine/combine_mine_deactivate1.wav"),
	[4] = Sound("npc/roller/mine/combine_mine_deploy1.wav"),
	[5] = Sound("npc/roller/mine/rmine_taunt1.wav"),
	[6] = Sound("npc/scanner/scanner_nearmiss2.wav"),
	[7] = Sound("npc/scanner/scanner_siren1.wav"),
	[8] = Sound("npc/barnacle/barnacle_gulp1.wav"),
	[9] = Sound("npc/barnacle/barnacle_gulp2.wav"),
	[10] = Sound("npc/combine_gunship/attack_start2.wav"),
	[11] = Sound("npc/combine_gunship/attack_stop2.wav"),
	[12] = Sound("npc/dog/dog_pneumatic1.wav"),
	[13] = Sound("npc/dog/dog_pneumatic2.wav"),
}

local LoopSounds = {
	[1] = "ambient/machines/machine6.wav",
	[2] = "ambient/energy/force_field_loop1.wav",
	[3] = "physics/metal/canister_scrape_smooth_loop1.wav",
	[4] = "ambient/levels/citadel/citadel_drone_loop5.wav",
	[5] = "ambient/levels/citadel/citadel_drone_loop6.wav",
	[6] = "ambient/atmosphere/city_rumble_loop1.wav",
	[7] = "ambient/machines/city_ventpump_loop1.wav",
	[8] = "ambient/machines/combine_shield_loop3.wav",
	[9] = "npc/manhack/mh_engine_loop1.wav",
	[10] = "npc/manhack/mh_engine_loop2.wav",
}

FadingLists = {
	Materials = Materials,
	Sounds = Sounds,
	LoopSounds = LoopSounds,
}

TOOL.ClientConVar["key"] = "41"
TOOL.ClientConVar["swap"] = "0"
TOOL.ClientConVar["reversed"] = "0"
TOOL.ClientConVar["mat"] = Materials[1]
TOOL.ClientConVar["opensound"] = "0"
TOOL.ClientConVar["loopsound"] = "0"
TOOL.ClientConVar["closesound"] = "0"

if CLIENT then
	language.Add("tool.fading_door.name", "Fading Door")
	language.Add("tool.fading_door.desc", "Make anything into a fadable door")
	language.Add("tool.fading_door.left", "Make this prop into a fading door")
	language.Add("tool.fading_door.right", "Copy settings of this fading foor")
	language.Add("tool.fading_door.reload", "Remove a fading door from this prop")
	TOOL.Information = {
		{name = "left"},
		{name = "right"},
		{name = "reload"},
	}

	function TOOL.BuildCPanel(panel)
		panel:AddControl("Header", {Description = "#tool.fading_door.desc"})
		panel:AddControl("CheckBox", {Label = "Reversed", Command = "fading_door_reversed"})
		panel:AddControl("CheckBox", {Label = "Toggle Active", Command = "fading_door_swap"})

		local DoorOpenSound = vgui.Create("CtrlListBox", panel)
		DoorOpenSound:AddOption("None", {fading_door_opensound = "0"})
		for n, sound in pairs(Sounds) do
			if file.Exists("sound/" .. sound, "GAME") then
				DoorOpenSound:AddOption(tostring(n), {fading_door_opensound = tostring(n)})
			end
		end
		local left = vgui.Create("DLabel", panel)
		left:SetText("Open Sound")
		left:SetDark(true)
		DoorOpenSound:SetHeight(25)
		DoorOpenSound:Dock(TOP)
		panel:AddItem(left, DoorOpenSound)

		-- local DoorActiveSound = vgui.Create("CtrlListBox", panel)
		-- DoorActiveSound:AddOption("None", {fading_door_loopsound = "0"})
		-- for n, sound in pairs(LoopSounds) do
		-- 	if file.Exists("sound/" .. sound, "GAME") then
		-- 		DoorActiveSound:AddOption(tostring(n), {fading_door_loopsound = tostring(n)})
		-- 	end
		-- end
		-- local left = vgui.Create("DLabel", panel)
		-- left:SetText("Active Sound")
		-- left:SetDark(true)
		-- DoorActiveSound:SetHeight(25)
		-- DoorActiveSound:Dock(TOP)
		-- panel:AddItem(left, DoorActiveSound)

		local DoorCloseSound = vgui.Create("CtrlListBox", panel)
		DoorCloseSound:AddOption("None", {fading_door_closesound = "0"})
		for n, sound in pairs(Sounds) do
			if file.Exists("sound/" .. sound, "GAME") then
				DoorCloseSound:AddOption(tostring(n), {fading_door_closesound = tostring(n)})
			end
		end
		local left = vgui.Create("DLabel", panel)
		left:SetText("Close Sound")
		left:SetDark(true)
		DoorCloseSound:SetHeight(25)
		DoorCloseSound:Dock(TOP)
		panel:AddItem(left, DoorCloseSound)

		panel:AddControl("Numpad", {Label = "Button", ButtonSize = "22", Command = "fading_door_key"})
		panel:MatSelect("fading_door_mat", Materials, true, 0.33, 0.33)
	end

	function TOOL:LeftClick(tr)
		return tr.Entity:IsValid() and not tr.Entity:IsPlayer()
	end

	function TOOL:RightClick(tr)
		return tr.Entity:IsValid() and not tr.Entity:IsPlayer()
	end

	function TOOL:Reload(tr)
		return tr.Entity:IsValid() and not tr.Entity:IsPlayer()
	end

	return
end

local function Copy(ent1, ent2)
	ent2:SetModel(ent1:GetModel())
	ent2:SetPos(ent1:GetPos())
	ent2:SetAngles(ent1:GetAngles())

	if ent1:GetMaterial() ~= "" then
		ent2:SetMaterial(ent1:GetMaterial())
		duplicator.StoreEntityModifier(ent2, "material", {MaterialOverride = ent1:GetMaterial()})
	end

	ent2:Spawn()

	local phys2 = ent2:GetPhysicsObject()
	if phys2:IsValid() then
		local phys1 = ent1:GetPhysicsObject()
		if phys1:IsValid() then
			phys2:EnableMotion(phys1:IsMotionEnabled())
		else
			phys2:EnableMotion(false)
		end
	end

	-- ent2:CPPISetOwner(ent1:CPPIGetOwner())
	local owner = ent1:CPPIGetOwner()
	if IsValid(owner) then
		PlayerSpawnedEntity(owner, ent2)
	end

	local cont = ent1.Contraption
	if cont then
		cont:Link(ent2)
	end

	undo.ReplaceEntity(ent1, ent2)
	cleanup.ReplaceEntity(ent1, ent2)

	ent1:Remove()
end

local function UndoFunction(info, self)
	if not self:IsValid() then return false end

	local ent = ents.Create("prop_physics")
	if not ent:IsValid() then return end
	Copy(self, ent)
	info.Owner:AddCount("props", ent)
end

function TOOL:LeftClick(tr)
	local ent = tr.Entity
	if not ent:IsValid() then return false end

	if ent:IsPlayer() then return false end

	local pl = self:GetOwner()

	if not pl:CheckLimit("fading_doors") then return false end

	local settings = {
		key = self:GetClientNumber("key"),
		toggle = self:GetClientNumber("swap") == 1,
		reversed = self:GetClientNumber("reversed") == 1,
		DoorMaterial = self:GetClientInfo("mat"),
		DoorOpenSound = self:GetClientNumber("opensound"),
		DoorLoopSound = self:GetClientNumber("loopsound"),
		DoorCloseSound = self:GetClientNumber("closesound"),
	}

	if ent:GetClass() == "fading_door" then
		ent:Setup(settings, pl)

		return true
	end

	if ent:GetClass() ~= "prop_physics" and not ent.fadeConfirm then
		ent.fadeConfirm = true

		pl:ChatPrint("This object is not a simple prop - converting it to fading door will destroy its special properties - shoot again to confirm.")

		return true
	end

	local door = ents.Create("fading_door")
	if not door:IsValid() then return false end
	Copy(ent, door)
	door:Setup(settings, pl)

	undo.Create("Fading Door")
	undo.SetCustomUndoText("Undone Fading Door")
	undo.AddFunction(UndoFunction, door)
	undo.SetPlayer(pl)
	undo.Finish()

	pl:AddCount("fading_doors", door)

	return true
end

function TOOL:RightClick(tr)
	local ent = tr.Entity
	if not (ent:IsValid() and ent:GetClass() == "fading_door") then return false end

	local pl = self:GetOwner()

	local settings = ent.fadeSettings

	pl:ConCommand("fading_door_key " .. tostring(settings.key))
	pl:ConCommand("fading_door_swap " .. (settings.toggle and "1" or "0"))
	pl:ConCommand("fading_door_reversed " .. (settings.reversed and "1" or "0"))
	pl:ConCommand("fading_door_mat " .. settings.DoorMaterial)
	pl:ConCommand("fading_door_opensound " .. tostring(settings.DoorOpenSound))
	pl:ConCommand("fading_door_loopsound " .. tostring(settings.DoorLoopSound))
	pl:ConCommand("fading_door_closesound " .. tostring(settings.DoorCloseSound))

	return true
end

function TOOL:Reload(tr)
	local ent = tr.Entity
	if not (ent:IsValid() and ent:GetClass() == "fading_door") then return false end

	UndoFunction({Owner = self:GetOwner()}, ent)

	return true
end

