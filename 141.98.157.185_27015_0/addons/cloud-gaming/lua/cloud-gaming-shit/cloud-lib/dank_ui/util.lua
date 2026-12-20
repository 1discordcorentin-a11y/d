-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/util.lua
DankUI.Red = Color(200, 100, 100, 240)
DankUI.Outline = Color(10, 10, 10, 150)
DankUI.LightGrey = Color(55,55,55,100)
DankUI.Orange = Color(255, 69, 50, 230)

local function AddTestContent(pnl, text)
	local p = vgui.Create("DPanel", pnl)
	p:SetSize(pnl:GetWide() - 20, pnl:GetTall() - 20)
	p:Center()
	p.blur_amount = 0

	local nextY = 20
	local btn = vgui.Create("DButton", p)
	btn:SetText("Horizontal moving gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, col, 0.25, 0.75, false, false, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Vertical moving gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, col, 0.25, 0.75, true, true, false, false)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Inner horizontal static gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.InnerGradientBorder(self, w, h, col, true, true, false, false)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Inner vertical static gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.InnerGradientBorder(self, w, h, col, false, false, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Outer vertical static gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.OuterGradientBorder(self, w, h, col, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Outer horiztonal static gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.OuterGradientBorder(self, w, h, col, false, false, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Outer + inner horizontal static")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.InnerGradientBorder(self, w, h, col, true, true)
		DankUI.Element.OuterGradientBorder(self, w, h, col, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Outer + inner vertical static")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.InnerGradientBorder(self, w, h, col, false, false, true, true)
		DankUI.Element.OuterGradientBorder(self, w, h, col, false, false, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Horizontal moving inner, static outer")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.OuterGradientBorder(self, w, h, col, true, true)
		DankUI.Element.MovingGradient(self, w, h, col, 0.25, 0.75, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Horizontal moving inner, static outer")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.OuterGradientBorder(self, w, h, col, false, false, true, true)
		DankUI.Element.MovingGradient(self, w, h, col, 0.25, 0.75, false, false, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Top moving gradient")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, col, 0.5, 1, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Bottom moving graident")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.MovingGradient(self, w, h, col, 0.1, 0.5, false, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Cba to name 1")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.InnerGradientBorder(self, w, h, col, true, true)
		DankUI.Element.OuterGradientBorder(self, w, h, col, true, true)
		DankUI.Element.MovingGradient(self, w, h, col, 0.25, 0.75, true, true, false, false)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10

	local btn = vgui.Create("DButton", p)
	btn:SetText("Cba to name 2")
	btn:SetSize(300, 45)
	btn.Style = function(self, w, h, col)
		DankUI.Element.InnerGradientBorder(self, w, h, col, true, true)
		DankUI.Element.OuterGradientBorder(self, w, h, col, true, true)
		DankUI.Element.MovingGradient(self, w, h, col, 0.25, 0.75, false, false, true, true)
	end
	btn:SetPos(p:GetWide() / 2 - btn:GetWide() / 2, nextY)
	nextY = btn.y + btn:GetTall() + 10
end

concommand.Add("poo2", function()
	local nav = vgui.Create("dank_ui.top_menu")
	nav:SetSize(600, 850)
	nav:Center()
	nav:SetLastPage("home")
	nav:MakePopup()

	local pnl = vgui.Create("DPanel", nav)
	nav:AddPage("home", pnl)
	AddTestContent(pnl, "This is a mother fucking test")
	nav:AddExitButton()
end)

local blur = Material('pp/blurscreen')
function DankUI.Blur(panel, amount) -- Thanks nutscript
	local x, y = panel:LocalToScreen(0, 0)
	local scrW, scrH = ScrW(), ScrH()
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(blur)
	for i = 1, 3 do
		blur:SetFloat('$blur', (i / 3) * (amount or 6))
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
	end
end

function DankUI.CreateLabel(parent, text, font)
	local label = vgui.Create("DLabel", parent)
	label:SetText(text)
	label:SetFont(font)
	label:SizeToContents()
	label:SetWide(label:GetWide() + 1)
	return label
end

function DankUI.DrawOutlinedRect(x, y, w, h, a)
	surface.SetDrawColor(Color(35,35,35, a and a or 240))
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, w, h)
end

function DankUI.WordWrap(font, text, width)
	surface.SetFont(font)
	
	local sw, sh = surface.GetTextSize(" ")
	local ret = {}
	
	local w = 0
	local s = ""
	for i, l in pairs(string.Explode("\n", text, false)) do
		for k, v in pairs(string.Explode(" ", l)) do
			local neww = surface.GetTextSize(v)
			
			if (w + neww >= width) then
				table.insert(ret, s)
				w = neww + sw
				s = v .. " "
			else
				s = s .. v .. " "
				w = w + neww + sw
			end
		end
		table.insert(ret, s)
		w = 0
		s = ""
	end
	
	table.insert(ret, s)
	
	return ret
end

function DankUI.DrawTextBox(w, h, text, title)
	local frame = vgui.Create("dank_ui.frame")
	frame:SetTitle(title)
	frame:SetSize(w, h)
	frame:MakePopup()
	local wrap = DankUI.WordWrap("dank_ui.small", text, w - 10)
	local nextY = 30
	for k, v in ipairs(wrap) do
		local text = DankUI.CreateLabel(frame, v, "dank_ui.small")
		text:SetPos(5, nextY)
		nextY = nextY + text:GetTall()
	end
	frame:SetHeight(nextY)
	frame:Center()
	return frame
end

function draw.Arc(cx,cy,radius,thickness,startang,endang,roughness,color)
	surface.SetDrawColor(color)
	surface.DrawArc(surface.PrecacheArc(cx,cy,radius,thickness,startang,endang,roughness))
end

function surface.PrecacheArc(cx,cy,radius,thickness,startang,endang,roughness)
	local triarc = {}
	-- local deg2rad = math.pi / 180

	-- Define step
	local roughness = math.max(roughness or 1, 1)
	local step = roughness

	-- Correct start/end ang
	local startang,endang = startang or 0, endang or 0

	if startang > endang then
		step = math.abs(step) * -1
	end

	-- Create the inner circle's points.
	local inner = {}
	local r = radius - thickness
	for deg=startang, endang, step do
		local rad = math.rad(deg)
		-- local rad = deg2rad * deg
		local ox, oy = cx+(math.cos(rad)*r), cy+(-math.sin(rad)*r)
		table.insert(inner, {
			x=ox,
			y=oy,
			u=(ox-cx)/radius + .5,
			v=(oy-cy)/radius + .5,
		})
	end


	-- Create the outer circle's points.
	local outer = {}
	for deg=startang, endang, step do
		local rad = math.rad(deg)
		-- local rad = deg2rad * deg
		local ox, oy = cx+(math.cos(rad)*radius), cy+(-math.sin(rad)*radius)
		table.insert(outer, {
			x=ox,
			y=oy,
			u=(ox-cx)/radius + .5,
			v=(oy-cy)/radius + .5,
		})
	end


	-- Triangulize the points.
	for tri=1,#inner*2-2 do -- twice as many triangles as there are degrees.
		local p1,p2,p3
		p1 = outer[math.floor(tri/2)+1]
		p3 = inner[math.floor((tri+1)/2)+1]
		if tri%2 == 0 then --if the number is even use outer.
			p2 = outer[math.floor((tri+1)/2)]
		else
			p2 = inner[math.floor((tri+1)/2)]
		end

		table.insert(triarc, {p1,p2,p3})
	end

	-- Return a table of triangles to draw.
	return triarc

end

function surface.DrawArc(arc) //Draw a premade arc.
	for k,v in ipairs(arc) do
		surface.DrawPoly(v)
	end
end

function DankUI.LoadingCircle(time)
	local width = ScrW()
    local height = ScrH()
	local duration = CurTime() + time

    hook.Add("HUDPaint", "DankUI.LoadingCircle", function()
        draw.Arc(width/2, height/2, 18, 6, (duration-CurTime())*360/time, 360, 1, Color(255, 255, 255))
    end)
	timer.Create("LoadingCircle", time, 1, function()
		hook.Remove("HUDPaint", "DankUI.LoadingCircle")
	end)
end

function DankUI.RemoveLoardingCircle()
	hook.Remove("HUDPaint", "DankUI.LoadingCircle")
	timer.Remove("LoadingCircle")
end

--[[
    A Simple Garry's mod drawing library
    Copyright (C) 2016 Bull [STEAM_0:0:42437032] [76561198045139792]
    You can use this anywhere for any purpose as long as you acredit the work to the original author with this notice.
    Optionally, if you choose to use this within your own software, it would be much appreciated if you could inform me of it.
    I love to see what people have done with my code! :)
]]--

file.CreateDir("downloaded_assets")

local exists = file.Exists
local write = file.Write
local fetch = http.Fetch
local white = Color( 255, 255, 255 )
local surface = surface
local crc = util.CRC
local _error = Material("error")

local mats = {}
local fetchedavatars = {}

local function fetch_asset(url)
	if not url then return _error end

	if mats[url] then
		return mats[url]
	end

	local crc = crc(url)

	if exists("downloaded_assets/" .. crc .. ".png", "DATA") then
		mats[url] = Material("data/downloaded_assets/" .. crc .. ".png")

		return mats[url]
	end

	mats[url] = _error

	fetch(url, function(data)
		write("downloaded_assets/" .. crc .. ".png", data)
		mats[url] = Material("data/downloaded_assets/" .. crc .. ".png")
	end)

	return mats[url]
end
function DankUI.URLMaterial(url, cback)
	if not url then return _error end

	if mats[url] then
		cback(mats[url])
	end

	local crc = crc(url)

	if exists("downloaded_assets/" .. crc .. ".png", "DATA") then
		mats[url] = Material("data/downloaded_assets/" .. crc .. ".png")

		cback(mats[url])
	end

	fetch(url, function(data)
		write("downloaded_assets/" .. crc .. ".png", data)
		local mat = Material("data/downloaded_assets/" .. crc .. ".png")
		mats[url] = mat 
		cback(mat)
	end)
end

local function fetchAvatarAsset( id64, size )
	id64 = id64 or "BOT"
	size = size == "medium" and "medium" or size == "small" and "" or size == "large" and "full" or ""

	if fetchedavatars[ id64 .. " " .. size ] then
		return fetchedavatars[ id64 .. " " .. size ]
	end

	fetchedavatars[ id64 .. " " .. size ] = id64 == "BOT" and "http://steamcdn-a.akamaihd.net/steamcommunity/public/images/avatars/09/09962d76e5bd5b91a94ee76b07518ac6e240057a_full.jpg" or "http://i.imgur.com/uaYpdq7.png"
	if id64 == "BOT" then return end
	fetch("http://steamcommunity.com/profiles/" .. id64 .. "/?xml=1",function( body )
		local link = body:match("http://cdn.akamai.steamstatic.com/steamcommunity/public/images/avatars/.-jpg")
		if not link then return end

		fetchedavatars[ id64 .. " " .. size ] = link:Replace( ".jpg", ( size ~= "" and "_" .. size or "") .. ".jpg")
	end)
end

function draw.WebImage( url, x, y, width, height, color, angle, cornerorigin )
	color = color or white

	surface.SetDrawColor( color.r, color.g, color.b, color.a )
	surface.SetMaterial( fetch_asset( url ) )
	if not angle then
		surface.DrawTexturedRect( x, y, width, height)
	else
		if not cornerorigin then
			surface.DrawTexturedRectRotated( x, y, width, height, angle )
		else
			surface.DrawTexturedRectRotated( x + width / 2, y + height / 2, width, height, angle )
		end
	end
end

function draw.SteamAvatar( avatar, res, x, y, width, height, color, ang, corner )
	draw.WebImage( fetchAvatarAsset( avatar, res ), x, y, width, height, color, ang, corner )
end
