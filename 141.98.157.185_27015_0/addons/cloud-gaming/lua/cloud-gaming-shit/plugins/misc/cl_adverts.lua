-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/cl_adverts.lua
local adverts = {
	{Color(220,10,10), "To donate type !donate or visit the forums, you can get custom jobs!"},
	{Color(200,20,20), "To request an admin, type !report"},
	{Color(20,200,20), "Type !store to vist the token shop"},
	{Color(20,200,20), "Type !jobs to vist the job store"},
	{Color(255,50,50), "Visit our forums www.cloud-gaming.co.uk"},
	{Color(100,200,200), "You can edit hitmarkers in the Q menu under utilities"},
	{Color(200,200,250), "Mines are located next to the farm."},
	{Color(200,200,250), "Fishing is located on the beach."},
	{Color(200,50,250), "Type !spins to view the spin gambling system"},
	{Color(200,50,250), "Type !flips to view the flips gambling system"},
	{Color(200,50,250), "Type !crash to play crash with RP cash or tokens"},
	{Color(200,50,250), "Type !gambling to see all the gambling games"},
	{Color(50,200,250), "Join our steam group for tokens by typing !steam"},
	{Color(50,200,250), "Join our discord for tokens by typing !discord"},
	{Color(50,200,250), "Press F1 to enter third person"},
	{Color(250,200,50), "Type !po while looking at a prop to find the owner"},
	{Color(250,200,50), "Create a custom crosshair by going into the F4 menu settings"},
	{Color(200,250,250), "We need staff! To apply: www.cloud-gaming.co.uk/forum/index.php?/forum/7-staff-applications/"},
	{Color(250,50,50), "Type !events to see when the next event is."},
	{Color(100,250,250), "Gazza is where you sell your weed."}
}

local advertTime = 160
local nextAdvert = 1
local black = Color(30, 30, 30)
timer.Create("Cloud.Adverts", advertTime, 0, function()
	if nextAdvert > #adverts then nextAdvert = 1 end
	local advert = adverts[nextAdvert]
	chat.AddText(unpack(table.Add({black, "Info | "}, advert)))
	nextAdvert = nextAdvert + 1
end)

Advert = Advert || {}

function Advert.Register(col, msg)
	table.insert(adverts, {col, msg})
end
