-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_camera.lua

AddCSLuaFile()

SWEP.ViewModel=Model("models/weapons/c_arms_animations.mdl")
SWEP.WorldModel=Model("models/MaxOfS2D/camera.mdl")

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=true
SWEP.Secondary.Ammo="none"

SWEP.PrintName="#gmod_camera"
SWEP.Author="Facepunch"

SWEP.Slot=5
SWEP.SlotPos=1

SWEP.DrawAmmo=false
SWEP.DrawCrosshair=false
SWEP.Spawnable=true

SWEP.ShootSound=Sound("NPC_CScanner.TakePhoto")

SWEP.AutoSwitchTo=false
SWEP.AutoSwitchFrom=false

















function SWEP:SetupDataTables()

self:NetworkVar("Float",0,"Zoom")
self:NetworkVar("Float",1,"Roll")






end




function SWEP:Initialize()

self:SetHoldType("camera")

end




function SWEP:Reload()

local owner=self:GetOwner()

if!owner:KeyDown(IN_ATTACK2)then self:SetZoom(owner:IsBot()&&75||owner:GetInfoNum("fov_desired",75))end
 self:SetRoll(0)

end




function SWEP:PrimaryAttack()

self:DoShootEffect()



if CLIENT&&!IsFirstTimePredicted()then return end

 local owner=self:GetOwner()
if!owner:IsPlayer()then return end

 do
 RunConsoleCommand("jpeg")


end


end




function SWEP:SecondaryAttack()
end




function SWEP:Tick()

local owner=self:GetOwner()

if CLIENT&&owner!=LocalPlayer()then return end

 local cmd=owner:GetCurrentCommand()

if!cmd:KeyDown(IN_ATTACK2)then return end

 self:SetZoom(math.Clamp(self:GetZoom()+cmd:GetMouseY()*FrameTime()*6.6,0.1,175))
self:SetRoll(self:GetRoll()+cmd:GetMouseX()*FrameTime()*1.65)

end




function SWEP:TranslateFOV(current_fov)

return self:GetZoom()

end




function SWEP:Deploy()

return true

end




function SWEP:Equip()

local owner=self:GetOwner()

if self:GetZoom()==70&&owner:IsPlayer()&&!owner:IsBot()then
 self:SetZoom(owner:GetInfoNum("fov_desired",75))
end

end

function SWEP:ShouldDropOnDie()return false end




function SWEP:DoShootEffect()

if self.NextShootEffect&&self.NextShootEffect>CurTime()then return end
 self.NextShootEffect=CurTime()+0.4

 local owner=self:GetOwner()

self:EmitSound(self.ShootSound)
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
owner:SetAnimation(PLAYER_ATTACK1)
























end



SWEP.WepSelectIcon=surface.GetTextureID("vgui/gmod_camera")


function SWEP:DrawHUD()end
function SWEP:PrintWeaponInfo(x,y,alpha)end

function SWEP:HUDShouldDraw(name)


if name=="CHudWeaponSelection"then return true end
 if name=="CHudChat"then return true end

 return false

end

function SWEP:FreezeMovement()

local owner=self:GetOwner()


if owner:KeyDown(IN_ATTACK2)||owner:KeyReleased(IN_ATTACK2)then
 return true
 end

 return false

end

function SWEP:CalcView(ply,origin,angles,fov)

if self:GetRoll()!=0 then
 angles.Roll=self:GetRoll()
end

 return origin,angles,fov

end

function SWEP:AdjustMouseSensitivity()

if self:GetOwner():KeyDown(IN_ATTACK2)then return 1 end

 return self:GetZoom()/ 80

end
