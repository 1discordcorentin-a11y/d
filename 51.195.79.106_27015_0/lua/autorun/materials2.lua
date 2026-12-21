-- oink.industries
-- lua source: lua/autorun/materials2.lua
AddCSLuaFile()

-- colormater pls

//list of the lists of materials
list.Set( "MaterialsLists", "Default",				{ colmat_LastMatList = "OverrideMaterialsDefault", colmat_materiallist = "OverrideMaterialsDefault" })
list.Set( "MaterialsLists", "Extra Materials 3.0",	{ colmat_LastMatList = "OverrideMaterialsMore", colmat_materiallist = "OverrideMaterialsMore" })
list.Set( "MaterialsLists", "PHX",					{ colmat_LastMatList = "OverrideMaterialsPHX", colmat_materiallist = "OverrideMaterialsPHX" })
list.Set( "MaterialsLists", "Material EX",			{ colmat_LastMatList = "OverrideMaterialsEX", colmat_materiallist = "OverrideMaterialsEX" })
list.Set( "MaterialsLists", "Extras",				{ colmat_LastMatList = "OverrideMaterialsExtra", colmat_materiallist = "OverrideMaterialsExtra" })
list.Set( "MaterialsLists", "All",					{ colmat_LastMatList = "OverrideMaterials", colmat_materiallist = "OverrideMaterials" })



//Default ones so we can list them with out any others that may have added
list.Add( "OverrideMaterialsDefault", "noiwex/grass" )
list.Add( "OverrideMaterialsDefault", "noiwex/sand" )

list.Add( "OverrideMaterialsDefault", "models/wireframe" )
list.Add( "OverrideMaterialsDefault", "debug/env_cubemap_model" )
list.Add( "OverrideMaterialsDefault", "models/shadertest/shader3" )
list.Add( "OverrideMaterialsDefault", "models/shadertest/shader4" )
list.Add( "OverrideMaterialsDefault", "models/shadertest/shader5" )
list.Add( "OverrideMaterialsDefault", "models/shiny" )
list.Add( "OverrideMaterialsDefault", "models/debug/debugwhite" )
list.Add( "OverrideMaterialsDefault", "Models/effects/comball_sphere" )
list.Add( "OverrideMaterialsDefault", "Models/effects/comball_tape" )
list.Add( "OverrideMaterialsDefault", "Models/effects/splodearc_sheet" )
list.Add( "OverrideMaterialsDefault", "Models/effects/vol_light001" )
list.Add( "OverrideMaterialsDefault", "models/props_combine/stasisshield_sheet" )
list.Add( "OverrideMaterialsDefault", "models/props_combine/portalball001_sheet" )
list.Add( "OverrideMaterialsDefault", "models/props_combine/com_shield001a" )
list.Add( "OverrideMaterialsDefault", "models/props_c17/frostedglass_01a" )
list.Add( "OverrideMaterialsDefault", "models/props_lab/Tank_Glass001" )
list.Add( "OverrideMaterialsDefault", "models/props_combine/tprings_globe" )
list.Add( "OverrideMaterialsDefault", "models/rendertarget" )
list.Add( "OverrideMaterialsDefault", "models/screenspace" )
list.Add( "OverrideMaterialsDefault", "brick/brick_model" )
list.Add( "OverrideMaterialsDefault", "models/props_pipes/GutterMetal01a" )
list.Add( "OverrideMaterialsDefault", "models/props_pipes/Pipesystem01a_skin3" )
list.Add( "OverrideMaterialsDefault", "models/props_wasteland/wood_fence01a" )
list.Add( "OverrideMaterialsDefault", "models/props_foliage/tree_deciduous_01a_trunk" )
list.Add( "OverrideMaterialsDefault", "models/props_c17/FurnitureFabric003a" )
list.Add( "OverrideMaterialsDefault", "models/props_c17/FurnitureMetal001a" )
list.Add( "OverrideMaterialsDefault", "models/props_c17/paper01" )
list.Add( "OverrideMaterialsDefault", "models/flesh" )


//Extra Materials 3.0
list.Add( "OverrideMaterialsMore", "models/props_c17/metalladder001" )
list.Add( "OverrideMaterialsMore", "models/props_c17/metalladder002" )
list.Add( "OverrideMaterialsMore", "models/props_c17/metalladder003" )
list.Add( "OverrideMaterialsMore", "models/props_debris/metalwall001a" )
list.Add( "OverrideMaterialsMore", "models/props_canal/metalwall005b" )
list.Add( "OverrideMaterialsMore", "models/props_combine/metal_combinebridge001" )
list.Add( "OverrideMaterialsMore", "models/props_interiors/metalfence007a" )
list.Add( "OverrideMaterialsMore", "models/props_pipes/pipeset_metal02" )
list.Add( "OverrideMaterialsMore", "models/props_pipes/pipeset_metal" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/metal_tram001a" )
list.Add( "OverrideMaterialsMore", "models/props_canal/metalcrate001d" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/rockcliff02b" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/rockcliff02c" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/rockcliff04a" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/rockcliff02a" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/dirtwall001a" )
list.Add( "OverrideMaterialsMore", "models/props_foliage/oak_tree01" )
list.Add( "OverrideMaterialsMore", "models/props_combine/combinethumper002" )
list.Add( "OverrideMaterialsMore", "models/props_combine/tprotato1_sheet" )
list.Add( "OverrideMaterialsMore", "models/props_combine/pipes01" )
list.Add( "OverrideMaterialsMore", "models/combine_advisor/body9" )
list.Add( "OverrideMaterialsMore", "models/props_c17/furniturefabric002a" )
list.Add( "OverrideMaterialsMore", "models/props_debris/plasterwall021a" )
list.Add( "OverrideMaterialsMore", "models/props_debris/plasterwall009d" )
list.Add( "OverrideMaterialsMore", "models/props_debris/plasterwall034a" )
list.Add( "OverrideMaterialsMore", "models/props_debris/plasterwall039c" )
list.Add( "OverrideMaterialsMore", "models/props_debris/plasterwall040c" )
list.Add( "OverrideMaterialsMore", "models/props_debris/concretefloor013a" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/concretefloor010a" )
list.Add( "OverrideMaterialsMore", "models/props_debris/concretewall019a" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/concretewall064b" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/concretewall066a" )
list.Add( "OverrideMaterialsMore", "models/props_lab/warp_sheet" )
list.Add( "OverrideMaterialsMore", "models/combine_scanner/scanner_eye" )
list.Add( "OverrideMaterialsMore", "models/props_debris/building_template012d" )
list.Add( "OverrideMaterialsMore", "models/props_combine/tprings_sheet" )
list.Add( "OverrideMaterialsMore", "models/weapons/v_crowbar/crowbar_cyl" )
list.Add( "OverrideMaterialsMore", "models/weapons/v_stunbaton/w_shaft01a" )
list.Add( "OverrideMaterialsMore", "models/props_wasteland/lighthouse_stairs" )
list.Add( "OverrideMaterialsMore", "models/props_c17/frostedglass_01a_dx60" )
list.Add( "OverrideMaterialsMore", "models/props_canal/rock_riverbed01a" )
list.Add( "OverrideMaterialsMore", "models/props_canal/canalmap_sheet" )
list.Add( "OverrideMaterialsMore", "models/props_canal/coastmap_sheet" )
list.Add( "OverrideMaterialsMore", "models/effects/slimebubble_sheet" )
list.Add( "OverrideMaterialsMore", "models/props_lab/generatorconsole_disp" )
list.Add( "OverrideMaterialsMore", "models/props_combine/combine_interface_disp" )
list.Add( "OverrideMaterialsMore", "models/props_combine/health_charger_glass" )
list.Add( "OverrideMaterialsMore", "models/props_lab/xencrystal_sheet" )
list.Add( "OverrideMaterialsMore", "models/weapons/v_crossbow/rebar_glow" )
list.Add( "OverrideMaterialsMore", "models/props_combine/prtl_sky_sheet" )
list.Add( "OverrideMaterialsMore", "models/vortigaunt/pupil" )
list.Add( "OverrideMaterialsMore", "models/combine_advisor/mask" )


//PHX Materials
list.Add( "OverrideMaterialsPHX", "phoenix_storms/Airboat" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/Blue_steel" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/FuturisticTrackRamp_1-2" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/Indenttiles2" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/Indenttiles_1-2" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/MetalSet_1-2" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/Metalfloor_2-3" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/OfficeWindow_1-1" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/airboat_blur02" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/amraam" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/barrel" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/barrel_fps" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/black_chrome" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/bluemetal" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/bomb" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/camera" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/cannon" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/car_tire" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/chrome" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/cigar" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/cube" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/dome" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/dome_side" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/egg" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/explo_barrel" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/fender" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/fender_chrome" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/fender_white" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/fender_wood" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/future_vents" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/gear" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/gear_top" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/glass" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/grey_chrome" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/grey_steel" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/heli" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/iron_rails" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/lag_sign" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/metal" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/metal_plate" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/metal_wheel" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/metalbox" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/metalbox2" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/metalfence004a" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/middle" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/mrref2" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/mrtire" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/output_jack" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/plastic" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/point1" )
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/black")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/bluelight")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/chrome")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/darkblue")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/darkgrey")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/glass")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/interior_sides")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/interior_top")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/metalbox2")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/panel")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/redlight")
list.Add( "OverrideMaterialsPHX", "phoenix_storms/pack2/train_floor")


//Even more materials from Material EX
//HL2
list.Add( "OverrideMaterialsEX", "models/airboat/airboat_blur02" )
list.Add( "OverrideMaterialsEX", "models/alyx/emptool_glow" )
list.Add( "OverrideMaterialsEX", "models/antlion/antlion_innards" )
list.Add( "OverrideMaterialsEX", "models/barnacle/roots" )
list.Add( "OverrideMaterialsEX", "models/dog/eyeglass" )
list.Add( "OverrideMaterialsEX", "models/effects/comball_glow1" )
list.Add( "OverrideMaterialsEX", "models/effects/comball_glow2" )
list.Add( "OverrideMaterialsEX", "models/effects/portalrift_sheet" )
list.Add( "OverrideMaterialsEX", "models/effects/splode1_sheet" )
list.Add( "OverrideMaterialsEX", "models/effects/splode_sheet" )
--list.Add( "OverrideMaterialsEX", "models/error/new light1" )
list.Add( "OverrideMaterialsEX", "models/gibs/woodgibs/woodgibs01" )
list.Add( "OverrideMaterialsEX", "models/gibs/woodgibs/woodgibs02" )
list.Add( "OverrideMaterialsEX", "models/gibs/woodgibs/woodgibs03" )
list.Add( "OverrideMaterialsEX", "models/gibs/metalgibs/metal_gibs" )
list.Add( "OverrideMaterialsEX", "models/items/boxsniperrounds" )
list.Add( "OverrideMaterialsEX", "models/player/player_chrome1" )
list.Add( "OverrideMaterialsEX", "models/props_animated_breakable/smokestack/brickwall002a" )
list.Add( "OverrideMaterialsEX", "models/props_building_details/courtyard_template001c_bars" )
list.Add( "OverrideMaterialsEX", "models/props_buildings/destroyedbuilldingwall01a" )
list.Add( "OverrideMaterialsEX", "models/props_c17/furniturefabric001a" )
list.Add( "OverrideMaterialsEX", "models/props_c17/gate_door02a" )
list.Add( "OverrideMaterialsEX", "models/props_canal/canal_bridge_railing_01a" )
list.Add( "OverrideMaterialsEX", "models/props_canal/canal_bridge_railing_01b" )
list.Add( "OverrideMaterialsEX", "models/props_canal/canal_bridge_railing_01c" )
list.Add( "OverrideMaterialsEX", "models/props_combine/citadel_cable" )
list.Add( "OverrideMaterialsEX", "models/props_combine/citadel_cable_b" )
list.Add( "OverrideMaterialsEX", "models/props_combine/combine_monitorbay_disp" )
list.Add( "OverrideMaterialsEX", "models/props_combine/pipes03" )
list.Add( "OverrideMaterialsEX", "models/props_combine/stasisfield_beam" )
list.Add( "OverrideMaterialsEX", "models/props_debris/building_template010a" )
list.Add( "OverrideMaterialsEX", "models/props_debris/building_template022j" )
list.Add( "OverrideMaterialsEX", "models/props_debris/composite_debris" )
list.Add( "OverrideMaterialsEX", "models/props_debris/concretefloor020a" )
list.Add( "OverrideMaterialsEX", "models/props_debris/plasterceiling008a" )
list.Add( "OverrideMaterialsEX", "models/props_debris/plasterwall034d" )
list.Add( "OverrideMaterialsEX", "models/props_debris/tilefloor001c" )
list.Add( "OverrideMaterialsEX", "models/props_foliage/driftwood_01a" )
list.Add( "OverrideMaterialsEX", "models/props_junk/plasticcrate01a" )
list.Add( "OverrideMaterialsEX", "models/props_junk/plasticcrate01b" )
list.Add( "OverrideMaterialsEX", "models/props_junk/plasticcrate01c" )
list.Add( "OverrideMaterialsEX", "models/props_junk/plasticcrate01d" )
list.Add( "OverrideMaterialsEX", "models/props_junk/plasticcrate01e" )
list.Add( "OverrideMaterialsEX", "models/props_lab/cornerunit_cloud" )
list.Add( "OverrideMaterialsEX", "models/props_lab/door_klab01" )
list.Add( "OverrideMaterialsEX", "models/props_lab/security_screens" )
list.Add( "OverrideMaterialsEX", "models/props_lab/security_screens2" )
list.Add( "OverrideMaterialsEX", "models/props_pipes/destroyedpipes01a" )
list.Add( "OverrideMaterialsEX", "models/props_pipes/pipemetal001a" )
list.Add( "OverrideMaterialsEX", "models/props_pipes/pipesystem01a_skin1" )
list.Add( "OverrideMaterialsEX", "models/props_pipes/pipesystem01a_skin2" )
list.Add( "OverrideMaterialsEX", "models/props_vents/borealis_vent001" )
list.Add( "OverrideMaterialsEX", "models/props_vents/borealis_vent001b" )
list.Add( "OverrideMaterialsEX", "models/props_vents/borealis_vent001c" )
list.Add( "OverrideMaterialsEX", "models/props_wasteland/quarryobjects01" )
list.Add( "OverrideMaterialsEX", "models/props_wasteland/rockgranite02a" )
list.Add( "OverrideMaterialsEX", "models/props_wasteland/tugboat01" )
list.Add( "OverrideMaterialsEX", "models/props_wasteland/tugboat02" )
list.Add( "OverrideMaterialsEX", "models/props_wasteland/wood_fence01a_skin2" )
list.Add( "OverrideMaterialsEX", "models/roller/rollermine_glow" )
--list.Add( "OverrideMaterialsEX", "models/weapons/v_grenade/grenade body" )
list.Add( "OverrideMaterialsEX", "models/weapons/v_smg1/texture5" )
list.Add( "OverrideMaterialsEX", "models/weapons/w_smg1/smg_crosshair" )
--list.Add( "OverrideMaterialsEX", "models/weapons/v_slam/new light1" )
//Counter-Strike Source
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/dollar" )
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/fireescapefloor" )
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/metal_stairs1" )
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/moneywrap" )
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/moneywrap02" )
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/moneytop" )
list.Add( "OverrideMaterialsEX", "models/props/cs_assault/pylon" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/boulder01" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/milceil001" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/militiarock" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/militiarockb" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/milwall006" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/rocks01" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/roofbeams01" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/roofbeams02" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/roofbeams03" )
list.Add( "OverrideMaterialsEX", "models/props/CS_militia/RoofEdges" )
list.Add( "OverrideMaterialsEX", "models/props/cs_office/clouds" )
list.Add( "OverrideMaterialsEX", "models/props/cs_office/file_cabinet2" )
list.Add( "OverrideMaterialsEX", "models/props/cs_office/file_cabinet3" )
list.Add( "OverrideMaterialsEX", "models/props/cs_office/screen" )
list.Add( "OverrideMaterialsEX", "models/props/cs_office/snowmana" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/de_inferno_boulder_03" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/infflra" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/infflrd" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/inftowertop" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/offwndwb_break" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/roofbits" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/tileroof01" )
list.Add( "OverrideMaterialsEX", "models/props/de_inferno/woodfloor008a" )
list.Add( "OverrideMaterialsEX", "models/props/de_nuke/nukconcretewalla" )
list.Add( "OverrideMaterialsEX", "models/props/de_nuke/nukecardboard" )
list.Add( "OverrideMaterialsEX", "models/shadertest/predator" )

//some more
//COMBINE
list.Add( "OverrideMaterialsExtra", "models/props_combine/masterinterface01c" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/tpballglow" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/combine_door01_glass" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/Combine_Citadel001" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/combine_fenceglow" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/combine_intmonitor001_disp" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/masterinterface_alert" )
list.Add( "OverrideMaterialsExtra", "models/props_combine/weaponstripper_sheet" )
list.Add( "OverrideMaterialsExtra", "models/Combine_Helicopter/helicopter_bomb01" )
//STUFF
list.Add( "OverrideMaterialsExtra", "models/dav0r/hoverball" )
list.Add( "OverrideMaterialsExtra", "models/props_junk/ravenholmsign_sheet" )
list.Add( "OverrideMaterialsExtra", "models/props_junk/TrafficCone001a" )
list.Add( "OverrideMaterialsExtra", "models/Items/boxart1" )
list.Add( "OverrideMaterialsExtra", "models/props/de_tides/clouds" )
list.Add( "OverrideMaterialsExtra", "models/props_c17/fisheyelens" )
list.Add( "OverrideMaterialsExtra", "models/props/cs_office/offinspa" )
list.Add( "OverrideMaterialsExtra", "models/props/cs_office/offinspb" )
list.Add( "OverrideMaterialsExtra", "models/props/cs_office/offinspc" )
list.Add( "OverrideMaterialsExtra", "models/props/cs_office/offinspd" )
list.Add( "OverrideMaterialsExtra", "models/props/cs_office/offinspf" )
list.Add( "OverrideMaterialsExtra", "models/props/cs_office/offinspg" )
list.Add( "OverrideMaterialsExtra", "models/balloon/balloon_hl2" )
list.Add( "OverrideMaterialsExtra", "models/balloon/balloon_nips" )
list.Add( "OverrideMaterialsExtra", "models/balloon/balloon_milfman" )


//Put my list in to the normal one but don't put in duplicates
local AllMats = {}
for _,mat in pairs(list.Get( "OverrideMaterials" ) ) do
	AllMats[ mat ] = mat
end
for k,v in pairs(list.Get( "MaterialsLists" ) ) do
	if (v.colmat_materiallist ~= nil and v.colmat_materiallist ~= "OverrideMaterials") then
		for _,mat in pairs( list.Get( v.colmat_materiallist ) ) do
			if (!AllMats[ mat ]) then
				list.Add( "OverrideMaterials", mat )
				AllMats[ mat ] = mat
			end
		end
	end
end

