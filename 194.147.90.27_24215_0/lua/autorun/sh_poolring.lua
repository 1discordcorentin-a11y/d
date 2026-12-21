-- oink.industries
-- lua source: lua/autorun/sh_poolring.lua
list.Set("Vehicles","Ring_1",{
Name="Надувной круг",
Model="models/env/misc/pool_r_ring/pool_r_ring1.mdl",
Class="prop_vehicle_prisoner_pod",

Offset=24,

KeyValues={
vehiclescript="scripts/vehicles/prisoner_pod.txt",
limitview="0"
},
Members={
HandleAnimation=HandleRollercoasterAnimation,
}
})
