-- oink.industries
-- lua source: addons/handcuffs_swep_dedjo/lua/weapons/weapon_sa_handcuffs.lua
AddCSLuaFile()

SWEP.PrintName = "Наручники"
SWEP.Category = "SuperAdmin Tools"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true

SWEP.ViewModel = "models/chara/simplehandcuffs/v_handcuffs.mdl"
SWEP.WorldModel = "models/chara/simplehandcuffs/w_handcuffs.mdl"

SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("slam")
end

function SWEP:Equip(owner)
    if SERVER and not SA_HasHandcuffsAccess(owner) then owner:StripWeapon(self:GetClass()) end
end

-- ПКМ: Надеть / Снять (Сразу тащим за собой)
function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.8)
    if CLIENT then return end
    
    local owner = self:GetOwner()
    local ent = owner:GetEyeTrace().Entity
    
    if IsValid(ent) and ent:IsPlayer() and owner:GetPos():Distance(ent:GetPos()) <= 150 then
        if ent:GetNW2Bool("SA_IsCuffed") then
            ent:SA_Uncuff()
            owner:EmitSound("chara/simplehandcuffs/handcuffs_close")
            self:SendWeaponAnim(ACT_VM_HOLSTER)
        else
            ent:SA_Cuff(owner)
            ent:SetNW2Entity("SA_DragBy", owner)
            owner:EmitSound("chara/simplehandcuffs/handcuffs_close")
            self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
            owner:ChatPrint("[Наручники] Игрок закован и следует за вами.")
        end
    end
end

-- ЛКМ: Привязать к стене / Посадить в машину
function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.8)
    if CLIENT then return end
    
    local owner = self:GetOwner()
    local dragged = nil
    
    for _, ply in ipairs(player.GetAll()) do
        if ply:GetNW2Bool("SA_IsCuffed") and ply:GetNW2Entity("SA_DragBy") == owner then
            dragged = ply; break
        end
    end

    if IsValid(dragged) then
        local tr = owner:GetEyeTrace()
        local ent = tr.Entity
        
        if owner:GetPos():Distance(tr.HitPos) <= 250 then
            if IsValid(ent) and ent:IsVehicle() then
                dragged:SetNW2Entity("SA_DragBy", NULL)
                
                local seated = false
                -- Поиск места (работает для Glide / simfphys)
                for _, child in ipairs(ent:GetChildren()) do
                    if child:IsVehicle() and not IsValid(child:GetDriver()) then
                        dragged:EnterVehicle(child)
                        seated = true; break
                    end
                end
                if not seated and not IsValid(ent:GetDriver()) then dragged:EnterVehicle(ent) end
                owner:ChatPrint("[Наручники] Игрок посажен в транспорт.")
            elseif tr.HitWorld or IsValid(ent) then
                dragged:SetNW2Entity("SA_DragBy", game.GetWorld())
                dragged:SetNW2Vector("SA_TiePos", tr.HitPos)
                owner:ChatPrint("[Наручники] Игрок привязан к точке.")
            end
        end
    end
end



















































































