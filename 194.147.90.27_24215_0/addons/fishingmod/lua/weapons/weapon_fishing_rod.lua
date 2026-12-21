-- oink.industries
-- lua source: addons/fishingmod/lua/weapons/weapon_fishing_rod.lua
SWEP.Author="CapsAdmin"
SWEP.Instructions="Чтобы размотать, удерживайте ЛКМ\nЧтобы замотать, удерживайте ПКМ\nЧтобы разматывать быстрее, удерживайте SHIFT\nЧтобы разматывать медленее, удерживайте ALT\nЧтобы снять наживку, нажмите E\nЧтобы снять улов, нажмите R\nЧтобы открыть меню, нажмите B"
SWEP.Spawnable=true
SWEP.ViewModel=Model("models/weapons/v_hands.mdl")
SWEP.WorldModel=""

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=true
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=true
SWEP.Secondary.Ammo="none"

function SWEP:PrimaryAttack()














end

function SWEP:SecondaryAttack()
















end

 do
 SWEP.PrintName="Удочка"
SWEP.Slot=3
 SWEP.SlotPos=1
 SWEP.DrawAmmo=false
 SWEP.DrawCrosshair=false

 function SWEP:Initialize()
if!self.hasMentioned&&!game.SinglePlayer()&&self:GetOwner()==LocalPlayer()then
 chat.AddText(Color(0,255,0),"[Рыбалка]",Color(255,255,255),': Нажмите "B" по стандарту чтобы открыть меню рыбалки. \nЕсли вы привязали "B" к чему-то другому: bind <кнопка> fishing_mod_menu.')
self.hasMentioned=true
 end
 end








































































end
