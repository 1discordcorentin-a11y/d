-- oink.industries
-- lua source: addons/pulse_policeprogression/lua/pprog/sh_armory.lua
--[[---------------------------------------------------------
    POLICE PROGRESSION - CONFIG ARMURERIE
    Acces : uniquement les jobs de PPROG.Config.Jobs (TEAM_POLICIER)

    Pour chaque grade, tu mets la liste de ce qu'il DEBLOQUE.
    Les grades superieurs gardent tout ce que les grades inferieurs ont debloque.

    TYPES D'OBJETS :
      { kind = "weapon", class = "weapon_pistol", name = "Pistolet" }
          -> class = nom de l'arme (celui du spawnmenu / console)
          -> optionnel : model = "models/...mdl"  (image 3D si pas d'icone)
                         icon  = "entities/mon_arme.png" (icone perso)
      { kind = "armor",  amount = 50, name = "Kevlar standard" }
      { kind = "ammo",   ammoType = "Pistol", amount = 36, name = "Munitions pistolet" }
          -> ammoType HL2 : Pistol, SMG1, AR2, Buckshot, 357, XBowBolt, Grenade
             (pour M9K/CW2/TFA mets le type d'ammo de l'arme)
      { kind = "health", amount = 100, name = "Trousse de soins" }
      { kind = "entity", class = "tfa_ammo_pistol", name = "Munitions TFA pistolet" }
          -> spawn l'entite sur le joueur et l'utilise tout de suite (equipe)
          -> optionnel : model = "models/...mdl" pour l'image

    OPTIONS COMMUNES :
      cooldown = 60     -> secondes avant de pouvoir reprendre l'objet
      desc = "texte"    -> petit texte sous le nom
-----------------------------------------------------------]]

PPROG = PPROG or {}

PPROG.Armory = {
    Distance = 200,        -- distance max (unites) pour prendre un objet
    ShowNextRank = true,   -- affiche (grise) les objets du prochain grade debloquable

    -- Cooldown par defaut selon le type (en secondes, 0 = aucun)
    Cooldowns = { weapon = 0, armor = 180, ammo = 120, health = 300 },

    -- Les noms de grades doivent etre IDENTIQUES a ceux de sh_config.lua
Loadout = {
        ["ROOKIE"] = {
            { kind = "entity", class = "tfa_ammo_pistol", name = "Munitions Armes de Poing" },
            { kind = "entity", class = "tfa_ammo_smg", name = "Munitions SMG" },
            { kind = "entity", class = "tfa_ammo_buckshot", name = "Munitions Fusil a pompe" },
            { kind = "entity", class = "tfa_ammo_ar2", name = "Munitions Fusil d'assaut" },
            { kind = "weapon", class = "door_ram", name = "Bélier" },
        },
        ["RECRUIT SHERIFF"] = {
			{ kind = "armor",  amount = 100, name = "Kevlar 100" },
        },
        ["DEPUTY SHERIFF I"] = {
            
        },
        ["DEPUTY SHERIFF II"] = {
            
        },
        ["DEPUTY SHERIFF III"] = {
            { kind = "weapon", class = "tfa_inss2_hk_mp5a5", name = "MP5" },
        },
        ["CAPORAL"] = {
            { kind = "weapon", class = "voice_amplifier", name = "Mégaphone" },
        },
        ["CAPORAL CHEF"] = {

        },
        ["SERGEANT"] = {

        },
        ["SERGEANT CHEF"] = {
            { kind = "weapon", class = "tfa_ins2_nova", name = "NOVA" },
        },
        ["LIEUTENANT"] = {

        },
        ["CAPTAIN"] = {
			{ kind = "weapon", class = "tfa_ins2_m4a1", name = "M4 A1" },
        },
        ["ASSISTANT SHERIFF"] = {
			{ kind = "weapon", class = "tfa_ins2_scar_h_ssr", name = "SCAR H SSR" },
        },
        ["UNDERSHERIFF"] = {

        },
        ["SHERIFF"] = {
            
        },
    },
}

--[[---------------------------------------------------------
    Construction de la liste (ne pas toucher)
-----------------------------------------------------------]]
local weaponModels = {
    weapon_pistol   = "models/weapons/w_pistol.mdl",
    weapon_357      = "models/weapons/w_357.mdl",
    weapon_smg1     = "models/weapons/w_smg1.mdl",
    weapon_ar2      = "models/weapons/w_irifle.mdl",
    weapon_shotgun  = "models/weapons/w_shotgun.mdl",
    weapon_crossbow = "models/weapons/w_crossbow.mdl",
    weapon_frag     = "models/weapons/w_grenade.mdl",
    weapon_slam     = "models/weapons/w_slam.mdl",
    stunstick       = "models/weapons/w_stunbaton.mdl",
}
local ammoModels = {
    Pistol   = "models/items/boxsrounds.mdl",
    SMG1     = "models/items/boxmrounds.mdl",
    Buckshot = "models/items/boxbuckshot.mdl",
    ["357"]  = "models/items/357ammo.mdl",
    AR2      = "models/items/combine_rifle_cartridge01.mdl",
    Grenade  = "models/items/ar2_grenade.mdl",
    XBowBolt = "models/crossbow_bolt.mdl",
}
local kindModels = {
    armor  = "models/items/battery.mdl",
    health = "models/items/healthkit.mdl",
    entity = "models/items/boxsrounds.mdl",
}

PPROG.ArmoryItems = {}
PPROG.ArmoryByKey = {}

for ri, rank in ipairs(PPROG.Ranks) do
    local list = PPROG.Armory.Loadout[rank.name]
    if list then
        for i, src in ipairs(list) do
            local it = table.Copy(src)
            it.key = ri .. "_" .. i
            it.rankIdx = ri
            it.name = it.name or it.class or "?"
            it.model = it.model
                or (it.kind == "weapon" and weaponModels[it.class])
                or (it.kind == "ammo" and ammoModels[it.ammoType])
                or kindModels[it.kind]
            if not it.desc then
                if it.kind == "weapon" then it.desc = "Arme"
                elseif it.kind == "armor" then it.desc = "+" .. (it.amount or 0) .. " Kevlar"
                elseif it.kind == "ammo" then it.desc = "+" .. (it.amount or 0) .. " munitions"
                elseif it.kind == "health" then it.desc = "+" .. (it.amount or 0) .. " PV"
                elseif it.kind == "entity" then it.desc = "Equipement"
                else it.desc = "" end
            end
            it.cooldown = it.cooldown or PPROG.Armory.Cooldowns[it.kind] or 0

            PPROG.ArmoryItems[#PPROG.ArmoryItems + 1] = it
            PPROG.ArmoryByKey[it.key] = it
        end
    end
end

for name in pairs(PPROG.Armory.Loadout) do
    local found = false
    for _, r in ipairs(PPROG.Ranks) do if r.name == name then found = true break end end
    if not found then
        MsgC(Color(255, 80, 80), "[PPROG] Armurerie : grade inconnu dans Loadout -> " .. tostring(name) .. "\n")
    end
end

