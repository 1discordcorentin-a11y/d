-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/colour.lua
TOOL.Category = "Render"
TOOL.Name = "#tool.colour.name"

TOOL.ClientConVar[ "r" ] = 255
TOOL.ClientConVar[ "g" ] = 0
TOOL.ClientConVar[ "b" ] = 255
TOOL.ClientConVar[ "a" ] = 255
TOOL.Information = {
	{ name = 'left'},
}
blacklistsuka = {
["Models/effects/comball_tape"] = true,
["Models/effects/splodearc_sheet"] = true,
["models/props_combine/portalball001_sheet"] = true,
["models/props_combine/stasisfield_beam"] = true,
["Models/effects/comball_sphere"] = true
}

local function SetColour( Player, Entity, Data )

	if ( Data.Color ) then Entity:SetColor( Color( Data.Color.r, Data.Color.g, Data.Color.b, math.Clamp(Data.Color.a, 5, 255)) ) end

	if ( SERVER ) then
		duplicator.StoreEntityModifier( Entity, "colour", Data )
	end
	
end
duplicator.RegisterEntityModifier( "colour", SetColour )

function TOOL:LeftClick( trace )

	local ent = trace.Entity
	if blacklistsuka[ent:GetMaterial()] then return end
	if ( IsValid( ent.AttachedEntity ) ) then ent = ent.AttachedEntity end

	if IsValid( ent ) then -- The entity is valid and isn't worldspawn

		if ( CLIENT ) then return true end
	
		local r = self:GetClientNumber( "r", 0 )
		local g = self:GetClientNumber( "g", 0 )
		local b = self:GetClientNumber( "b", 0 )
		local a = self:GetClientNumber( "a", 0 )

		SetColour( self:GetOwner(), ent, { Color = Color( r, g, b, a )})

		return true
		
	end

end

function TOOL:RightClick( trace )

	local ent = trace.Entity
	if ( IsValid( ent.AttachedEntity ) ) then ent = ent.AttachedEntity end

	if IsValid( ent ) then -- The entity is valid and isn't worldspawn

		if ( CLIENT ) then return true end
	
		SetColour( self:GetOwner(), ent, { Color = Color( 255, 255, 255, 255 ), RenderMode = 0, RenderFX = 0 } )
		return true
	
	end
	
end

local ConVarsDefault = TOOL:BuildConVarList()

function TOOL.BuildCPanel( CPanel )
	CPanel:Help("#tool.colour.desc")
	Mixer = vgui.Create("DColorMixer", CPanel)
		Mixer:SetAlphaBar(false)
		Mixer:SetConVarR("colour_r")
		Mixer:SetConVarG("colour_g")
		Mixer:SetConVarB("colour_b")
		CPanel:AddItem(Mixer)
end
