-- oink.industries
-- lua source: lua/weapons/kabanizator.lua
AddCSLuaFile()

game.AddParticles( "particles/kabanizator_particles.pcf" )
//
SWEP.PrintName = "Кабанизатор"
SWEP.Instructions = ""

SWEP.Spawnable = true 
SWEP.AdminOnly = true

SWEP.ViewModel = ""
SWEP.WorldModel = ""

--SWEP.Category = "Baron"

SWEP.Slot = 0
SWEP.SlotPos = 0

SWEP.Primary.Ammo = ""
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false

SWEP.Secondary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false

function SWEP:SetupDataTables()
    self:NetworkVar( "Bool", 0, "IsBusy" )
end

function SWEP:Initialize()
end

function SWEP:Equip()
    local owner = self:GetOwner()
end
local function kabanizatorAllowed( ply )
	if not IsValid( ply ) then return false end
	if ply:HasConfigAccess("kabanizator") then return true end
	return ( ply:GetNetVar( 'mb_products' ) or { } )['kabanizator'] ~= nil
end
function SWEP:Deploy()
    local owner = self:GetOwner()
    if SERVER and IsValid(owner) and (not kabanizatorAllowed( owner )) then
		owner:StripWeapon("kabanizator")
	end
    return true
end

function SWEP:Holster()
    local owner = self:GetOwner()

    return true
end

//
function SWEP:Think()
    local owner = self:GetOwner()
    if SERVER and IsValid(owner) and (not kabanizatorAllowed( owner )) then
		owner:StripWeapon("kabanizator")
	end
end
//
local pigSwep = "kabanizator_pig"
function SWEP:PrimaryAttack()
    local owner = self:GetOwner()

    if SERVER then
        local trace = owner:GetEyeTrace() 
        local trEnt = trace.Entity 

        if IsValid( trEnt ) and ( trEnt:IsPlayer() and trEnt:Alive() ) and trEnt:HasWeapon( pigSwep ) then
            if trEnt:GetActiveWeapon():IsShashlik() then return end
            self:Shashlik( trEnt )
        end
    end
end

function SWEP:Shashlik( ply )
    if !IsValid( ply ) then return end

    local owner = self:GetOwner()
    local shampoor = ents.Create( "kabanizator_shampoor" )
    shampoor:SetPos( ply:GetPos() )
    shampoor:SetAngles( ply:GetAngles() )
    shampoor:SetOwner( ply )

    shampoor:Spawn()
    //
    ply:SetNoDraw( true )
    ply:SetLaggedMovementValue( 0 )
    //
    owner:ChatPrint( ply:Nick() .. " был шашлыконизирован" )
end

function SWEP:SecondaryAttack()
    local owner = self:GetOwner()

    if SERVER then
        local trace = owner:GetEyeTrace() 
        local trEnt = trace.Entity 

        if IsValid( trEnt ) and ( trEnt:IsPlayer() and trEnt:Alive() ) and !trEnt:HasWeapon( pigSwep ) then
            self:Kabanization( trEnt )
        end
    end
end

function SWEP:Kabanization( ply )
    if !IsValid( ply ) then return end

    ply:StripWeapons()
    //
    ply:Give( pigSwep )

    local owner = self:GetOwner()
    owner:ChatPrint( ply:Nick() .. " был кабанизирован" )
end

function SWEP:Reload() end
//

if SERVER then return end

local localPly
local colorGreen = Color( 0, 255, 0 )
hook.Add( "PreDrawHalos", "Kabanizator.Kabanizator.Halo", function()
    if !localPly then localPly = LocalPlayer() end 

    if IsValid( localPly:GetActiveWeapon() ) and localPly:GetActiveWeapon():GetClass() == "kabanizator" then
        local trace = localPly:GetEyeTrace() 
        local trEnt = trace.Entity 

        if IsValid( trEnt ) and ( trEnt:IsPlayer() and trEnt:Alive() ) and !trEnt:HasWeapon( pigSwep ) then
            halo.Add( { trEnt }, colorGreen, 2, 2, 1, true, false )
        end
    end

end)

