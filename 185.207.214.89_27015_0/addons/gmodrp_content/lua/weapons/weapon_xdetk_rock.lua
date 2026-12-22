-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_xdetk_rock.lua
AddCSLuaFile()

SWEP.PrintName		= "Rock Gun"
SWEP.Author 		= "LemonCola3424"
SWEP.Purpose 		= "It wouldn't hurt to bring a little extra"
SWEP.Instructions	= "Consume shotgun shells to shoot tank rocks\nM1 - Throw rock at one target\nM2 - Throw rocks at multiple targets(up to 12)\nR - Reload"
SWEP.Category 		= "Other"

SWEP.ViewModelFOV	= 54
SWEP.ViewModelFlip	= false
SWEP.ViewModel		= "models/weapons/c_shotgun.mdl"
SWEP.WorldModel		= "models/weapons/w_shotgun.mdl"
SWEP.Spawnable		= true
SWEP.AdminOnly		= true

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= 30
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "Buckshot"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= true
SWEP.Secondary.Ammo			= "None"

SWEP.Weight					= 0
SWEP.AutoSwitchTo			= false
SWEP.AutoSwitchFrom			= false

if CLIENT then
    SWEP.Slot				= 2
    SWEP.SlotPos			= 0
    SWEP.DrawAmmo			= true
    SWEP.DrawCrosshair		= false
    SWEP.UseHands           = true
    SWEP.SwayScale			= 1
    SWEP.BobScale			= 1
    SWEP.CurX 				= ScrW()/2
    SWEP.CurY 				= ScrH()*0.75
    SWEP.Lock 				= 0
    SWEP.Located 			= false

    function SWEP:GetViewModelPosition( EyePos, EyeAng )
        local ply = LocalPlayer()
        EyePos = EyePos +EyeAng:Forward()*math.sin( CurTime() )*0.2
        EyePos = EyePos +EyeAng:Up()*math.cos( CurTime()*2 )*0.1
        EyePos = EyePos +EyeAng:Right()*math.cos( CurTime() )*0.1
        return EyePos, EyeAng
    end

    local Mat = Material( "gui/gradient_up" )
    function SWEP:PrintWeaponInfo( x, y, alpha )
        if self.InfoMarkup == nil then
            local str, title_color, text_color = "", "<color=255,255,255,255>", "<color=200,200,200,255>"
            str = "<font=TargetID>"
            if ( self.Author != "" ) then str = str..title_color.."Author: </color>"..text_color..self.Author.."</color>\n" end
            if ( self.Purpose != "" ) then str = str..title_color.."Purpose: </color>"..text_color..self.Purpose.."</color>\n" end
            if ( self.Instructions != "" ) then str = str..title_color.."\n</color>"..text_color..self.Instructions.."</color>\n" end
            self.InfoMarkup = markup.Parse( str, 350 )
        end
        local xx, yy, ww, hh = x-6, y-6, 362, self.InfoMarkup:GetHeight() +24
        draw.RoundedBox( 0, xx, yy, ww, hh, Color( 100, 100, 100, 255, alpha ) )
        surface.SetDrawColor( 55, 55, 55, 255 )
        surface.SetMaterial( Mat )
        surface.DrawTexturedRect( xx, yy, ww, hh )
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.DrawOutlinedRect( xx, yy, ww, hh, 2 )
        surface.SetDrawColor( 0, 0, 0, 255 )
        surface.DrawOutlinedRect( xx, yy, ww, hh, 1 )
        self.InfoMarkup:Draw( x + 5, y + 5, nil, nil, alpha )
        self.InfoMarkup = nil
    end

    local Ma2 = Material( "xdeedited/enemy_target" )
    function SWEP:DrawHUD()
        local own, tar = self.Owner, self:GetTarget()
        surface.SetMaterial( Ma2 )
        if self.Located != IsValid( tar ) then
            self.Located = IsValid( tar )
            self.Lock = SysTime() +0.25
        end
        local ler, le2 = math.Clamp( ( self.Lock -SysTime() )/0.25, 0, 1 ), math.Clamp( ( self:GetNextPrimaryFire() -CurTime() )/0.5, 0, 1 )

        if IsValid( tar ) then
            local pos = tar:WorldSpaceCenter():ToScreen()
            self.CurX = Lerp( 30*FrameTime(), self.CurX, math.Round( pos.x ) )
            self.CurY = Lerp( 30*FrameTime(), self.CurY, math.Round( pos.y ) )
        else
            ler = 1-ler
            self.CurX = Lerp( 30*FrameTime(), self.CurX, ScrW()/2 )
            self.CurY = Lerp( 30*FrameTime(), self.CurY, ScrH()/2 )
        end
        siz = 32 +16*ler +le2*16
        local col = !self:GetLoaded() and Color( 255, 161, 0 ) or ( IsValid( tar ) and Color( 255, 0, 0 ) or Color( 0, 161, 255 ) )
        surface.SetDrawColor( Color( col.r/2, col.g/2, col.b/2 ) )
        surface.DrawTexturedRectRotated( self.CurX, self.CurY, siz +2, siz +2, 0 )
        surface.SetDrawColor( col )
        surface.DrawTexturedRectRotated( self.CurX, self.CurY, siz, siz, 0 )
    end

    function SWEP:CustomAmmoDisplay()
        self.AmmoDisplay = self.AmmoDisplay or {}
        self.AmmoDisplay.Draw = true
        self.AmmoDisplay.PrimaryClip = self.Owner:GetAmmoCount( "Buckshot" )
        return self.AmmoDisplay
    end
end

function SWEP:SetupDataTables()
    self:NetworkVar( "Entity", 0, "Target" )
    self:NetworkVar( "Bool", 0, "Loaded" )
    if SERVER then return end
    self:NetworkVarNotify( "Target", function( self, name, old, new )
        if old == new then return end
        self.Lock = SysTime() +0.2
    end )
end

function SWEP:Initialize()
    self:SetHoldType( "shotgun" )
end

function SWEP:Deploy()
    if SERVER then
        self:SetTarget( Entity( 0 ) )
    end
    self:SendWeaponAnim( ACT_VM_DRAW )
    self:SetNextPrimaryFire( CurTime() +0.5 )
    return true
end

function SWEP:PrimaryAttack()
    local own = self.Owner
    if SERVER and ( !IsValid( own ) or !own:IsPlayer() ) then
        return
    end
    if self:GetNextPrimaryFire() > CurTime() then return end

    if !self:GetLoaded() then
        self:Reload()
        return
    end
    self:SendWeaponAnim( ACT_VM_PRIMARYATTACK )
    own:SetAnimation( PLAYER_ATTACK1 )

    if SERVER then
        own:EmitSound( "Weapon_SMG1.Double" )
        own:ViewPunch( Angle( math.Rand( -2, -1 ), math.Rand( -1, 1 ), math.Rand( -0.5, 0.5 ) ) )
        local pos, ene = own:GetShootPos() +own:EyeAngles():Forward()*16, self:GetTarget()
        if util.IsInWorld( pos ) then
            local rock = ents.Create( "sent_xdetk" )
            rock:SetPos( pos )
            rock:SetAngles( self:EyeAngles() )
            rock:SetModel( "models/props_debris/concrete_chunk01a.mdl" )
            rock:SetOwner( own )
            rock:Spawn()
            rock:Activate()
            rock.Damage = 5
            local ep = ( ene:OBBMaxs():Distance( ene:OBBMins() ) <= 32 and ene:HeadTarget( rock:GetPos() ) or ene:BodyTarget( rock:GetPos() ) )
            if IsValid( ene ) then
                local dis = ( ep:Distance( rock:GetPos() ) )
                local vel = ( ene:IsNPC() and ene:GetMoveVelocity() or ene:GetVelocity() )
                local spd = 1280
                fan = ( ep +vel*dis/spd -pos ):Angle()
                rock:GetPhysicsObject():SetVelocity( fan:Forward()*spd +Vector( 0, 0, dis/4 ) )
            else
                rock:GetPhysicsObject():SetVelocity( own:EyeAngles():Forward()*1024 +Vector( 0, 0, 128 ) )
            end
        end
        self:SetLoaded( false )
    end

    self:SetNextPrimaryFire( CurTime() +0.3 )
end

function SWEP:SecondaryAttack()
    local own = self.Owner
    if SERVER and ( !IsValid( own ) or !own:IsPlayer() ) then
        return
    end
    if self:GetNextPrimaryFire() > CurTime() then return end

    if !self:GetLoaded() then
        self:Reload()
        return
    end
    self:SendWeaponAnim( ACT_VM_SECONDARYATTACK )
    own:SetAnimation( PLAYER_ATTACK1 )

    if SERVER then
        own:ViewPunch( Angle( math.Rand( -2, -1 ), math.Rand( -1, 1 ), math.Rand( -0.5, 0.5 ) )*2 )
        own:EmitSound( "Weapon_AR2.NPC_Double" )
        local tot = 1
        local pos = own:GetShootPos() +own:EyeAngles():Forward()*16
        if util.IsInWorld( pos ) then
            local tab, num, cou = {}, 0, 0
            local finder = ents.FindInCone( pos, own:EyeAngles():Forward(), 2048, 0.707 )
            for k, v in RandomPairs( finder ) do
                if ( !v:IsPlayer() and !v:IsNPC() and !v:IsNextBot() ) or v == self.Owner
                or ( ( v:IsPlayer() and !v:Alive() )
                or ( v:IsNPC() and v:GetNPCState() == NPC_STATE_DEAD )
                or ( v:IsNextBot() and v:Health() <= 0 ) ) then
                    continue
                end
                if v:IsNPC() and ( v:Disposition( own ) == D_LI or v:Disposition( own ) == D_NU ) then continue end
                local tr = util.TraceLine( {
                    start = pos,
                    endpos = v:BodyTarget( pos ),
                    filter = { own, v },
                    mask = MASK_SOLID_BRUSHONLY,
                } )
                if tr.Hit and tr.Entity != v then
                    if !( v:IsPlayer() and tr.Entity:IsVehicle() and tr.Entity == v:GetVehicle() ) then
                        continue
                    end
                end
                table.insert( tab, v )
                num = num +1
            end
            tot = math.min( 12, math.min( own:GetAmmoCount( "Buckshot" ) +1, math.max( tot, #tab ) ) )
            for i=1, tot do
                local rock = ents.Create( "sent_xdetk" )
                rock:SetPos( pos )
                rock:SetAngles( self:EyeAngles() )
                rock:SetModel( "models/props_debris/concrete_chunk01a.mdl" )
                rock:SetOwner( own )
                rock:Spawn()
                rock:Activate()
                rock.Damage = 5
                if num > 0 and cou < num then
                    cou = cou +1
                    local ene = tab[ cou ]
                    local ep = ( ene:OBBMaxs():Distance( ene:OBBMins() ) <= 32 and ene:HeadTarget( rock:GetPos() ) or ene:BodyTarget( rock:GetPos() ) )
                    local dis = ( ep:Distance( rock:GetPos() ) )
                    local vel = ( ene:IsNPC() and ene:GetMoveVelocity() or ene:GetVelocity() )
                    local spd = 1280
                    fan = ( ep +vel*dis/spd -pos ):Angle()
                    rock:GetPhysicsObject():SetVelocity( fan:Forward()*spd +Vector( 0, 0, dis/4 ) )
                else
                    rock:GetPhysicsObject():SetVelocity( own:EyeAngles():Forward()*1024 +Vector( 0, 0, 128 ) )
                end
            end
            own:RemoveAmmo( tot -1, "Buckshot" )
            self:SetLoaded( false )
        end
    end

    self:SetNextPrimaryFire( CurTime() +0.5 )
end

function SWEP:Think()
    if CLIENT then return true end
    self:NextThink( CurTime() +0.1 )
    local own = self.Owner
    if !IsValid( own ) or !own:IsPlayer() or !own:Alive() then return true end
    local tar, tag = nil, -1
    local pos, dir = own:GetShootPos() +own:EyeAngles():Right()*6 +own:EyeAngles():Forward()*16 -own:EyeAngles():Up()*4, own:EyeAngles():Forward()
    local finder = ents.FindInCone( pos, own:EyeAngles():Forward(), 2048, 0.707 )

    for k, v in ipairs( finder ) do
        if ( !v:IsPlayer() and !v:IsNPC() and !v:IsNextBot() ) or v == self.Owner
        or ( ( v:IsPlayer() and !v:Alive() )
        or ( v:IsNPC() and ( v:GetNPCState() == NPC_STATE_DEAD or v:GetNPCState() == NPC_STATE_PLAYDEAD ) )
        or ( v:IsNextBot() and v:Health() <= 0 ) ) then
            continue
        end

        local tr = util.TraceLine( {
            start = pos,
            endpos = v:BodyTarget( pos ),
            filter = { own, v },
            mask = MASK_SOLID_BRUSHONLY,
        } )
        if tr.Hit and tr.Entity != v then
            if !( v:IsPlayer() and tr.Entity:IsVehicle() and tr.Entity == v:GetVehicle() ) then
                continue
            end
        end
        local _, ang = WorldToLocal( Vector(), self.Owner:EyeAngles(), Vector(), ( tr.HitPos -pos ):Angle() )
        local deg = math.sqrt( ang.pitch^2 +ang.yaw^2 )
        if tag == -1 or tag > deg then
            tar, tag = v, deg
        end
    end
    if IsValid( tar ) and self:GetTarget() != tar then
        self:SetTarget( tar )
    elseif !IsValid( tar ) and self:GetTarget() != Entity( 0 ) then
        self:SetTarget( Entity( 0 ) )
    end

    return true
end

function SWEP:Reload()
    local own = self.Owner
    if !IsValid( own ) or !own:IsPlayer() or !own:Alive() or self:GetLoaded() or self:GetNextPrimaryFire() > CurTime() then return end
    if own:GetAmmoCount( "Buckshot" ) <= 0 then
        self:SendWeaponAnim( ACT_VM_DRYFIRE )
        self:SetNextPrimaryFire( CurTime() +0.3 )
        own:EmitSound( "Weapon_Shotgun.Empty" )
        return
    end

    self:SendWeaponAnim( ACT_SHOTGUN_PUMP )
    self:SetNextPrimaryFire( CurTime() +0.3 )
    if SERVER then
        own:EmitSound( "Weapon_SMG1.Special2" )
        own:RemoveAmmo( 1, "Buckshot" )
        self:SetLoaded( true )
    end
end

function SWEP:Holster()
    if SERVER then
        self:SetTarget( Entity( 0 ) )
    else
        self.CurX, self.CurY = ScrW()/2, ScrH()*0.75
    end
    return true
end

