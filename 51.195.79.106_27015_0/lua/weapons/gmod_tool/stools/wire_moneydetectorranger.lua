-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/wire_moneydetectorranger.lua
TOOL.Category   = "RP"
TOOL.Name       = "Money Detector Ranger"
TOOL.Command    = nil
TOOL.ConfigName = ""

if ( CLIENT ) then
	language.Add( "Tool.wire_moneydetectorranger.name", "Money Detector Ranger Tool (Wire)" )
	language.Add( "Tool.wire_moneydetectorranger.desc", "Spawns a Money Detector Ranger for use with Wire and DarkRP." )
	language.Add( "Tool.wire_moneydetectorranger.0", "Primary: Create/Update Ranger" )
	language.Add( "WireMoneydetectorRangerTool_range", "Range:" )
	language.Add( "WireMoneydetectorRangerTool_show_beam", "Show Beam" )
	language.Add( "sboxlimit_wire_moneydetectorrangers", "You've hit Money Detector Rangers limit!" )
	language.Add( "undone_wiremoneydetectorranger", "Undone Money Detector Ranger" )
end
if (SERVER) then
	CreateConVar('sbox_maxwire_moneydetectorrangers', 10)
end

TOOL.ClientConVar[ "range" ] = "1500"
TOOL.ClientConVar[ "show_beam" ] = "0"
TOOL.Model = "models/jaanus/wiretool/wiretool_range.mdl"
cleanup.Register( "wire_moneydetectorrangers" )

function TOOL:LeftClick( trace )
	if trace.Entity && trace.Entity:IsPlayer() then return false end
	if (CLIENT) then return true end
	local ply = self:GetOwner()
	local range        = self:GetClientNumber("range")
	local show_beam    = (self:GetClientNumber("show_beam") ~= 0)

	if ( trace.Entity:IsValid() && trace.Entity:GetClass() == "gmod_wire_moneydetectortrace" && trace.Entity.pl == ply ) then
		trace.Entity:Setup(range, show_beam)
		return true
	end

	if ( !self:GetSWEP():CheckLimit( "wire_moneydetectorrangers" ) ) then return false end
	if (not util.IsValidModel(self.Model)) then return false end
	if (not util.IsValidProp(self.Model)) then return false end
	local Ang = trace.HitNormal:Angle()
	Ang.pitch = Ang.pitch + 90
	local wire_moneydetectorranger = MakeWireMoneyDetectorRanger( ply, trace.HitPos, Ang, self.Model, range, show_beam)
	local min = wire_moneydetectorranger:OBBMins()
	wire_moneydetectorranger:SetPos( trace.HitPos - trace.HitNormal * min.z )
	local const = WireLib.Weld(wire_moneydetectorranger, trace.Entity, trace.PhysicsBone, true)

	undo.Create("WireMoneyDetectorRanger")
		undo.AddEntity( wire_moneydetectorranger )
		undo.AddEntity( const )
		undo.SetPlayer( ply )
	undo.Finish()
	ply:AddCleanup( "wire_moneydetectorrangers", wire_moneydetectorranger )

	return true
end

if (SERVER) then
	function MakeWireMoneyDetectorRanger(pl, Pos, Ang, model, range, show_beam, nocollide)
		if ( !pl:CheckLimit( "wire_moneydetectorrangers" ) ) then return false end
		local wire_moneydetectorranger = ents.Create( "gmod_wire_moneydetectortrace" )
		if (!wire_moneydetectorranger:IsValid()) then return false end
		wire_moneydetectorranger:SetAngles( Ang )
		wire_moneydetectorranger:SetPos( Pos )
		wire_moneydetectorranger:SetModel( Model(model or "models/jaanus/wiretool/wiretool_range.mdl") )
		wire_moneydetectorranger:Spawn()
		wire_moneydetectorranger:Setup( range, show_beam)
		wire_moneydetectorranger:SetPlayer( pl )
		if ( nocollide == true ) then wire_moneydetectorranger:GetPhysicsObject():EnableCollisions( false ) end
		wire_moneydetectorranger.pl	= pl
		wire_moneydetectorranger.nocollide = nocollide
		pl:AddCount( "wire_moneydetectorrangers", wire_moneydetectorranger )
		return wire_moneydetectorranger
	end
	duplicator.RegisterEntityClass("gmod_wire_moneydetectortrace", MakeWireMoneyDetectorRanger, "Pos", "Ang", "Model", "range", "show_beam", "nocollide")
end

function TOOL:UpdateGhostWireMoneyDetectorRanger( ent, player )
	if ( !ent ) then return end
	if ( !ent:IsValid() ) then return end
	local tr 	= utilx.GetPlayerTrace( player, player:GetCursorAimVector() )
	local trace 	= util.TraceLine( tr )
	if (!trace.Hit) then return end
	if (trace.Entity && trace.Entity:GetClass() == "gmod_wire_moneydetectortrace" || trace.Entity:IsPlayer()) then
		ent:SetNoDraw( true )
		return
	end
	local Ang = trace.HitNormal:Angle()
	Ang.pitch = Ang.pitch + 90
	local min = ent:OBBMins()
	ent:SetPos( trace.HitPos - trace.HitNormal * min.z )
	ent:SetAngles( Ang )
	ent:SetNoDraw( false )
end

function TOOL:Think()
	if (!self.GhostEntity || !self.GhostEntity:IsValid() || self.GhostEntity:GetModel() != self.Model ) then
		self:MakeGhostEntity( self.Model, Vector(0,0,0), Angle(0,0,0) )
	end
	--[[ self:UpdateGhostWireMoneyDetectorRanger( self.GhostEntity, self:GetOwner() )
	Disabled because spamming console with lua errors that nobody wants ]]--
end

function TOOL.BuildCPanel(panel)
	panel:AddControl("Header", { Text = "#Tool.wire_moneydetectorranger.name", Description = "#Tool.wire_moneydetectorranger.desc" })
	panel:AddControl("ComboBox", {
		Label = "#Presets",
		MenuButton = "1",
		Folder = "wire_moneydetectorranger",

		Options = {
			Default = {
				wire_ranger_range = "20",
			}
		},

		CVars = {
			[0] = "wire_moneydetectorranger_range",
		}
	})

	panel:AddControl("Slider", {
		Label = "#WireMoneyDetectorRangerTool_range",
		Type = "Float",
		Min = "1",
		Max = "1000",
		Command = "wire_moneydetectorranger_range"
	})

	panel:AddControl("CheckBox", {
		Label = "#WireMoneyDetectorRangerTool_show_beam",
		Command = "wire_moneydetectorranger_show_beam"
	})

end

