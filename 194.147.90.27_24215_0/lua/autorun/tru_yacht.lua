-- oink.industries
-- lua source: lua/autorun/tru_yacht.lua
list.Set("Vehicles","Yacht_1",{
Name="Яхта",
Class="prop_vehicle_airboat",

Model="models/tru/yacht_a.mdl",
Animation="drive_jeep",
HeadLights={
Light1={Pos=Vector(-105,-355,245),Ang=Angle(0,-10,85)},
Light2={Pos=Vector(105,-355,245),Ang=Angle(0,10,85)},
Light3={Pos=Vector(-50,-75,213),Ang=Angle(0,0,-48)},
Light4={Pos=Vector(48,-75,213),Ang=Angle(0,0,-48)}
},
Horn={Sound="air_horn.mp3",Pitch=90},
KeyValues={vehiclescript="scripts/vehicles/yacht.txt"}
})
