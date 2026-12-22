-- oink.industries
-- lua source: addons/gmodrp_guard/lua/guard_system/sh_config.lua
GuardSystem = GuardSystem or {}

GuardSystem.UpgradePrice = 2000
GuardSystem.UpgradeFireratePrice = 2000
GuardSystem.SkinPrice = 1990

local skins = {
    -- defensive = {
    ['grigoriy'] = {
        name = 'Григорий (HL 2)',
        mdl = 'models/monk.mdl'
    },
    ['ilai'] = {
        name = 'Илай (HL 2)',
        mdl = 'models/eli.mdl'
    },
    ['mossman'] = {
        name = 'Моссман (HL 2)',
        mdl = 'models/mossman.mdl'
    },
    ['kabadge'] = {
        name = 'Кабадж (HL 2)',
        mdl = 'models/odessa.mdl'
    },
    ['gomer'] = {
        name = 'Гомер Симпсон',
        mdl = 'models/hellinspector/homerharm/homerfm_pm.mdl'
    },
    ['dipper'] = {
        name = 'Диппер',
        mdl = 'models/nya/dipper.mdl'
    },
    ['zombie_plants'] = {
        name = 'Диско-зомби',
        mdl = 'models/a_thing/pvzgw2/discozombie_pm.mdl'
    },
    ['darcinda'] = {
        name = 'Дарцинда',
        mdl = 'models/darcinda/anon/anon.mdl'
    },
    ['yuudachi'] = {
        name = 'Юдачи',
        mdl = 'models/daniao/yuudachi/yuudachi_player.mdl'
    },

    ['povstanec'] = {
        name = 'Повстанец (HL 2)',
        mdl = 'models/humans/group03/male_07.mdl'
    },
    ['soldier'] = {
        name = 'Солдат (HL 2)',
        mdl = 'models/combine_soldier.mdl'
    },
    ['super_soldier'] = {
        name = 'Супер-солдат (HL 2)',
        mdl = 'models/combine_super_soldier.mdl'
    },
    ['penguin'] = {
        name = 'Пингвин',
        mdl = 'models/griesmar_workshop/smp/penguin/penguin_npc.mdl'
    },
    ['supergirl'] = {
        name = 'Супергёрл',
        mdl = 'models/dclegends/supergirl.mdl'
    },
    ['ulibaka'] = {
        name = 'Улыбака',
        mdl = 'models/splinks/jeff_the_killer/jeff.mdl'
    },
    ['kaneki_agressive'] = {
        name = 'Канеки Кен',
        mdl = 'models/hopwire/tokyoghoul/kanekitorturenpc.mdl'
    },
    ['snoop_dog'] = {
        name = 'Снуп Догг',
        mdl = 'models/player/voikanaa/snoop_dogg_npc.mdl'
    }

    -- aggressive = {

    -- }
}

GuardSystem.Skins = {}

for _, type in ipairs({ 'defensive', 'aggressive' }) do
    for uid, obj in pairs(skins) do
        GuardSystem.Skins[type .. '_' .. uid] = obj
    end
end

GuardSystem.Weapons = {

}

