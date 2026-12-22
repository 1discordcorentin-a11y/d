-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/progression/sh_emp_access.lua
-- Les opérateurs sans spécialisation héritent du droit de leur branche.
-- Les tireurs déjà autorisés gardent leurs lanceurs et leurs munitions.
return {
    branches = {"beta7", "echo12"},
    specializations = {
        "delta4_infiltration", "delta45_ingenieur", "nu7_genie", "spectre_spirits",
        "nu7_operateur", "nu7_infanterie_mechanise", "spectre_sector",
    },
}

