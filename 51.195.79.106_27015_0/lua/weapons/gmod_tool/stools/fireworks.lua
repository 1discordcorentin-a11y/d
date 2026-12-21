-- oink.industries
-- lua source: lua/weapons/gmod_tool/stools/fireworks.lua
if not (server.newyear or server.fireworks) then return end

AddCSLuaFile()

TOOL.Category		= 'Render'
TOOL.Name			= '#Fireworks'
TOOL.Command		= nil
TOOL.ConfigName		= nil

if(CLIENT) then
	
	language.Add( 'tool.fireworks.name', 'Fireworks' )
	language.Add( 'tool.fireworks.desc', 'Create fireworks' )
	language.Add( 'tool.fireworks.0', 'Click to spawn a firework' )

	language.Add( 'Undone_Firework', 'Undone Firework' )
	
	language.Add( 'Cleanup_fireworks', 'Fireworks' )
	language.Add( 'Cleaned_fireworks', 'Cleaned up all Fireworks' )
	language.Add( 'SBoxLimit_fireworks', 'You\'ve reached the Firework limit!' )
	
else

	CreateConVar('sbox_maxfireworks', 5)
	
	numpad.Register( 'StartFuseFirework', function(ply, fw)
		if !IsValid(fw) then return end
		fw:StartFuse()
	end)

end

cleanup.Register( 'fireworks' )

TOOL.ClientConVar[ 'rand' ] = 0

TOOL.ClientConVar[ 'r' ] = 0
TOOL.ClientConVar[ 'g' ] = 255
TOOL.ClientConVar[ 'b' ] = 0

TOOL.ClientConVar[ 'flame_r' ] = 255
TOOL.ClientConVar[ 'flame_g' ] = 165
TOOL.ClientConVar[ 'flame_b' ] = 0

TOOL.ClientConVar[ 'fusetime' ] = 2
TOOL.ClientConVar[ 'scale' ] = 1
TOOL.ClientConVar[ 'autounfreeze' ]	= 1
TOOL.ClientConVar[ 'explodetime' ]	= 0
TOOL.ClientConVar[ 'damageexplode' ]	= 0
TOOL.ClientConVar[ 'collisionexplode' ]	= 1
TOOL.ClientConVar[ 'trajectoryrand' ]	= 5
TOOL.ClientConVar[ 'blastdamage' ]	= 0
TOOL.ClientConVar[ 'key' ]	= 65
TOOL.ClientConVar[ 'lightonuse' ]	= 1


local function MakeFirework( pl, Ang, Pos, Col, FuseTime, FWScale, AutoUnfreeze, ExplodeTime, FlameColor, DamageExplode, CollisionExplode, TrajectoryRand, BlastDamage, Key, LightOnUse )

	if ( !pl:CheckLimit( 'fireworks' ) ) then return false end

	local Firework = ents.Create( 'sent_firework' )
	if !Firework:IsValid() then return false end
	
	Firework:SetAngles( Ang )
	Firework:SetPos( Pos )
	Firework:SetupData( Col, FuseTime, FWScale, AutoUnfreeze, ExplodeTime, FlameColor, DamageExplode, CollisionExplode, TrajectoryRand, BlastDamage, Key, LightOnUse )
	Firework.pl = pl
	Firework:Spawn()

	local Phys = Firework:GetPhysicsObject()
	
	if Phys:IsValid() then

		Phys:EnableMotion( false )
		
	end
	
	numpad.OnDown(pl, Key, "StartFuseFirework", Firework)
	
	pl:AddCount( 'fireworks', Firework )
	pl:AddCleanup( 'fireworks', Firework )
	
	//DoPropSpawnedEffect( Firework ) // This looks terribad with the new spawn effect.

	return Firework

end

duplicator.RegisterEntityClass( 'sent_firework', MakeFirework, 'Ang', 'Pos', 'Col', 'FuseTime', 'FWScale', 'AutoUnfreeze', 'ExplodeTime', 'FlameColor', 'DamageExplode', 'CollisionExplode', 'TrajectoryRand', 'BlastDamage', 'Key', 'LightOnUse' )

function TOOL:LeftClick( trace )

	if ( trace.Entity and trace.Entity:IsPlayer() ) then return false end
	if (CLIENT) then return true end
	
	local ply = self:GetOwner()
	local Ang = trace.HitNormal:Angle() + Angle( 90, 0, 0 )
	
	
	local rand	= self:GetClientNumber( 'rand', 0 ) == 1
	
	
	local r		= self:GetClientNumber( 'r', 255 )
	local g		= self:GetClientNumber( 'g', 0 )
	local b		= self:GetClientNumber( 'b', 0 )
	
	local flame_r		= self:GetClientNumber( 'flame_r', 255 )
	local flame_g		= self:GetClientNumber( 'flame_g', 165 )
	local flame_b		= self:GetClientNumber( 'flame_b', 0 )
	
	if rand then
		local ExplosionCol = HSVToColor( math.Rand(0,360), math.Rand( 0.9, 1 ), math.Rand( 0.75, 1 ) )
		
		r	= ExplosionCol.r
		g	= ExplosionCol.g
		b	= ExplosionCol.b
		
		local FlameCol = HSVToColor( math.Rand(0,360), math.Rand( 0.9, 1 ), math.Rand( 0.75, 1 ) )
		
		flame_r	= FlameCol.r
		flame_g	= FlameCol.g
		flame_b	= FlameCol.b
	end
	
	local key			= self:GetClientNumber("key")
	
	local FuseTime			=		self:GetClientNumber( 'fusetime', 2 )
	local ExplodeTime		=		self:GetClientNumber( 'explodetime', 0 )
	local Scale				=		math.Clamp( self:GetClientNumber( 'scale', 1 ), 0.1, 3 )
	local Col				=		Color( r, g, b )
	local FlameColor		=		Vector( flame_r, flame_g, flame_b )
	local AutoUnfreeze		=		self:GetClientNumber( 'autounfreeze' ) == 1
	local DamageExplode		=		self:GetClientNumber( 'damageexplode' ) == 1
	local CollisionExplode	=		self:GetClientNumber( 'collisionexplode' ) == 1
	local TrajectoryRand	=		math.Clamp( self:GetClientNumber( 'trajectoryrand', 10 ), 0, 30 )
	local BlastDamage		=		self:GetClientNumber( 'blastdamage' ) == 1
	local LightOnUse		=		self:GetClientNumber( 'lightonuse' ) == 1

	if ( trace.Entity:IsValid() and trace.Entity:GetClass() == 'sent_firework' and trace.Entity.pl == ply ) then

		trace.Entity:SetupData( Col, FuseTime, Scale, AutoUnfreeze, ExplodeTime, FlameColor, DamageExplode, CollisionExplode, TrajectoryRand, BlastDamage, key, LightOnUse )
		
		return true
		
	end
	
	if ( !self:GetSWEP():CheckLimit( 'fireworks' ) ) then return false end
	
	local Firework = MakeFirework( ply, Ang, trace.HitPos + trace.HitNormal, Col, FuseTime, Scale, AutoUnfreeze, ExplodeTime, FlameColor, DamageExplode, CollisionExplode, TrajectoryRand, BlastDamage, key, LightOnUse )
	
	undo.Create( 'Firework' )
		undo.AddEntity( Firework )
		undo.SetPlayer( ply )
	undo.Finish()
	
	return true

end




function TOOL.BuildCPanel( CPanel )
	CPanel:AddControl( 'Header', { Text = '#tool.fireworks.name', Description	= '#tool.fireworks.desc' }  )
	
	// Presets
	local params = { Label = '#Presets', MenuButton = 1, Folder = 'fireworks', Options = {}, CVars = {} }
		
		params.Options.default = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'0',
			fireworks_g					=		'255',
			fireworks_b					=		'0',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'5',
			fireworks_scale				=		'1',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'0',
			fireworks_collisionexplode	=		'1',
			fireworks_blastdamage		=		'0',
			fireworks_flame_r			=		'255',
			fireworks_flame_g			=		'165',
			fireworks_flame_b			=		'0'
		}
		
		params.Options.Bomb = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'255',
			fireworks_g					=		'0',
			fireworks_b					=		'0',
			fireworks_fusetime			=		'0',
			fireworks_explodetime		=		'0.5',
			fireworks_trajectoryrand	=		'0',
			fireworks_scale				=		'2',		
			fireworks_autounfreeze		=		'0',
			fireworks_damageexplode		=		'0',
			fireworks_collisionexplode	=		'0',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'255',
			fireworks_flame_g			=		'165',
			fireworks_flame_b			=		'0'
		}
		
		params.Options.Faulty = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'0',
			fireworks_g					=		'0',
			fireworks_b					=		'255',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'30',
			fireworks_scale				=		'0.75',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'1',
			fireworks_collisionexplode	=		'0',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'255',
			fireworks_flame_g			=		'0',
			fireworks_flame_b			=		'0'
		}
		
		params.Options['Generic Red'] = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'255',
			fireworks_g					=		'0',
			fireworks_b					=		'0',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'5',
			fireworks_scale				=		'1',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'1',
			fireworks_collisionexplode	=		'1',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'255',
			fireworks_flame_g			=		'0',
			fireworks_flame_b			=		'0'
		}
		
		params.Options['Generic Green'] = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'0',
			fireworks_g					=		'255',
			fireworks_b					=		'0',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'5',
			fireworks_scale				=		'1',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'1',
			fireworks_collisionexplode	=		'1',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'0',
			fireworks_flame_g			=		'255',
			fireworks_flame_b			=		'0'
		}
		
		params.Options['Generic Blue'] = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'0',
			fireworks_g					=		'195',
			fireworks_b					=		'255',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'5',
			fireworks_scale				=		'1',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'1',
			fireworks_collisionexplode	=		'1',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'0',
			fireworks_flame_g			=		'125',
			fireworks_flame_b			=		'255'
		}
		
		params.Options['Generic Purple'] = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'255',
			fireworks_g					=		'0',
			fireworks_b					=		'255',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'5',
			fireworks_scale				=		'1',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'1',
			fireworks_collisionexplode	=		'1',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'255',
			fireworks_flame_g			=		'0',
			fireworks_flame_b			=		'255'
		}
		
		params.Options['Generic Yellow'] = {
			fireworks_rand				=		'0',
			fireworks_r					= 		'255',
			fireworks_g					=		'255',
			fireworks_b					=		'0',
			fireworks_fusetime			=		'2',
			fireworks_explodetime		=		'0',
			fireworks_trajectoryrand	=		'5',
			fireworks_scale				=		'1',		
			fireworks_autounfreeze		=		'1',
			fireworks_damageexplode		=		'1',
			fireworks_collisionexplode	=		'1',
			fireworks_blastdamage		=		'1',
			fireworks_flame_r			=		'255',
			fireworks_flame_g			=		'165',
			fireworks_flame_b			=		'0'
		}
		
		table.insert( params.CVars, 'fireworks_rand' )
		table.insert( params.CVars, 'fireworks_r' )
		table.insert( params.CVars, 'fireworks_g' )
		table.insert( params.CVars, 'fireworks_b' )
		table.insert( params.CVars, 'fireworks_fusetime' )
		table.insert( params.CVars, 'fireworks_explodetime' )
		table.insert( params.CVars, 'fireworks_trajectoryrand' )
		table.insert( params.CVars, 'fireworks_scale' )
		table.insert( params.CVars, 'fireworks_autounfreeze' )
		table.insert( params.CVars, 'fireworks_damageexplode' )
		table.insert( params.CVars, 'fireworks_collisionexplode' )
		table.insert( params.CVars, 'fireworks_blastdamage' )
		table.insert( params.CVars, 'fireworks_flame_r' )
		table.insert( params.CVars, 'fireworks_flame_g' )
		table.insert( params.CVars, 'fireworks_flame_b' )
		table.insert( params.CVars, 'fireworks_keys' )
		table.insert( params.CVars, 'fireworks_lightonuse' )
		
	CPanel:AddControl( 'ComboBox', params )
	
	//CPanel:AddControl( 'Label', { Text = 'Explosion Color', Description = ''} )
	CPanel:AddControl( 'Checkbox', { Label = 'Randomize Colors', Command = 'fireworks_rand' } )
	
	CPanel:AddControl( 'Color',  { Label	= 'Explosion Color',
									Red			= 'fireworks_r',
									Green		= 'fireworks_g',
									Blue		= 'fireworks_b',
									ShowAlpha	= 0,
									ShowHSV		= 1,
									ShowRGB 	= 1,
									Multiplier	= 255 } )	
	
	CPanel:NumSlider( 'Fuse Time', 'fireworks_fusetime', 0, 15, 2 )
	CPanel:NumSlider( 'Explode Time (0 to disable)', 'fireworks_explodetime', 0, 30, 2 )
	CPanel:NumSlider( 'Instability (0 to disable)', 'fireworks_trajectoryrand', 0, 30, 0 )	
	CPanel:NumSlider( 'Scale', 'fireworks_scale', 0.1, 3, 1 )
	
	CPanel:AddControl( 'Checkbox', { Label = 'Auto unfreeze', Command = 'fireworks_autounfreeze' } )
	CPanel:AddControl( 'Checkbox', { Label = 'Explode on damage', Command = 'fireworks_damageexplode' } )
	CPanel:AddControl( 'Checkbox', { Label = 'Explode on collision', Command = 'fireworks_collisionexplode' } )
	CPanel:AddControl( 'Checkbox', { Label = 'Blast Damage', Command = 'fireworks_blastdamage' } )
	
	CPanel:AddControl( "Checkbox",	{ Label = "Start Fuse when used",	Command = "fireworks_lightonuse" } )
	CPanel:AddControl( "Numpad",	{ Label = "Start Fuse Key",	Command = "fireworks_key" } )
	
	//CPanel:AddControl( 'Label', { Text = 'Trail Color', Description = ''} )
	CPanel:AddControl( 'Color',  { Label	= 'Trail Color',
								Red			= 'fireworks_flame_r',
								Green		= 'fireworks_flame_g',
								Blue		= 'fireworks_flame_b',
								ShowAlpha	= 0,
								ShowHSV		= 1,
								ShowRGB 	= 1,
								Multiplier	= 255 } )	
								
	CPanel:AddControl( 'Label', { Text = 'Client Options (Affects all fireworks):', Description = 'Hey'} )
	CPanel:NumSlider( 'Flash Brightness Multiplier', 'fireworks_brightness', 0.1, 3, 2 )
	
	CPanel:AddControl( 'Checkbox', { Label = 'Show flash', Command = 'fireworks_glow' } )
	CPanel:AddControl( 'Checkbox', { Label = 'Show smoke', Command = 'fireworks_smoke' } )
	CPanel:AddControl( 'Checkbox', { Label = 'Show explosion smoke', Command = 'fireworks_smokeexplosion' } )
	CPanel:AddControl( 'Checkbox', { Label = 'Show flames', Command = 'fireworks_flame' } )
	
end
