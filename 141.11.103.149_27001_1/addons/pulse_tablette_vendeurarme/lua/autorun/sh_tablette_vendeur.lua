-- oink.industries
-- lua source: addons/pulse_tablette_vendeurarme/lua/autorun/sh_tablette_vendeur.lua
TabletteVendeur = TabletteVendeur or {}
local TV = TabletteVendeur

TV.MaxQty      = 20    -- quantité max par article
TV.MaxLines    = 30
TV.UseDistance = 250   -- distance max tablette <-> vendeur
TV.Cooldown    = 5     -- secondes entre 2 commandes

-- =====================================================
--  CATEGORIES / ARTICLES  (à modifier comme tu veux)
--  type = "weapon" (class) | "ammo" (ammo, amount) | "armor" (armor)
--  c1 / c2 = dégradé de l'icône
-- =====================================================
TV.Categories = {
{ name = "Munitions", icon = "ammo", c1 = Color(255,179,64), c2 = Color(255,120,0), items = {
    { name = "Boîte munitions Pistolet (x100)", type = "ammo", ammo = "tfa_ammo_pistol",        amount = 100, price = 150 },
    { name = "Boîte munitions SMG (x100)",      type = "ammo", ammo = "tfa_ammo_smg",           amount = 100, price = 150 },
    { name = "Boîte munitions Assaut (x100)",   type = "ammo", ammo = "tfa_ammo_ar2",           amount = 100, price = 150 },
    { name = "Boîte munitions Pompe (x20)",     type = "ammo", ammo = "tfa_ammo_buckshot",      amount = 20,  price = 150 },
    { name = "Boîte munitions Sniper (x30)",    type = "ammo", ammo = "tfa_ammo_sniper_rounds", amount = 30,  price = 150 },
}},
    { name = "Kevlar", icon = "kevlar", c1 = Color(100,210,255), c2 = Color(10,132,255), items = {
        { name = "Gilet Pare-balles '100hp'", type = "armor", armor = 100, price = 1350 },
    }},
    { name = "Arme de Poing", icon = "pistol", c1 = Color(255,214,10), c2 = Color(255,159,10), items = {
        { name = "P99", type = "weapon", class = "tfa_ins2_walther_p99", price = 2700 },
        { name = "M9", type = "weapon", class = "tfa_ins2_m9", price = 2900 },
        { name = "Glock 19", type = "weapon", class = "tfa_ins2_glock_19", price = 3200 },
    }},
    { name = "Fusil de précision", icon = "sniper", c1 = Color(191,90,242), c2 = Color(120,50,200), items = {
        { name = "Karabine MK98", type = "weapon", class = "tfa_ins2_k98", price = 23500 },
		{ name = "AWM", type = "weapon", class = "tfa_ins2_warface_awm", price = 31000 },
    }},
    { name = "Fusil d'assaut", icon = "rifle", c1 = Color(255,100,90), c2 = Color(215,40,40), items = {
        { name = "FN FAL", type = "weapon", class = "tfa_ins2_fn_fal", price = 9900 },
		{ name = "ACR", type = "weapon", class = "tfa_ins2_acr", price = 10700 },
		{ name = "AK M", type = "weapon", class = "tfa_ins2_akm", price = 15900 },
    }},
    { name = "SMG", icon = "smg", c1 = Color(90,230,130), c2 = Color(40,170,80), items = {
        { name = "UZI", type = "weapon", class = "tfa_ins2_uzi", price = 6300 },
        { name = "UMP 45", type = "weapon", class = "tfa_ins2_ump45", price = 7450 },
        { name = "MP7", type = "weapon", class = "tfa_ins2_mp7", price = 7600 },
        { name = "MP9", type = "weapon", class = "tfa_ins2_warface_bt_mp9", price = 8900 },
    }},
    { name = "Fusil à pompe", icon = "shotgun", c1 = Color(140,140,255), c2 = Color(88,86,214), items = {
        { name = "Nova", type = "weapon", class = "tfa_ins2_nova", price = 14200 },
        { name = "Remington M870", type = "weapon", class = "tfa_ins2_remington_m870", price = 17600 },
    }},
}

-- Donne une commande à un joueur
function TV.GiveOrder(ply, order)
    for _, l in ipairs(order) do
        local item = TV.Categories[l.c] and TV.Categories[l.c].items[l.i]
        if item then
            if item.type == "weapon" then
                for k = 1, l.q do
                    if ply:HasWeapon(item.class) then
                        local w = ply:GetWeapon(item.class)
                        if IsValid(w) then
                            ply:GiveAmmo(math.max(w:GetMaxClip1(), 30), w:GetPrimaryAmmoType())
                        end
                    else
                        ply:Give(item.class)
                    end
                end
            elseif item.type == "ammo" then
                -- item.ammo = classe de l'entité (boîte de munitions) : on la drop l.q fois
                for k = 1, l.q do
                    local box = ents.Create(item.ammo)
                    if IsValid(box) then
                        local offset = ply:GetForward() * 60 + ply:GetRight() * math.Rand(-40, 40) + Vector(0, 0, 25 + (k - 1) * 4)
                        box:SetPos(ply:GetPos() + offset)
                        box:SetAngles(Angle(0, math.random(0, 360), 0))
                        box:Spawn()
                        box:Activate()
                        local phys = box:GetPhysicsObject()
                        if IsValid(phys) then phys:Wake() end
                    end
                end
            elseif item.type == "armor" then
                ply:SetArmor(math.min(100, ply:Armor() + item.armor * l.q))
            end
        end
    end
end

if SERVER then
    util.AddNetworkString("TV_Open")
    util.AddNetworkString("TV_Checkout")

    net.Receive("TV_Checkout", function(_, ply)
        if not IsValid(ply) or not TEAM_VENDEUR or ply:Team() ~= TEAM_VENDEUR then return end
        if (ply.TV_Cd or 0) > CurTime() then
            DarkRP.notify(ply, 1, 4, "Patiente quelques secondes avant une nouvelle commande.")
            return
        end

        local tablet = net.ReadEntity()
        if not IsValid(tablet) or tablet:GetClass() ~= "tablette_vendeur" then return end
        if tablet:GetPos():DistToSqr(ply:GetPos()) > (TV.UseDistance + 50) ^ 2 then return end

        local n = net.ReadUInt(6)
        if n == 0 or n > TV.MaxLines then return end

        local order, total = {}, 0
        for _ = 1, n do
            local c, i, q = net.ReadUInt(4), net.ReadUInt(6), net.ReadUInt(6)
            local cat  = TV.Categories[c]
            local item = cat and cat.items[i]
            if item and q >= 1 and q <= TV.MaxQty then
                total = total + item.price * q
                order[#order + 1] = { c = c, i = i, q = q }
            end
        end
        if #order == 0 then return end

        if not ply:canAfford(total) then
            DarkRP.notify(ply, 1, 4, "Tu n'as pas assez d'argent.")
            return
        end

        ply:addMoney(-total)
        ply.TV_Cd = CurTime() + TV.Cooldown

        local crate = ents.Create("caisse_vendeur")
        crate:SetPos(ply:GetPos() + ply:GetForward() * 70 + Vector(0, 0, 30))
        crate:Spawn()
        crate.Order = order
        crate:SetNWInt("TV_Count", #order)

        DarkRP.notify(ply, 0, 5, "Commande payée : " .. DarkRP.formatMoney(total) .. ". Une caisse a été livrée !")
    end)
end

