-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/titles/sh_cfg.lua
local Titles = Cloud.Titles

Titles.Styles = {"static", "rainbow", "wave", "pulse", "bounce"}
Titles.StyleNames = {static = "Static", rainbow = "Rainbow", wave = "Wave", pulse = "Pulse", bounce = "Bounce"}

Titles.MinLength = 3
Titles.MaxLength = 20
Titles.NameMaxLength = 32
Titles.MaxPrice = 2000000000
Titles.SellPercent = 0.1
Titles.Height = 0
Titles.Depth = 16
Titles.Scale = 0.07
Titles.PreviewText = "Your Title"

hook.Add("Cloud.Loaded", "Titles.NotifyType", function()
	DarkRP.AddNotifyType("Titles", Color(255, 120, 200))
end)

Titles.Starter = {
	{kind = "title", name = "The Legend", color = Color(255, 200, 60), price = 50000000},
	{kind = "title", name = "Kingpin", color = Color(170, 110, 255), price = 40000000},
	{kind = "title", name = "Untouchable", color = Color(80, 220, 255), price = 40000000},
	{kind = "title", name = "Big Spender", color = Color(90, 220, 110), price = 35000000},
	{kind = "title", name = "Menace", color = Color(235, 70, 70), price = 30000000},
	{kind = "title", name = "Boss", color = Color(255, 215, 0), price = 30000000},
	{kind = "title", name = "Ghost", color = Color(200, 200, 215), price = 25000000},
	{kind = "title", name = "Hustler", color = Color(235, 140, 0), price = 25000000},
	{kind = "title", name = "Outlaw", color = Color(190, 60, 40), price = 25000000},
	{kind = "title", name = "Night Owl", color = Color(90, 130, 255), price = 20000000},
	{kind = "title", name = "Survivor", color = Color(150, 190, 90), price = 20000000},
	{kind = "title", name = "Rookie", color = Color(240, 240, 240), price = 10000000},
	{kind = "custom", name = "Custom Title", color = Color(240, 240, 240), price = 100000000},
	{kind = "effect", name = "Rainbow", style = "rainbow", price = 50000000},
	{kind = "effect", name = "Wave", style = "wave", price = 40000000},
	{kind = "effect", name = "Pulse", style = "pulse", price = 25000000},
	{kind = "effect", name = "Bounce", style = "bounce", price = 25000000},
}

Titles.BlockedWords = {
	"nigger",
	"nigga",
	"faggot",
	"retard",
	"tranny",
	"nazi",
	"hitler",
}

Titles.BlockedWholeWords = {
	"fag",
	"fags",
	"wog",
	"coon",
	"spic",
	"chink",
	"kike",
	"kys",
	"kkk",
	"rape",
	"rapist",
	"owner",
	"manager",
	"developer",
	"dev",
	"admin",
	"superadmin",
	"headadmin",
	"moderator",
	"mod",
	"staff",
	"vip",
	"support",
	"official",
}

