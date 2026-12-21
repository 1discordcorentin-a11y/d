-- oink.industries
-- lua source: lua/nxesc/news.lua
local PANEL = {}

surface.CreateFont("NxEsc-News-Text1", {
	font = "Roboto",
	extended = true,
	size = yscale(28),
	weight = 300,
	antialias = true,
})

surface.CreateFont("NxEsc-News-Text2", {
	font = "Roboto",
	extended = true,
	size = yscale(16),
	weight = 300,
	antialias = true,
})

local white = Color(200, 200, 200, 200)

function PANEL:Init()
	self:SetText("")
	local info = self:Add("Panel")
	self.info = info
	info:SetText""
	info:SetTall(yscale(64))
	info:Dock(BOTTOM)
	info:DockPadding(yscale(18), yscale(10), yscale(18), yscale(10))
	info:SetMouseInputEnabled(false)

	info.Paint = function(s, w, h)
		local col = Color(0, 0, 0, 127)

		if self:IsDown() or self.m_bSelected then
			col = Color(0, 71, 145, 127)
		elseif self.Hovered then
			col = Color(0, 87, 184, 127)
		end

		surface.SetDrawColor(col)
		surface.DrawRect(0, 0, w, h)
	end

	local lbl1 = info:Add("DLabel")
	self.lbl1 = lbl1
	lbl1:SetMouseInputEnabled(false)
	lbl1:Dock(TOP)
	lbl1:SetText("Loading...")
	lbl1:SetFont("NxEsc-News-Text1")
	lbl1:SetTextColor(color_white)
	lbl1:SizeToContents()

	local lbl2 = info:Add("DLabel")
	self.lbl2 = lbl2
	lbl2:SetMouseInputEnabled(false)
	lbl2:Dock(TOP)
	lbl2:SetText("-")
	lbl2:SetFont("NxEsc-News-Text2")
	lbl2:SetTextColor(Color(255, 255, 255, 127))
	lbl2:SizeToContents()

	local pic = self:Add("DHTML")
	self.pic = pic
	pic:Dock(FILL)
	pic:SetMouseInputEnabled(false)
	pic:SetKeyboardInputEnabled(false)

	--background-image: url('asset://garrysmod/data/nxserv/dbe0e1b1b44070c5922e89f77fa4ad070b7702c5.jpg');
	pic:SetHTML[[<body style="margin: 0; background-color: #005bbb; background-size: cover; background-position: center; overflow: hidden;"></body>]]

	--[[
	pic.PaintOver = function(_, w, h)
		surface.SetDrawColor(Color(0, 87, 184))
		surface.DrawRect(0, h - 3, w * (RealTime()/3%1), 3)
	end
	]]

	pic.PaintOver = function(_, w, h)
		local col

		if self:IsDown() or self.m_bSelected then
			col = Color(0, 71, 145, 16)
		elseif self.Hovered then
			col = Color(0, 87, 184, 16)
		end

		if col then
			surface.SetDrawColor(col)
			surface.DrawRect(0, 0, w, h)
		end
	end

	self:Update()

	net.Receive("UpdateNews", function()
		if IsValid(self) then
			self:Update(net.ReadBool())
		end
	end)
end

function PANEL:Update(echo)
	local lng = nxlocale.getLanguage()
	http.Fetch("https://" .. nxui.webHost .. "/api/news/latest?lng=" .. lng .. "&gamemode=" .. GAMEMODE_NAME .. "&shopregion=" .. server.region.shop, function(body)
		local json = util.JSONToTable(body)

		if not json then
			print("[ESC] Couldn't update news, JSON isn't valid")
			return
		end

		local post = json.posts[1]
		if post.url then
			self.url = post.url
		else
			self.url = ("https://" .. nxui.webHost .. "/news/%s?lng=%s&utm_source=esc"):format(post.canonical, lng)
		end

		self.lbl1:SetText(post.title)
		self.lbl1:SizeToContents()
		self.lbl2:SetText(post.content:gsub("&mdash;", "—"))
		self.lbl2:SizeToContents()

		if post.headline_image then
			local imageUrl = post.headline_image or ""
			if not nxui.isCEF then
				imageUrl = imageUrl:gsub("https://", "http://")
			end

			self.pic:SetVisible(true)
			self.pic:SetHTML(([[<body style="margin: 0; background-color: #005bbb; background-image: url('%s'); background-size: cover; background-position: center; overflow: hidden;"></body>]]):format(imageUrl))
			self:SetTall(yscale(290))
		else
			self.pic:SetVisible(false)
			self:SetTall(self.info:GetTall())
		end

		if echo then
			ray.Print(Color(2, 126, 255), post.title, color_white, " [ESC]")
		end
	end)
end

function PANEL:Think()
	if self.Hovered and not self.wasHovered then
		surface.PlaySound("ambient/water/rain_drip1.wav")
	end

	self.wasHovered = self.Hovered
end

function PANEL:Click(...)
	if self.url then
		if self.url:StartWith("shop:") then
			local itemClass = self.url:match("shop:(.*)")
			local item = nxshop.Items[itemClass]

			spawnedMenuContainer:Close()
			nxshop.showShop()
			nxshop.spawnedShop:InvalidateLayout(true)
			if item then
				nxshop.spawnedShop:SetItem(item)
			end
		else
			gui.OpenURL(self.url)
		end
	end
end

function PANEL:DoClick(...)
	surface.PlaySound("ambient/water/rain_drip3.wav")

	return self:Click(...)
end

function PANEL:Paint(w, h)
	DisableClipping( true )
	self:GetSkin().tex.Shadow( -4, -4, w+10, h+10 )
	DisableClipping( false )
end

derma.DefineControl("NxEscNews", "", PANEL, "DButton")

