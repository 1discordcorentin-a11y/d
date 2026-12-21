-- oink.industries
-- lua source: lua/autorun/client/morephysprops.lua
language.Add("physprop.phx_tire_normal","PHX Tire Normal")
language.Add("physprop.jeeptire","Jeep Tire")
language.Add("physprop.jalopytire","Jalopy Tire")
language.Add("physprop.metalvehicle","Metal Vehicle")

list.Set("PhysicsMaterials","#physprop.phx_tire_normal",{physprop_material="phx_tire_normal"})
list.Set("PhysicsMaterials","#physprop.jeeptire",{physprop_material="jeeptire"})
list.Set("PhysicsMaterials","#physprop.jalopytire",{physprop_material="jalopytire"})
list.Set("PhysicsMaterials","#physprop.metalvehicle",{physprop_material="metalvehicle"})
