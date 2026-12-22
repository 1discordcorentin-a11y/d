-- oink.industries
-- lua source: addons/pp_equipment/lua/entities/jump_jet_base.lua
AddCSLuaFile()
if SERVER then AddCSLuaFile("pp/equipment/modules/mobility/jetpack/sh_integration.lua") AddCSLuaFile("pp/equipment/modules/mobility/jetpack/cl_hud.lua") end
local PPIntegration=include("pp/equipment/modules/mobility/jetpack/sh_integration.lua")

DEFINE_BASECLASS( "base_entity" )

ENT.UseNWVars = false
ENT.Spawnable = false
ENT.IsPredictedEnt = true
ENT.AttachesToPlayer = true
ENT.SaveButtonToCvar = false
ENT.AllowLegacyUnequip = false

if SERVER then
	ENT.DropOnDeath = true
	ENT.ShowPickupNotice = false
	ENT.DontTransmitToOthers = false
	ENT.ShouldLagCompensate = true
	resource.AddFile("models/halo_jetpack.mdl")
	resource.AddFile("models/halo_jetpack.vvd")
	resource.AddFile("models/halo_jetpack.dx80.vtx")
	resource.AddFile("models/halo_jetpack.dx90.vtx")
	resource.AddFile("models/halo_jetpack.sw.vtx")
	resource.AddFile("models/halo_jetpack.phy")
	resource.AddFile("materials/models/jetpack_unsc_diff.vmt")
	resource.AddFile("materials/models/jetpack_unsc_diff.vtf")
	resource.AddFile("materials/models/unsc_decals_diffuse.vmt")
	resource.AddFile("materials/models/unsc_decals_diffuse.vtf")
else
	ENT.RenderGroup = RENDERGROUP_OPAQUE
end

ENT.Editable = false
ENT.KeyAllowedKeyboard = 2 ^ 0
ENT.KeyAllowedMouse = 2 ^ 1
ENT.KeyAllowedJoystick = 2 ^ 2
ENT.KeyAllowedAll = bit.bor( ENT.KeyAllowedKeyboard , ENT.KeyAllowedMouse , ENT.KeyAllowedJoystick )
ENT.KeyAllowedFlags = ENT.KeyAllowedAll
ENT.HookAlways = 1
ENT.HookEquipped = 2
ENT.HookEquippedPrediction = 3
ENT.HookCallback = 4

local function emptyPackCallback() end
local function alwaysHookCondition() return true end
local defaultVisibility
local defaultControllerRemoved, defaultIsCarriedBy
local defaultStartCommand, defaultAnimationEvent
local knownCarrier = {}
local carrierReaders = SERVER and setmetatable({}, {__mode="k"})
local entityMeta = FindMetaTable("Entity")
local installDataTable = SERVER and entityMeta and entityMeta.InstallDataTable
local getFunctionInfo = SERVER and debug and debug.getinfo
local dataTableInfo = isfunction(installDataTable) and isfunction(getFunctionInfo) and getFunctionInfo(installDataTable, "S")

local function isDataTableAccessor( accessor )
	if not dataTableInfo or not isfunction(accessor) then return false end
	local info = getFunctionInfo(accessor, "S")
	return info.source == dataTableInfo.source and info.linedefined > dataTableInfo.linedefined
		and info.lastlinedefined <= dataTableInfo.lastlinedefined
end
local defaultGetNW2Entity = entityMeta and entityMeta.GetNW2Entity

local function isSpectrePack(pack)
	local class = pack:GetClass()
	return class == "jetpack_spectre" or class == "jumppack_spectre"
end

local function nativePackVisibility(pack)
	return pack.AttachesToPlayer and not pack.DontTransmitToOthers
		and pack.HandleEntityVisibility == defaultVisibility and isSpectrePack(pack)
end

function ENT:DefineNWVar( dttype , dtname , editable , beautifulname , minval , maxval , customelement , filt )
	if not self.DefinedDTVars[dttype] then
		Error( "Wrong NWVar type " .. ( dttype or "nil" ) )
		return
	end
	local index = -1
	if not self.UseNWVars then
		local maxindex = self.DefinedDTVars[dttype].Max
		for i = 0 , maxindex - 1 do
			if not self.DefinedDTVars[dttype][i] or self.DefinedDTVars[dttype][i] == dtname then
				index = i
				break
			end
		end
		if index == -1 then
			Error( "Not enough slots on "..dttype .. ",	could not add ".. dtname )
			return
		end
	else
		index = dtname:lower()
	end
	self.DefinedDTVars[dttype][index] = dtname
	local edit = nil
	if editable then
		edit = {
			KeyName = dtname:lower(),
			Edit = {
				title = beautifulname or dtname,
				min = minval,
				max = maxval,
				type = customelement or self.DefinedDTVars[dttype].EditableElement,
			}
		}
	end
	self:NetworkVar( dttype , index , dtname , edit )
end

local defaultDefineNWVar = ENT.DefineNWVar
function ENT:SetupDataTables()
	if self.CallNetworkProxies then
		self.UseNWVars = true
	end
	self.DefinedDTVars = {
		Entity = {Max = GMOD_MAXDTVARS,},
		Float = {Max = GMOD_MAXDTVARS, EditableElement = "Float",},
		Int = {Max = GMOD_MAXDTVARS, EditableElement = "Int",},
		Bool = {Max = GMOD_MAXDTVARS, EditableElement = "Boolean",},
		Vector = {Max = GMOD_MAXDTVARS,},
		Angle = {Max = GMOD_MAXDTVARS,},
		String = {Max = 4, EditableElement = "Generic",},
	}
	self:DefineNWVar( "Entity" , "ControllingPlayer" )
	self:DefineNWVar( "Bool" , "BeingHeld" )
	self:DefineNWVar( "String" , "SlotName" )
	self:DefineNWVar( "Float" , "NextFire" )
	self:DefineNWVar( "Int" , "Key" , true , "Button" , BUTTON_CODE_NONE + 1 , BUTTON_CODE_LAST , "EditKey" )
	self:DefineNWVar( "Bool" , "KeyPressed" )
	self:DefineNWVar( "Float" , "LandingEffectTime" )
	self:DefineNWVar( "Float", "EmergencyCooldownEnd" )

	self:DefineNWVar( "Bool", "IsEmergencyBraking" )
	if SERVER then
		local owner, slot = self.GetControllingPlayer, self.GetSlotName
		if self.DefineNWVar == defaultDefineNWVar and self.GetDTEntity == entityMeta.GetDTEntity
			and self.GetDTString == entityMeta.GetDTString and isDataTableAccessor(self.NetworkVar)
			and isDataTableAccessor(self.DTVar) and isDataTableAccessor(owner) and isDataTableAccessor(slot) then
			carrierReaders[self] = {owner, slot}
		else
			carrierReaders[self] = nil
		end
	end
end

function ENT:Initialize()
	self.PPHookStates = {}
	self.HandledHooks = {
		[self.HookAlways] = {},
		[self.HookEquipped] = {},
		[self.HookEquippedPrediction] = {},
		[self.HookCallback] = {}
	}
	self.HookConditions = {
		[self.HookAlways] = alwaysHookCondition,
		[self.HookEquipped] = function( ent ) return ent:IsCarried() end,
		[self.HookEquippedPrediction] = function( ent )
			if SERVER then return ent:IsCarried()
			else return ent:IsCarriedByLocalPlayer() end
		end,
		[self.HookCallback] = function( self ) return nil end,
	}
	self:InstallHook( "StartCommand" , self.HandlePredictedStartCommand , self.HookEquippedPrediction )
	self:InstallHook( "SetupMove" , self.HandlePredictedSetupMove , self.HookEquippedPrediction )
	self:InstallHook( "Move" , self.HandlePredictedMove , self.HookEquippedPrediction )
	self:InstallHook( "PlayerTick" , self.HandlePredictedThink , self.HookEquippedPrediction )
	self:InstallHook( "FinishMove" , self.HandlePredictedFinishMove , self.HookEquippedPrediction )
	self:InstallHook( "OnPlayerHitGround" , self.HandlePredictedHitGround , self.HookEquippedPrediction )
	self:InstallHook( "PlayerButtonDown" , self.HandlePlayerButtonDown , self.HookEquippedPrediction )
	self:InstallHook( "PlayerButtonUp" , self.HandlePlayerButtonUp , self.HookEquippedPrediction )
	self:InstallHook( "CalcMainActivity" , self.HandleCalcMainActivity , self.HookEquipped )
	self:InstallHook( "UpdateAnimation" , self.HandleUpdateAnimation , self.HookEquipped )
	self:InstallHook( "DoAnimationEvent" , self.HandleAnimationEvent , self.HookEquipped )
	if SERVER then
		if not nativePackVisibility(self) then
			self:InstallHook( "SetupPlayerVisibility" , self.HandleEntityVisibility , self.HookAlways )
		end
		self:InstallHook( "EntityRemoved" , self.OnControllerRemoved , self.HookAlways )
		self:InstallHook( "PostPlayerDeath" , self.OnControllerDeath , self.HookAlways )
		self:InstallHook( "CanEditVariable" , self.HandleCanEditVariable , self.HookAlways )
		if self:GetSlotName() == "" then
			ErrorNoHalt( self:GetClass() .. " was spawned without a slotname!!!!. Defaulting to classname\n" )
			self:SetSlotName( self:GetClass() )
		end
		self:SetUseType( SIMPLE_USE )
		self:SetKey( BUTTON_CODE_NONE )
	else
		self:InstallHook( "PreDrawEffects" , self.DrawFirstPersonInternal , self.HookEquipped )
		self:InstallHook( "PostDrawViewModel" , self.DrawViewModelInternal , self.HookEquipped )
		self:InstallHook( "PostPlayerDraw" , self.DrawOnPlayer , self.HookEquipped )
		self:InstallHook( "NotifyShouldTransmit" , self.HandleFullPacketUpdate , self.HookAlways )
		language.Add( self:GetClass() , self.PrintName )
		language.Add( "dropped_"..self:GetClass() , "Dropped "..self.PrintName )

		self.wasOnEmergencyCooldown = false
		self.wasOnJumppackCooldown = false
		self.wasJetpackRefueling = false
	end

	self:SetLandingEffectTime(0)
	self:SetEmergencyCooldownEnd(0)
	self:SetIsEmergencyBraking(false)
	self.EmergencyCooldownDuration = 5
end

local function routedToOwner(pack, event, group)
	return SERVER and PPIntegration.PlayerHooks[event]
		and (group == pack.HookEquipped or group == pack.HookEquippedPrediction)
end

local setControllerRemovalHook
if SERVER then
	PP_UtilityPackControllerHooks = PP_UtilityPackControllerHooks or setmetatable({}, {__mode = "k"})
	local handlers = PP_UtilityPackControllerHooks
	local hookID = "PP.Equipment.PackControllerRemoved"
	local function controllerRemoved(ent)
		if not IsValid(ent) or not ent:IsPlayer() then return end
		for pack, callback in pairs(handlers) do
			if IsValid(pack) then callback(pack, ent) end
		end
	end
	function setControllerRemovalHook(pack, callback)
		if callback then
			if not next(handlers) then hook.Add("EntityRemoved", hookID, controllerRemoved) end
			handlers[pack] = callback
		elseif handlers[pack] then
			handlers[pack] = nil
			if not next(handlers) then hook.Remove("EntityRemoved", hookID) end
		end
	end
	if next(handlers) then hook.Add("EntityRemoved", hookID, controllerRemoved) end
end

local function updatePackHook(event, pack, group, callback)
	if SERVER and event == "EntityRemoved" then
		if callback and callback == defaultControllerRemoved and pack.IsCarriedBy == defaultIsCarriedBy
			and group == pack.HookAlways and isSpectrePack(pack) then
			hook.Remove(event, pack)
			setControllerRemovalHook(pack, callback)
			return
		end
		setControllerRemovalHook(pack, nil)
	end
	if callback then hook.Add(event, pack, callback) else hook.Remove(event, pack) end
end

local function refreshOptionalPackHooks(pack, groups, states, prediction, equipped)
	local predictedHooks = states[prediction] and groups[prediction]
	local equippedHooks = states[equipped] and groups[equipped]
	local start = predictedHooks and predictedHooks.StartCommand or equippedHooks and equippedHooks.StartCommand
	local animation = predictedHooks and predictedHooks.DoAnimationEvent or equippedHooks and equippedHooks.DoAnimationEvent
	PPIntegration.SetOptionalPackHooks(pack,
		start and (start ~= defaultStartCommand or pack.PredictedStartCommand ~= emptyPackCallback),
		animation and (animation ~= defaultAnimationEvent or pack.HandleAnimationEventOverride ~= emptyPackCallback))
end

function ENT:InstallHook( hookname , handler , hooktype )
	if self.HandledHooks[hooktype] == nil then hooktype = self.HookAlways end
	self.HandledHooks[hooktype][hookname] = handler
	if hooktype == self.HookCallback then
		self:AddCallback(hookname, handler)
	elseif self.PPHookStates[hooktype] and not routedToOwner(self, hookname, hooktype) then
		updatePackHook(hookname, self, hooktype, handler)
	elseif SERVER and (hookname == "StartCommand" or hookname == "DoAnimationEvent") and self.PPHookStates then
		refreshOptionalPackHooks(self, self.HandledHooks, self.PPHookStates, self.HookEquippedPrediction, self.HookEquipped)
	end
end

function ENT:HandleHooks(cleanup, carrier, proof)
	local groups = self.HandledHooks
	if not groups then return end
	local states = self.PPHookStates
	local callback, equipped, predicted = self.HookCallback, self.HookEquipped, self.HookEquippedPrediction
	if not states then
		states = {}
		self.PPHookStates = states
		for group, handlers in pairs(groups) do
			if group == callback then continue end
			for event in pairs(handlers) do updatePackHook(event, self, group) end
		end
	end

	local controller
	local carried = false
	if SERVER and not cleanup then
		if proof==knownCarrier then controller,carried=carrier,true
		else
			controller = self:GetControllingPlayer()
			carried = self:IsCarriedBy(controller)
		end
	end
	local conditions = self.HookConditions
	local reusable = not cleanup
	for group, handlers in pairs(groups) do
		if group == callback then continue end
		local enabled = false
		if not cleanup then
			if SERVER and (group == equipped or group == predicted) then
				enabled = carried
			else
				local condition = conditions[group]
				enabled = condition(self) == true
				if condition ~= alwaysHookCondition then reusable = false end
			end
		end
		if states[group] == enabled then continue end
		reusable = false
		states[group] = enabled
		for event, handler in pairs(handlers) do
			if routedToOwner(self, event, group) then continue end
			updatePackHook(event, self, group, enabled and handler or nil)
		end
	end
	if SERVER then
		PPIntegration.SetPackOwner(self, carried and controller or nil)
		if carried then refreshOptionalPackHooks(self, groups, states, predicted, equipped) end
		if reusable then return carried end
	end
end

function ENT:IsCarried() return self:IsCarriedBy( self:GetControllingPlayer() ) end

local baseHandleHooks, baseIsCarried = ENT.HandleHooks, ENT.IsCarried

function ENT:Think(carrier, proof)
	local refresh = self.HandleHooks
	local carried
	if proof==knownCarrier then carried=refresh(self,nil,carrier,proof)
	else carried=refresh(self) end
	if SERVER then
		if self.AttachesToPlayer then
			local isCarried = self.IsCarried
			if carried == nil or refresh ~= baseHandleHooks or isCarried ~= baseIsCarried then
				carried = isCarried(self)
			end
			if carried and not self:IsAttached() then self:Remove( true ) end
		end
		self:SetBeingHeld( self:IsPlayerHolding() )
	else
		self:HandlePrediction()
		self:HandleButtonBind()
		if self.AllowLegacyUnequip then self:HandleContextMenuButton() end
		self:InternalHandleLoopingSounds()
		self:HandleCooldownSounds()
	end
	self:NextThink( CurTime() + engine.TickInterval() )
	return true
end
local baseThink = ENT.Think

if CLIENT then
	function ENT:HandleCooldownSounds()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local isEmergencyOnCooldown = CurTime() < self:GetEmergencyCooldownEnd()
		if self.wasOnEmergencyCooldown and not isEmergencyOnCooldown then
			ply:EmitSound("common/wpn_select.wav", 52, 100, 0.22)
		end
		self.wasOnEmergencyCooldown = isEmergencyOnCooldown

		if self:GetClass() == "jumppack_spectre" then
			local isJumppackOnCooldown = CurTime() < (self.GetNextUseTime and self:GetNextUseTime() or 0)
			if self.wasOnJumppackCooldown and not isJumppackOnCooldown then

				ply:EmitSound("ui/buttonrollover.wav", 52, 100, 0.22)
			end
			self.wasOnJumppackCooldown = isJumppackOnCooldown
		end

		if self:GetClass() == "jetpack_spectre" then
			local fuelFraction = self.GetFuelFraction and self:GetFuelFraction() or 1
			local exhaustedUntil = self.GetExhaustedUntil and self:GetExhaustedUntil() or 0
			local isRefueling = (fuelFraction < 1 or exhaustedUntil > 0) and not self:GetActive()
			if self.wasJetpackRefueling and not isRefueling and fuelFraction == 1 then

				ply:EmitSound("ui/buttonrollover.wav", 52, 100, 0.22)
			end
			self.wasJetpackRefueling = isRefueling
		end
	end
end

if SERVER then
	function ENT:AcceptInput( inputName, activator, called, data )
		if inputName == "Drop" then
			self:Drop( true )
			return true
		end
		if inputName == "SetSlotName" then
			if self:IsCarried() or not data or #data <= 1 or data == self:GetSlotName() then
				return false
			end
			self:SetSlotName( data )
			return true
		end
	end
	function ENT:KeyValue( key, value )
		if self:SetNetworkKeyValue( key, value ) then return end
	end
	function ENT:ChangeSlot( newslotname )
		local oldslotname = self:GetSlotName()
		if newslotname == oldslotname then return false end
		local ply = self:GetControllingPlayer()
		if IsValid( ply ) and IsValid( self.GetOnPlayer( ply , newslotname ) ) then return false end
		if IsValid( ply ) then
			self.SetOnPlayer( ply , oldslotname , NULL )
			self.SetOnPlayer( ply , newslotname , self )
		end
		self:SetSlotName( newslotname )
		return true
	end
	function ENT:SwapSlotWith( predent )
		local ply = self:GetControllingPlayer()
		if not self:IsCarriedBy( ply ) or not IsValid( predent ) or not predent.IsPredictedEnt
		or not predent:IsCarriedBy( ply ) then
			return false
		end
		local myslot = self:GetSlotName()
		local otherslot = predent:GetSlotName()
		self.SetOnPlayer( ply , otherslot , self )
		self.SetOnPlayer( ply , myslot , predent )
		self:SetSlotName( otherslot )
		predent:SetSlotName( myslot )
		return true
	end
	function ENT:Use( activator, caller, useType, value )
		if not self:Attach( activator ) then
			self:EmitPESound( "HL2Player.UseDeny" , 150 , nil , 1 , nil , nil , activator )
		end
	end
	function ENT:InitPhysics()
		if self:IsEFlagSet( EFL_KILLME ) then return end
		if self.ShouldLagCompensate then self:SetLagCompensated( true ) end
		self:DoInitPhysics()
		self:OnInitPhysics( self:GetPhysicsObject() )
	end
	function ENT:DoInitPhysics()
		self:PhysicsInit( SOLID_VPHYSICS )
		self:SetMoveType( MOVETYPE_VPHYSICS )
		self:SetSolid( SOLID_VPHYSICS )
		self:PhysWake()
	end
	function ENT:RemovePhysics()
		if self.AttachesToPlayer and self.ShouldLagCompensate then self:SetLagCompensated( false ) end
		self:OnRemovePhysics( self:GetPhysicsObject() )
		self:DoRemovePhysics()
	end
	function ENT:DoRemovePhysics()
		self:PhysicsDestroy()
		self:SetMoveType( MOVETYPE_NONE )
		self:SetSolid( SOLID_NONE )
	end
	function ENT:OnAttach( ply , forced ) end
	function ENT:CanAttach( ply ) end
	function ENT:OnDrop( ply , forced ) end
	function ENT:CanDrop( ply ) end
	function ENT:OnInitPhysics( physobj ) end
	function ENT:OnRemovePhysics( physobj ) end
	function ENT:Attach( activator , forced )
		if not IsValid( activator ) or not activator:IsPlayer() then return false end
		if forced then
			local current = self.GetOnPlayer( activator, self:GetSlotName() )
			if IsValid( current ) and current ~= self then

				self.SetOnPlayer( activator, self:GetSlotName(), NULL )
				current:Remove()
			end
		end
		if self:IsCarried() or IsValid( self.GetOnPlayer( activator , self:GetSlotName() ) ) then return false end
		if not forced then
			local canattach = hook.Run( "PlayerCanPickupItem" , activator , self )
			local mycanattach = self:CanAttach( activator )
			if mycanattach == false then canattach = mycanattach end
			if canattach == false then return canattach end
		end
		if self.AttachesToPlayer then
			self:RemovePhysics()
			self:SetParent( activator )
			self:SetOwner( activator )
			local legacyVisibility = not nativePackVisibility(self)
			self:SetTransmitWithParent( legacyVisibility )
			self:SetNoDraw( legacyVisibility )
			self:AddEFlags( EFL_NO_PHYSCANNON_INTERACTION )
		end
		self:SendItemMessage( activator , false )
		self.SetOnPlayer( activator , self:GetSlotName() , self )
		self:SetControllingPlayer( activator )
		if self.SaveButtonToCvar then
			local plykey = self:GetControllingPlayerConVarKey()
			if self:IsKeyAllowed( plykey ) and plykey ~= self:GetKey() then self:SetKey( plykey ) end
		end
		self:SetKeyPressed( false )
		self:OnAttach( activator , forced )
		if IsValid(self) then self:HandleHooks() end
		return true
	end
	function ENT:Drop( forced )
		if not forced then
			local candrop = self:CanDrop( self:GetControllingPlayer() )
			if candrop == false then return candrop end
		end
		if self.AttachesToPlayer then
			self:SetParent( NULL )
			self:SetOwner( NULL )
			self:InitPhysics()
			self:SetTransmitWithParent( false )
			self:SetNoDraw( false )
			self:RemoveEFlags( EFL_NO_PHYSCANNON_INTERACTION )
		end
		if not forced and self:IsCarried() then self:SendItemMessage( self:GetControllingPlayer() , true ) end
		if self:IsCarried() then
			self:OnDrop( self:GetControllingPlayer() , forced )
			self.SetOnPlayer( self:GetControllingPlayer() , self:GetSlotName() , NULL )
		end
		if self:GetIsEmergencyBraking() then self:SetIsEmergencyBraking( false ) end
		self:SetControllingPlayer( NULL )
		self:HandleHooks()
		return true
	end
	function ENT:SendItemMessage( activator , dropped )
		if dropped == nil then dropped = false end
		if self.ShowPickupNotice and ( self:GetShouldPlayPickupSound() == nil or self:GetShouldPlayPickupSound() ) then
			if not dropped then self:EmitSound( "HL2Player.PickupWeapon", 52, 100, 0.22 )
			else self:EmitSound( "Weapon_Crowbar.Single", 52, 100, 0.22 ) end
			if not activator:IsPlayer() or not activator:IsBot() then
				net.Start( "pe_pickup" )
					net.WriteString( self:GetClass() )
					net.WriteBit( dropped )
				net.Send( activator )
			end
		end
	end
	function ENT:OnControllerRemoved( ent )
		if self:IsCarriedBy( ent ) then self:Remove( true ) end
	end
	defaultControllerRemoved = ENT.OnControllerRemoved
	function ENT:OnControllerDeath( ply )
		if self.DropOnDeath and self:IsCarriedBy( ply ) then self:Remove( true ) end
	end
	function ENT:HandleCanEditVariable( ent , ply , key , val , editor )
		if ent == self then
			local allow = self:CanPlayerEditVariable( ply , key , val , editor )
			if key == "Key" then
				local btn = tonumber( val )
				if btn and not self:IsKeyAllowed( btn ) then allow = false end
			end
			if key == "Key" and allow == nil then allow = self:CanEditKey( ply , val , editor ) end
			if allow ~= nil then return allow end
		end
	end
	function ENT:CanEditKey( ply , val , editor ) return self:IsCarriedBy( ply ) or not self:IsCarried() end
	function ENT:CanPlayerEditVariable( ply , key , val , editor ) end
	function ENT:HandleEntityVisibility( ply , viewent )
		if not self.AttachesToPlayer and self ~= viewent and self:IsCarriedBy( ply ) then AddOriginToPVS( self:GetPos() ) end
		if self.DontTransmitToOthers and not game.SinglePlayer() then
			local shouldpreventtransmit = false
			if self:IsCarried() then shouldpreventtransmit = not self:IsCarriedBy( ply , true ) end
			self:SetPreventTransmit( ply , shouldpreventtransmit )
		end
	end
	defaultVisibility = ENT.HandleEntityVisibility
else
	function ENT:GetConVar()
		if self.ConfigurableConVar and self.ConfigurableConVar:GetName() ~= self:GetConVarName() then self.ConfigurableConVar = nil end
		if not self.ConfigurableConVar then
			self.ConfigurableConVar = CreateConVar( self:GetConVarName() , self:GetKey() , FCVAR_ARCHIVE + FCVAR_USERINFO , "Configures the key for "..self:GetSlotName().. " , created by "..self:GetClass() )
		end
		return self.ConfigurableConVar
	end
	function ENT:InternalHandleLoopingSounds( calledinprediction )
		local controller = self:GetControllingPlayer()
		if IsValid(controller) and PPIntegration.IsPropulsionBlocked(controller, self) then
			if self.JetpackSound and self.JetpackSound:IsPlaying() then self.JetpackSound:Stop() end
			return
		end
		if calledinprediction and not IsFirstTimePredicted() then return end
		if game.SinglePlayer() or not self:IsCarried() or not self:IsCarriedByLocalPlayer() or ( self:IsCarriedByLocalPlayer() and calledinprediction ) then
			self:HandleLoopingSounds()
		end
	end
	function ENT:HandleLoopingSounds() end
	function ENT:IsCarriedByLocalPlayer( checkspectator ) return self:IsCarriedBy( LocalPlayer() , checkspectator ) end
	function ENT:ShouldDrawLocalPlayer( checkspectator )
		if checkspectator then
			if LocalPlayer():GetObserverMode() == OBS_MODE_IN_EYE and IsValid( LocalPlayer():GetObserverTarget() ) then
				if LocalPlayer():GetObserverTarget():IsPlayer() then
					return LocalPlayer():GetObserverTarget():ShouldDrawLocalPlayer()
				end
				return false
			end
		end
		return LocalPlayer():ShouldDrawLocalPlayer()
	end
	function ENT:HandleFullPacketUpdate( ent , shouldtransmit )
		if ent == self and shouldtransmit then self:HandlePrediction() end
	end
	function ENT:HandlePrediction()
		local carried = self:IsCarriedByLocalPlayer()
		if self:GetBeingHeld() or game.SinglePlayer() then return end
		if self:GetPredictable() ~= carried then self:SetPredictable( carried ) end
	end
	function ENT:HandleButtonBind()
		if self.SaveButtonToCvar then
			local mykey = self:GetKey()
			local cv = self:GetConVar()
			if cv then
				if ( mykey ~= cv:GetInt() and self:IsKeyAllowed( mykey ) ) then cv:SetInt( mykey ) end
			end
		end
	end
	function ENT:CreateContextMenuButton( iconlayout )
		local button = iconlayout:Add( "DPredEnt" )
		button:SetSize( 80 , 80 )
		button:SetClassName( self.PrintName , self:GetSlotName() )
		button:SetIcon(self:GetClass()=="jumppack_spectre" and "jump" or "fuel")
        button.PPValid=function() return IsValid(self) and self.IsPredictedEnt end
        button.PPDrop=function() RunConsoleCommand("pe_drop",button:GetSpawnName() or "") end
        button.PPContext=function() if IsValid(self) then properties.OpenEntityMenu(self) end end
		button:SetPredEnt( self )
	end
	function ENT:GetContextMenuButton( iconlayout )
		local contextbutton = nil
		for i = 0 , iconlayout:ChildCount() do
			local child = iconlayout:GetChild( i )
			if IsValid( child ) and child:GetName() == "DPredEnt" and child:GetSpawnName() == self:GetSlotName() and child:GetPredEnt() == self then
				contextbutton = child
				break
			end
		end
		return contextbutton
	end
	function ENT:RemoveContextMenuButton( iconlayout , buttonpanel )
		if IsValid( buttonpanel ) then buttonpanel:Remove() end
	end
	function ENT:GetContextMenuLayout()
		if not IsValid( g_ContextMenu ) then return end
		local iconlayout = nil
		for i = 0 , g_ContextMenu:ChildCount() do
			local child = g_ContextMenu:GetChild( i )
			if IsValid( child ) and child:GetName() == "DIconLayout" then
				iconlayout = child
				break
			end
		end
		return iconlayout
	end
	function ENT:HandleContextMenuButton( docleanup )
		local iconlayout = self:GetContextMenuLayout()
		if not IsValid( iconlayout ) then return end
		local buttonpanel = self:GetContextMenuButton( iconlayout )
		if IsValid( buttonpanel ) and ( not self:IsCarriedByLocalPlayer() or docleanup )then
			self:RemoveContextMenuButton( iconlayout , buttonpanel )
			iconlayout:InvalidateLayout()
		end
		if not IsValid( buttonpanel ) and self:IsCarriedByLocalPlayer() then
			self:CreateContextMenuButton( iconlayout )
			iconlayout:InvalidateLayout()
		end
	end
	function ENT:DrawFirstPersonInternal()
		if self.AttachesToPlayer and self:IsCarriedByLocalPlayer( true ) and not self:ShouldDrawLocalPlayer( true ) then
			local fov = nil
			cam.Start3D( nil , nil , fov , nil , nil , nil , nil , 1 , -1 )
				render.DepthRange( 0 , 0.1 )
					self:DrawFirstPerson( self:GetControllingPlayer() )
				render.DepthRange( 0 , 1 )
			cam.End3D()
		end
	end
	function ENT:DrawViewModelInternal( vm , ply , wpn )
		if self.AttachesToPlayer and self:IsCarriedBy( ply , true ) then self:DrawOnViewModel( ply , vm , ply:GetHands() ) end
	end
	function ENT:DrawFirstPerson( ply ) end
	function ENT:DrawOnViewModel( ply , vm , hands ) end
	function ENT:DrawOnPlayer( ply , flags )
		if not self:IsCarriedBy(ply) then return end
		if isSpectrePack(self) and not self:GetNoDraw() then return end
		if ply == LocalPlayer() and not self:ShouldDrawLocalPlayer( true ) then return end
		if IsValid(ply) and ply:GetMoveType() == MOVETYPE_NOCLIP then return end
		if IsValid(ply) and ply:GetNWBool("PP_VJ_Possessing", false) then return end
		self:DrawModel( flags )
	end
	function ENT:Draw( flags )
		if self:IsCarriedByLocalPlayer( true ) and not self:ShouldDrawLocalPlayer( true ) then return end
		local carrier = self:GetControllingPlayer()
		if IsValid(carrier) and carrier:GetMoveType() == MOVETYPE_NOCLIP then return end
		if IsValid(carrier) and carrier:GetNWBool("PP_VJ_Possessing", false) then return end
		local pos , ang = self:GetCustomParentOrigin()
		if pos and ang then
			self:SetPos( pos )
			self:SetAngles( ang )
			self:SetupBones()
		end
		self:DrawModel( flags )
	end
end

function ENT.SetOnPlayer( ply , slot , ent ) ply:SetNW2Entity( slot , ent ) end
function ENT.GetOnPlayer( ply , slot ) return ply:GetNW2Entity( slot ) end
local baseGetOnPlayer = ENT.GetOnPlayer
function ENT:IsAttached()
	local ply = self:GetControllingPlayer()
	return self:GetOwner() == ply and self:GetParent() == ply
end
function ENT:IsCarriedBy( ply , checkspectator )
	if not IsValid(ply) then return false end
	if checkspectator and ply:GetObserverMode() ~= OBS_MODE_NONE then return self:IsCarriedBy( ply:GetObserverTarget() ) end
	return ply == self:GetControllingPlayer() and self.GetOnPlayer(ply, self:GetSlotName()) == self
end
defaultIsCarriedBy = ENT.IsCarriedBy
function ENT:IsKeyDown() return self:GetKeyPressed() end
function ENT:IsValidButton( btn ) return btn > BUTTON_CODE_NONE and btn < BUTTON_CODE_COUNT end
function ENT:IsKeyboardButton( btn ) return btn > KEY_FIRST and btn < KEY_COUNT end
function ENT:IsMouseButton( btn ) return btn >= MOUSE_FIRST and btn < MOUSE_LAST end
function ENT:IsJoystickButton( btn ) return btn >= JOYSTICK_FIRST and btn < JOYSTICK_LAST end
function ENT:IsKeyAllowed( btn )
	if bit.band( self.KeyAllowedFlags , self.KeyAllowedKeyboard ) == 0 and self:IsKeyboardButton( btn ) then return false end
	if bit.band( self.KeyAllowedFlags , self.KeyAllowedMouse ) == 0 and self:IsMouseButton( btn ) then return false end
	if bit.band( self.KeyAllowedFlags , self.KeyAllowedJoystick ) == 0 and self:IsJoystickButton( btn ) then return false end
	return self:IsValidButton( btn )
end
function ENT:GetConVarName() return "prdent_key_"..self:GetSlotName() end
function ENT:GetControllingPlayerConVarKey()
	local defaultkey = BUTTON_CODE_NONE
	if self:IsCarried() then
		if SERVER then return self:GetControllingPlayer():GetInfoNum( self:GetConVarName() , defaultkey )
		else
			local cv = self:GetConVar()
			if cv then return cv:GetInt() end
		end
	end
	return defaultkey
end
function ENT:HandleCalcMainActivity( ply , velocity )
	local handler = self.HandleMainActivityOverride
	if handler ~= emptyPackCallback and self:IsCarriedBy( ply ) then
		local calcideal , calcseqovr = handler( self , ply , velocity )
		if calcideal and calcseqovr then return calcideal , calcseqovr end
	end
end
function ENT:HandleUpdateAnimation( ply, velocity, maxseqgroundspeed )
	local handler = self.HandleUpdateAnimationOverride
	if handler ~= emptyPackCallback and self:IsCarriedBy( ply ) then
		if handler( self , ply , velocity , maxseqgroundspeed ) then return true end
	end
end
function ENT:HandleAnimationEvent( ply, event, data )
	local handler = self.HandleAnimationEventOverride
	if handler ~= emptyPackCallback and self:IsCarriedBy( ply ) then
		if handler( self , ply , event , data ) then return ACT_INVALID end
	end
end
defaultAnimationEvent = ENT.HandleAnimationEvent
ENT.HandleMainActivityOverride = emptyPackCallback
ENT.HandleUpdateAnimationOverride = emptyPackCallback
ENT.HandleAnimationEventOverride = emptyPackCallback
function ENT:HandlePredictedStartCommand( ply , cmd )
	local handler = self.PredictedStartCommand
	if handler ~= emptyPackCallback and self:IsCarriedBy( ply ) then handler( self , ply , cmd ) end
end
defaultStartCommand = ENT.HandlePredictedStartCommand
function ENT:HandlePlayerButtonDown( ply , btn )
	if self:IsCarriedBy( ply ) then self:HandlePlayerButtonInternal( ply , btn , true ) end
end
function ENT:HandlePlayerButtonUp( ply , btn )
	if self:IsCarriedBy( ply ) then self:HandlePlayerButtonInternal( ply , btn , false ) end
end
function ENT:HandlePlayerButtonInternal( ply , btn , pressed )
	local mykey = self:GetKey()
	if self:IsKeyAllowed( mykey ) and btn == mykey then self:SetKeyPressed( pressed ) end
	self:PredictedPlayerButtonPress( ply , btn , pressed )
end

function ENT:ClearPropulsionEffects()
	if self.GetActive and self:GetActive() then self:SetActive(false) end
	if self:GetIsEmergencyBraking() then self:SetIsEmergencyBraking(false) end
	if self:GetLandingEffectTime() > 0 then self:SetLandingEffectTime(0) end
	if self.GetDoGroundSlam and self:GetDoGroundSlam() then self:SetDoGroundSlam(false) end
	if self.GetRemoveGravity and self:GetRemoveGravity() then self:SetRemoveGravity(false) end
	if self.JumpReleasedInAir then self.JumpReleasedInAir = false end
end

local brakeGravity = GetConVar("sv_gravity")
local footMins, footMaxs = Vector(-14, -14, 0), Vector(14, 14, 4)
local touchSpeed = 150

-- Freiner la vitesse qui sera réellement consommée par le mouvement Source.
-- La poussée normale du sac a déjà été appliquée, les composantes X/Y sont conservées.
local function brakeBeforeLanding(self, ply, mv)
	local braking = self:GetIsEmergencyBraking()
	if not braking and (ply:OnGround() or CurTime() < self:GetEmergencyCooldownEnd()) then return end
	local vel = mv:GetVelocity()
	local speed = -vel.z
	if not braking and speed <= 500 then return end
	if speed <= 0 or ply:OnGround() or not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK
		or ply:WaterLevel() > 0 or ply:InVehicle() then
		if braking then self:SetIsEmergencyBraking(false) end
		return
	end

	local dt = engine.TickInterval()
	local reach = (speed + touchSpeed) * .45 + speed * dt * 2 + 20
	local origin = ply:GetPos()
	local probe = self.PPLandingProbe
	if not probe or probe.filter[1] ~= ply then
		probe = {mins=footMins, maxs=footMaxs, filter={ply, self}, mask=MASK_PLAYERSOLID,
			collisiongroup=COLLISION_GROUP_PLAYER_MOVEMENT, endpos=Vector(), output={}}
		self.PPLandingProbe = probe
	end
	probe.start = origin
	probe.endpos:SetUnpacked(origin.x, origin.y, origin.z - reach)
	local tr = util.TraceHull(probe)
	if not tr.Hit or tr.StartSolid or tr.HitSky or tr.HitNormal.z < .55 then
		-- Le joueur peut avoir dépassé une corniche.
		if braking then self:SetIsEmergencyBraking(false) end
		return
	end

	if not braking then
		self:SetIsEmergencyBraking(true)
		self:SetEmergencyCooldownEnd(CurTime() + 2 + (self.EmergencyCooldownDuration or 5))
		self:EmitPESound("Airboat.EngineStop", nil, 100, 0.7, nil, true)
	end
	if speed < touchSpeed then return end
	local gravityScale = ply:GetGravity()
	local gravity = brakeGravity:GetFloat() * (gravityScale > 0 and gravityScale or 1)
	local distance = math.max(1, origin.z - tr.HitPos.z - 22)
	local deceleration = (speed * speed - touchSpeed * touchSpeed) / (2 * distance)
	local nextSpeed = math.max(touchSpeed, speed - deceleration * dt)
	vel.z = -math.max(1, nextSpeed - gravity * dt)
	mv:SetVelocity(vel)
end

function ENT:HandlePredictedSetupMove( ply , mv , cmd )
	if self:IsCarriedBy( ply ) then
		if PPIntegration.IsPropulsionBlocked(ply, self) then
			self:ClearPropulsionEffects()
			if self.HandleFuel then self:HandleFuel(true) end
			return
		end
		local handled = self:PredictedSetupMove( ply , mv , cmd )
		brakeBeforeLanding(self, ply, mv)
		if PPArmoryFlight and not ply.PP_SupportInFlight and (self:GetActive() or self:GetIsEmergencyBraking()) then
			PPArmoryFlight.Begin(ply, mv, cmd)
		end
		if handled then return true end
	end
end

function ENT:HandlePredictedMove( ply , mv )
	local handler = self.PredictedMove
	if handler ~= emptyPackCallback and self:IsCarriedBy( ply ) then
		if PPIntegration.IsPropulsionBlocked(ply, self) then return end
		if handler( self , ply , mv ) then return true end
	end
end

function ENT:HandlePredictedThink( ply , mv )
	if self:IsCarriedBy( ply ) then
		if SERVER and ply:OnGround() and self.PredictedThink == emptyPackCallback
			and not self:GetIsEmergencyBraking() then return end
		if CLIENT then self:InternalHandleLoopingSounds( true ) end
		if PPIntegration.IsPropulsionBlocked(ply, self) then return end

		self:PredictedThink( ply , mv )
	end
end
function ENT:HandlePredictedFinishMove( ply , mv )
	local handler = self.PredictedFinishMove
	if handler ~= emptyPackCallback and self:IsCarriedBy( ply ) then
		if PPIntegration.IsPropulsionBlocked(ply, self) then return end
		if handler( self , ply , mv ) then return true end
	end
end

function ENT:HandlePredictedHitGround( ply , inwater , onfloater , speed )
	if self:IsCarriedBy( ply ) then
		if PPIntegration.IsPropulsionBlocked(ply, self) then
			self:ClearPropulsionEffects()
			return
		end
		local wasBraking = self:GetIsEmergencyBraking()
		if wasBraking then
			self:SetIsEmergencyBraking(false)

			local cooldownDuration = self.EmergencyCooldownDuration or 5
			self:SetEmergencyCooldownEnd(CurTime() + cooldownDuration)

			self:SetLandingEffectTime(CurTime() + 0.5)

			local effect = EffectData()
			effect:SetEntity( ply )
			effect:SetOrigin( ply:WorldSpaceCenter() )
			effect:SetScale( 128 )
			util.Effect( "ThumperDust" , effect , true )
			ply:AnimRestartGesture( GESTURE_SLOT_JUMP, ACT_LAND, true )

			return true
		end

		local isJetpack = self.GetDoGroundSlam
		local doGroundSlam = isJetpack and self:GetDoGroundSlam()
		if isJetpack then self:SetDoGroundSlam(false) end
		if doGroundSlam and speed > 500 then
			if self.PredictedHitGround then
				return self:PredictedHitGround(ply, inwater, onfloater, speed, true)
			end
		end

		if self.PredictedHitGround then
			return self:PredictedHitGround(ply, inwater, onfloater, speed, false)
		end
	end
end

ENT.PredictedStartCommand = emptyPackCallback
function ENT:PredictedPlayerButtonPress( ply , btn , pressed ) end
function ENT:PredictedSetupMove( ply , mv , cmd ) end
ENT.PredictedMove = emptyPackCallback
ENT.PredictedThink = emptyPackCallback
ENT.PredictedFinishMove = emptyPackCallback
function ENT:PredictedHitGround( ply , inwater , onfloater , speed, isGroundSlam ) end

local movedatameta = FindMetaTable( "CMoveData" )
local emptyvalues = {
	[TYPE_VECTOR] = vector_origin * 1,
	[TYPE_ANGLE] = angle_zero * 1,
	[TYPE_NUMBER] = 0,
	[TYPE_ENTITY] = NULL,
}
local methods = {}
for i , v in pairs( movedatameta ) do
	local functionname = i
	if functionname:find( "^Get" ) then
		local functionnamestripped = functionname:gsub( "^Get" , "" )
		local setter = movedatameta["Set"..functionnamestripped]
		if setter then methods[#methods + 1] = functionnamestripped end
	end
end
function ENT:BackupMoveData( mv )
	if not mv or not movedatameta then return end
	local sv = {}
	for i , v in pairs( methods ) do
		local getter = movedatameta["Get"..v]
		local setter = movedatameta["Set"..v]
		local backupvalue = getter( mv )
		sv[v] = backupvalue
		if emptyvalues[TypeID( backupvalue )] ~= nil then setter( mv , emptyvalues[TypeID( backupvalue )] ) end
	end
	return sv
end
function ENT:RestoreMoveData( mv , sv )
	if not mv or not sv or not movedatameta then return end
	for i , v in pairs( sv ) do
		local setter = movedatameta["Set"..i]
		if setter then setter( mv , v ) end
	end
end
local function getAttachedOrigin(self, ply)
	if CLIENT and self:IsCarriedByLocalPlayer( true ) and not self:ShouldDrawLocalPlayer( true ) then
		ply:SetupBones()
	end
	local boneid = ply:LookupBone( self.AttachmentInfo.BoneName )
	if not boneid then return end
	local matrix = ply:GetBoneMatrix( boneid )
	if not matrix then return end
	return LocalToWorld( self.AttachmentInfo.OffsetVec , self.AttachmentInfo.OffsetAng , matrix:GetTranslation() , matrix:GetAngles() )
end
function ENT:GetCustomParentOrigin()
	if not self.AttachmentInfo then return end
	local ply = self:GetControllingPlayer()
	if not self:IsCarriedBy( ply ) then return end
	return getAttachedOrigin(self, ply)
end
local baseGetCustomParentOrigin, baseIsCarriedBy = ENT.GetCustomParentOrigin, ENT.IsCarriedBy

if SERVER then
	function ENT:ThinkWithCarrier(base, droppedThink)
		local readers=carrierReaders[self]
		local isCarried=self.IsCarried
		local carried
		if readers and isCarried == baseIsCarried and self.IsCarriedBy == baseIsCarriedBy
			and self.GetControllingPlayer == readers[1] then
			local owner = readers[1](self)
			if IsValid(owner) then
				local canShare = base.Think == baseThink and self.HandleHooks == baseHandleHooks
					and self.GetOnPlayer == baseGetOnPlayer and self.GetSlotName == readers[2]
					and defaultGetNW2Entity and owner.GetNW2Entity == defaultGetNW2Entity
				carried = baseIsCarriedBy(self, owner)
				if carried and canShare then return baseThink(self, owner, knownCarrier) end
			end
		else
			carried=isCarried(self)
		end
		if not carried then droppedThink(self) end
		return base.Think(self)
	end
end

function ENT:CalcAbsolutePosition( pos , ang )
	if not self.AttachesToPlayer then return end
	local isCarried = self.IsCarried
	if not isCarried(self) then return end
	local origin = self.GetCustomParentOrigin
	if origin ~= baseGetCustomParentOrigin or isCarried ~= baseIsCarried or self.IsCarriedBy ~= baseIsCarriedBy then
		return origin(self)
	end
	if not self.AttachmentInfo then return end
	return getAttachedOrigin(self, self:GetControllingPlayer())
end
function ENT:EmitPESound( soundname , level , pitch , volume , chan , predicted , activator , worldpos )
	if IsValid( activator ) and not activator:IsPlayer() then activator = NULL end
	if not level then level = 75 end
	if not pitch then pitch = 100 end
	if not volume then volume = 1 end
	if not chan then chan = CHAN_AUTO end
	if game.SinglePlayer() then predicted = false end
	if not worldpos then worldpos = vector_origin end
	if SERVER then
		local plys = RecipientFilter()
		if IsValid( activator ) and not predicted and not activator:IsBot() then
			plys:AddPlayer( activator )
		else
			plys:AddPVS( self:GetPos() )
			if predicted and IsValid( self:GetControllingPlayer() ) then
				plys:RemovePlayer( self:GetControllingPlayer() )
			end
		end
		if plys:GetCount() == 0 then return end
		net.Start( "pe_playsound" )
			net.WriteEntity( self )
			net.WriteString( soundname )
			net.WriteFloat( level )
			net.WriteFloat( pitch )
			net.WriteFloat( volume )
			net.WriteUInt( chan , 8 )
			net.WriteVector( worldpos )
		net.Send( plys )
	else
		if ( predicted and IsFirstTimePredicted() ) or not predicted then
			if worldpos and worldpos ~= vector_origin then
				sound.Play( soundname, worldpos, level, pitch , volume )
			else
				self:EmitSound( soundname , level , pitch , volume , chan )
			end
		end
	end
end
function ENT:OnRemove()
	if SERVER and self:IsCarried() then
		local ply = self:GetControllingPlayer()
		if IsValid( ply ) and self.GetOnPlayer( ply, self:GetSlotName() ) == self then
			self.SetOnPlayer( ply, self:GetSlotName(), NULL )
		end
		self:SetControllingPlayer( NULL )
	end
	if CLIENT then self:HandleContextMenuButton( true ) end
	self:HandleHooks( true )
end

if SERVER then
	util.AddNetworkString( "pe_pickup" )
	util.AddNetworkString( "pe_playsound" )
else
	language.Add( "invalid_entity" , "Invalid Entity" )
	language.Add( "dropped_invalid_entity" , "Dropped Invalid Entity" )
	net.Receive( "pe_pickup" , function( len )
		local str = net.ReadString() or "invalid_entity"
		local dropped = tobool( net.ReadBit() )
		if dropped then str = "dropped_" .. str end
		gamemode.Call( "HUDItemPickedUp" , str )
	end)
	net.Receive( "pe_playsound" , function( len )
		local ent = net.ReadEntity()
		if not IsValid( ent ) or not ent.EmitPESound then return end
		local soundname = net.ReadString()
		local level = net.ReadFloat()
		local pitch = net.ReadFloat()
		local volume = net.ReadFloat()
		local chan = net.ReadUInt( 8 )
		local pos = net.ReadVector()
		ent:EmitPESound( soundname , level , pitch , volume , chan , false , NULL , pos )
	end)
    include("pp/equipment/modules/mobility/jetpack/cl_hud.lua")()
end

