-- oink.industries
-- lua source: lua/autorun/mediaplayer_extended.lua





local function AddMediaPlayerModel(classname,printname,model,config)
list.Set("SpawnableEntities","mediaplayer_tv_".. classname,{
PrintName=printname,
ClassName="mediaplayer_tv_ext",
Category="Media Player",
DropToFloor=true,
KeyValues={
model=model
}
})

list.Set("MediaPlayerModelConfigs",model,config)
end


scripted_ents.Alias("mediaplayer_tv_ext","mediaplayer_tv")
duplicator.Allow("mediaplayer_tv_ext")

AddMediaPlayerModel(
"console_tv",
"Console TV",
"models/props/cs_militia/tv_console.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(21.5,28.1,46),
width=56,
height=40
}
)

AddMediaPlayerModel(
"big_console_tv",
"Big Console TV",
"models/props/cs_militia/television_console01.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(13.55,24,57),
width=48,
height=36
}
)

AddMediaPlayerModel(
"citizen_radio",
"Citizen Radio",
"models/props_lab/citizenradio.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(8.51,5.73,15.56),
width=17,
height=4
}
)

AddMediaPlayerModel(
"mini_tv",
"Mini TV",
"models/props_lab/monitor01b.mdl",
{
angle=Angle(-89,90,0),
offset=Vector(6.26,5.5,4.95),
width=9,
height=9
}
)

AddMediaPlayerModel(
"crt_monitor",
"CRT Monitor",
"models/props_lab/monitor01a.mdl",
{
angle=Angle(-86,90,0),
offset=Vector(11.81,9.48,11.32),
width=19,
height=15
}
)

AddMediaPlayerModel(
"crt_monitor2",
"CRT Monitor 2",
"models/props_lab/monitor02.mdl",
{
angle=Angle(-82,90,0),
offset=Vector(10.1,9.48,22.6),
width=19,
height=15
}
)

AddMediaPlayerModel(
"microwave",
"Microwave",
"models/props/cs_office/microwave.mdl",
{
angle=Angle(0,180,90),
offset=Vector(13.6,-10.5,14),
width=18,
height=11
}
)

AddMediaPlayerModel(
"standard_tv",
"Standard TV",
"models/props_c17/tv_monitor01.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(5.53,9.46,6.03),
width=15,
height=11
}
)

AddMediaPlayerModel(
"plate_tv_05_075",
"Plate TV (05x075)",
"models/hunter/plates/plate05x075.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-12.11,23.98,1.75),
width=36,
height=24
}
)

AddMediaPlayerModel(
"plate_tv_075_1",
"Plate TV (075x1)",
"models/hunter/plates/plate075x1.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-23.98,23.97,1.75),
width=47,
height=36
}
)

AddMediaPlayerModel(
"plate_tv_1_2",
"Plate TV (1x2)",
"models/hunter/plates/plate1x2.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-23.98,47.7,1.75),
width=95,
height=47
}
)

AddMediaPlayerModel(
"plate_tv_2_3",
"Plate TV (2x3)",
"models/hunter/plates/plate2x3.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-47.7,71.42,1.75),
width=142,
height=95
}
)

AddMediaPlayerModel(
"plate_tv_2_4",
"Plate TV (2x4)",
"models/hunter/plates/plate2x4.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-47.7,95.15,1.75),
width=190,
height=95
}
)

AddMediaPlayerModel(
"plate_tv_3_4",
"Plate TV (3x4)",
"models/hunter/plates/plate3x4.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-71.43,95.15,1.75),
width=190,
height=142
}
)

AddMediaPlayerModel(
"plate_tv_3_5",
"Plate TV (3x5)",
"models/hunter/plates/plate3x5.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-71.43,118.87,1.75),
width=237,
height=142
}
)

AddMediaPlayerModel(
"plate_tv_4_7",
"Plate TV (4x7)",
"models/hunter/plates/plate4x7.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-95.15,166.32,1.75),
width=332,
height=190
}
)

AddMediaPlayerModel(
"plate_tv_4_8",
"Plate TV (4x8)",
"models/hunter/plates/plate4x8.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-95.15,190.05,1.75),
width=380,
height=190
}
)

AddMediaPlayerModel(
"plate_tv_8_16",
"Plate TV (8x16)",
"models/hunter/plates/plate8x16.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-190.05,379.85,2.5),
width=759,
height=380
}
)

AddMediaPlayerModel(
"plate_tv_16_24",
"Plate XL (16x24)",
"models/hunter/plates/plate16x24.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-379.85,569.65,3),
width=1139,
height=769
}
)

AddMediaPlayerModel(
"plate_tv_24_32",
"Plate XL (24x32)",
"models/hunter/plates/plate24x32.mdl",
{
angle=Angle(0,90,0),
offset=Vector(-569.95,759.45,3),
width=1518,
height=1139
}
)

if util.IsValidModel("models/blacknecro/tv_plasma_4_3.mdl")then
 AddMediaPlayerModel(
"wiremod_4_3_tv",
"(Wire) 4:3 TV",
"models/blacknecro/tv_plasma_4_3.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(0.13,28.10,21.5),
width=56,
height=43
}
)
end

if util.IsValidModel("models/kobilica/wiremonitorbig.mdl")then
 AddMediaPlayerModel(
"wiremod_monitor_big",
"(Wire) Monitor Big",
"models/kobilica/wiremonitorbig.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(0.13,11.5,24.43),
width=23,
height=23
}
)
end

if util.IsValidModel("models/kobilica/wiremonitorsmall.mdl")then
 AddMediaPlayerModel(
"wiremod_monitor_small",
"(Wire) Monitor Small",
"models/kobilica/wiremonitorsmall.mdl",
{
angle=Angle(-90,90,0),
offset=Vector(0.13,4.5,9.51),
width=9,
height=9
}
)
end
