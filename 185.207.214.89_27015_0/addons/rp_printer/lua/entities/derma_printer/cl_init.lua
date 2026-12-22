-- oink.industries
-- lua source: addons/rp_printer/lua/entities/derma_printer/cl_init.lua
include("shared.lua")
include("autorun/client/cl_settings.lua")
local config = DermaConfig

surface.CreateFont("MainText", {font = "Tahoma", size = 30, weight = 1000, shadow = false, antialias = true})
surface.CreateFont("SmallText", {font = "Tahoma", size = 17, weight = 1000, shadow = false, antialias = true})
function ENT:Initialize()
	self.sound = CreateSound(self, Sound("ambient/levels/labs/equipment_printer_loop1.wav"))
	self.sound:SetSoundLevel(52)
	self.sound:PlayEx(1, 100)
	self.TempColor = Color(45,45,45)
	self.spin = 0
	self.spin2 = 0
end

local vec1 = Vector(0.1,0.1,0.1)
local vec2 = Vector(0.18,0.18,0.18)
local col1 = Color(237,221,93)
local col2 = Color(235,0,0)
local col3 = Color(255,255,255)
local col4 = Color(255,255,255)
local col5 = Color(150,150,150)
local col6 = Color(0, 115, 0, 255)
local col7 = Color(0,0,0)
local col8 = Color(0,221,0)
local col9 = Color(155, 155, 155, 100)
local mat1 = WebMaterial( "PhoenixPrinters/money.png", "noclamp smooth" )
local mat2 = WebMaterial( "PhoenixPrinters/snow.png", "noclamp smooth" )
local mat3 = WebMaterial( "PhoenixPrinters/PrinterOn.png", "noclamp smooth" )
local mat4 = WebMaterial( "PhoenixPrinters/PrinterOff.png", "noclamp smooth" )

local mat = Matrix()
mat:Scale(vec1)

local matC = Matrix()
matC:Scale(vec2)

local ENTITY = FindMetaTable("Entity")
local Entity_GetTable = ENTITY.GetTable
local Entity_GetPos = ENTITY.GetPos
local Entity_GetAngles = ENTITY.GetAngles
local Entity_DrawModel = ENTITY.DrawModel
local IsValid = IsValid
local CurTime = CurTime
local LocalPlayer = LocalPlayer
local EyePos = EyePos
local cam_Start3D2D = cam.Start3D2D
local cam_End3D2D = cam.End3D2D
local surface_SetDrawColor = surface.SetDrawColor
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_SetTextPos = surface.SetTextPos
local surface_SetTextColor = surface.SetTextColor
local surface_DrawText = surface.DrawText
local math_ceil = math.ceil
local math_floor = math.floor
local string_find = string.find

local font = "Trebuchet24"
local quad = {texture = surface.GetTextureID("gui/gradient_up"), color = col6, x = -87, y = -72, w = 0, h = 30}

local function FromDrawLib(fn)
	local info = isfunction(fn) and debug.getinfo(fn, "S")
	return info and info.short_src == "lua/includes/modules/draw.lua" or false
end

local stock_DrawText, stock_SimpleText = draw.DrawText, draw.SimpleText
local stock_RoundedBox, stock_RoundedBoxEx, stock_TexturedQuad = draw.RoundedBox, draw.RoundedBoxEx, draw.TexturedQuad
local stock = FromDrawLib(stock_DrawText) and FromDrawLib(stock_SimpleText) and FromDrawLib(stock_RoundedBox)
	and FromDrawLib(stock_RoundedBoxEx) and FromDrawLib(stock_TexturedQuad)

local function FastText()
	return stock and draw.DrawText == stock_DrawText and draw.SimpleText == stock_SimpleText
		and draw.RoundedBox == stock_RoundedBox and draw.RoundedBoxEx == stock_RoundedBoxEx
		and draw.TexturedQuad == stock_TexturedQuad
end

local function MakeOwner(src) return src:sub(1,14) end
local function MakeTemp(src) return src.."°C" end
local function MakeLvl(src) return "Ур"..src end
local function MakeMoney(src) return "$"..src end

local function Slot(t, key, src, make)
	local s = t[key]
	if not s then
		s = {}
		t[key] = s
	end
	if s.src ~= src or s.text == nil then
		local text = make(src)
		s.src, s.text, s.w = src, text, nil
		s.plain = text ~= "" and not string_find(text, "[\n\t]")
	end
	return s
end

local function DrawSlot(s, x, y, col, fast)
	if fast and s.plain then
		local text, w = s.text, s.w
		if not w then
			surface_SetFont(font)
			w = surface_GetTextSize(text)
			s.w = w
		end
		surface_SetTextPos(math_ceil(x - w / 2), math_ceil(y))
		surface_SetTextColor(col.r, col.g, col.b, col.a)
		surface_DrawText(text)
	else
		draw.DrawText(s.text, font, x, y, col, 1)
	end
end

hook.Add("NotifyShouldTransmit", "DermaPrinter.RefreshModels", function(ent, shouldTransmit)
	if shouldTransmit and IsValid(ent) and ent:GetClass() == "derma_printer" then
		ent._force = true
	end
end)

function ENT:Think()
	local t = Entity_GetTable(self)
	local now = CurTime()

	if t.nextNick == nil or now > t.nextNick then
		t.nextNick = now + 2

		local owner = self:Getowning_ent()
		t.owner = (IsValid(owner) and owner:Nick()) or "unknown"
	end

	local dt = t.dt
	local on = dt.toggle == true

	if on then
		if not t.sndPlaying and dt.Charge > 0 then
			t.sndPlaying = true
			t.sound:PlayEx(1, 100)
		end
	elseif t.sndPlaying ~= false then
		t.sndPlaying = false

		if t.sound then
			t.sound:Stop()
		end
	end

	local ang, pos = Entity_GetAngles(self), Entity_GetPos(self)
	t.Angle = ang
	t.Pos = pos

	local px, py, pz = pos:Unpack()
	local ap, ay, ar = ang:Unpack()
	local moved = t._force or px ~= t._px or py ~= t._py or pz ~= t._pz or ap ~= t._ap or ay ~= t._ay or ar ~= t._ar
	t._force = nil

	local S, Sh1, Sh2 = t.S_Model, t.Sh1_Model, t.Sh2_Model
	local C, C2, B1, B2 = t.C_Model, t.C2_Model, t.B1_Model, t.B2_Model
	local okS, okSh1, okSh2 = IsValid(S), IsValid(Sh1), IsValid(Sh2)
	local okC, okC2, okB1, okB2 = IsValid(C), IsValid(C2), IsValid(B1), IsValid(B2)
	local created = not (okS and okSh1 and okSh2 and okC and okC2 and okB1 and okB2)

	local f, r, u
	if moved or created then
		f, r, u = ang:Forward(), ang:Right(), ang:Up()
	end

	if okS then
		if moved then
			S:SetParent( self )
			S:SetPos(pos + f*-0.5 + r*8 + u*7.6 )
			S:SetAngles( ang )
		end
	else
		S = ClientsideModel("models/phoenixprinters/DermaPrinterScreen.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.S_Model = S
		S:SetPos(pos + f*-0.5 + r*8 + u*7.6 )
		S:SetAngles( ang )
		S:SetParent( self )
	end

	if okSh1 then
		if moved then
			Sh1:SetParent( self )
			Sh1:SetPos(pos + f*-9 + r*13 + u*0.5 )
			Sh1:SetAngles( ang )
		end
	else
		Sh1 = ClientsideModel("models/phoenixprinters/dermaprintershroud.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.Sh1_Model = Sh1
		Sh1:SetPos(pos + f*-9 + r*13 + u*0.5 )
		Sh1:SetAngles( ang )
		Sh1:EnableMatrix( "RenderMultiply", matC )
		Sh1:SetParent( self )
		Sh1:SetMaterial("hunter/myplastic")
	end

	if okSh2 then
		if moved then
			Sh2:SetParent( self )
			Sh2:SetPos(pos + f*9 + r*13 + u*0.5 )
			Sh2:SetAngles( ang )
		end
	else
		Sh2 = ClientsideModel("models/phoenixprinters/dermaprintershroud.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.Sh2_Model = Sh2
		Sh2:SetPos(pos + f*9 + r*13 + u*0.5 )
		Sh2:SetAngles( ang )
		Sh2:EnableMatrix( "RenderMultiply", matC )
		Sh2:SetParent( self )
		Sh2:SetMaterial("hunter/myplastic")
	end

	if not okC then
		C = ClientsideModel("models/XQM/cylinderx2large.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.C_Model = C
		C:SetPos(pos + f*11.5 + r*-5 + u*-4 )
		C:SetAngles( ang )
		C:EnableMatrix( "RenderMultiply", mat )
		C:SetParent( self )
		C:SetMaterial("phoenix_storms/officewindow_1-1.vmt")
	end

	if not okC2 then
		C2 = ClientsideModel("models/XQM/cylinderx2large.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.C2_Model = C2
		C2:SetPos(pos + f*11.5 + r*-5 + u*2 )
		C2:SetAngles( ang )
		C2:EnableMatrix( "RenderMultiply", mat )
		C2:SetParent( self )
		C2:SetMaterial("phoenix_storms/officewindow_1-1.vmt")
	end

	if not okB1 then
		B1 = ClientsideModel("models/phoenixprinters/dermaprinterblade.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.B1_Model = B1
		B1:SetPos(pos + f*9 + r*13 + u*0.5 )
		B1:SetAngles( ang )
		B1:EnableMatrix( "RenderMultiply", matC )
		B1:SetParent( self )
		B1:SetMaterial("hunter/myplastic")
	end

	if not okB2 then
		B2 = ClientsideModel("models/phoenixprinters/dermaprinterblade.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		t.B2_Model = B2
		B2:SetPos(pos + f*-9 + r*13 + u*0.5 )
		B2:SetAngles( ang )
		B2:EnableMatrix( "RenderMultiply", matC )
		B2:SetParent( self )
		B2:SetMaterial("hunter/myplastic")
	end

	if created then
		t._force = true

		if
			not IsValid(S) or
			not IsValid(C) or
			not IsValid(C2) or
			not IsValid(Sh1) or
			not IsValid(Sh2) or
			not IsValid(B1) or
			not IsValid(B2)
		then return end
	end

	local ply = LocalPlayer()
	local near = IsValid(ply) and ply:GetPos():DistToSqr(pos) < 250000
	local spun = near and on

	if spun then
		t.spin = t.spin+1
		t.spin2 = t.spin2+10
	end

	local relod = near ~= t.lodNear
	if relod then
		t.lodNear = near
		t._force = true

		if near then
			S:SetModel("models/phoenixprinters/DermaPrinterScreen.mdl")
			C:SetModel("models/XQM/cylinderx2large.mdl")
			C2:SetModel("models/XQM/cylinderx2large.mdl")
			Sh1:SetModel("models/phoenixprinters/dermaprintershroud.mdl")
			Sh2:SetModel("models/phoenixprinters/dermaprintershroud.mdl")
			B1:SetModel("models/phoenixprinters/dermaprinterblade.mdl")
			B2:SetModel("models/phoenixprinters/dermaprinterblade.mdl")
		else
			S:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			C:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			C2:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			Sh1:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			Sh2:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			B1:SetModel("models/hunter/blocks/cube025x025x025.mdl")
			B2:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		end
	end

	if moved or created or relod then
		if not f then
			f, r, u = ang:Forward(), ang:Right(), ang:Up()
		end

		local spin = t.spin

		local AngleC = Entity_GetAngles(self)
		AngleC:RotateAroundAxis(f, spin*-1)
		C:SetParent( self )
		C:SetPos(pos + f*11.5 + r*-5 + u*-4 )
		C:SetAngles( AngleC )

		local AngleC2 = Entity_GetAngles(self)
		AngleC2:RotateAroundAxis(f, spin)
		C2:SetParent( self )
		C2:SetPos(pos + f*11.5 + r*-5 + u*2 )
		C2:SetAngles( AngleC2 )

		local AngleB = Entity_GetAngles(self)
		AngleB:RotateAroundAxis(r, t.spin2)
		B1:SetParent( self )
		B1:SetPos(pos + f*9 + r*13 + u*0.5 )
		B1:SetAngles( AngleB )
		B2:SetParent( self )
		B2:SetPos(pos + f*-9 + r*13 + u*0.5 )
		B2:SetAngles( AngleB )

		t._f, t._r = f, r
		t._px, t._py, t._pz, t._ap, t._ay, t._ar = px, py, pz, ap, ay, ar
	elseif spun then
		local f, r, spin = t._f, t._r, t.spin

		local AngleC = Entity_GetAngles(self)
		AngleC:RotateAroundAxis(f, spin*-1)
		C:SetAngles( AngleC )

		local AngleC2 = Entity_GetAngles(self)
		AngleC2:RotateAroundAxis(f, spin)
		C2:SetAngles( AngleC2 )

		local AngleB = Entity_GetAngles(self)
		AngleB:RotateAroundAxis(r, t.spin2)
		B1:SetAngles( AngleB )
		B2:SetAngles( AngleB )
	end
end

function ENT:OnRemove()
	if self.sound then
		self.sound:Stop()
	end
	for _, name in ipairs({"C_Model", "C2_Model", "S_Model", "Sh1_Model", "Sh2_Model", "B1_Model", "B2_Model"}) do
		local model = self[name]
		if IsValid(model) then model:Remove() end
	end
end

function ENT:Draw()
	local t = Entity_GetTable(self)
	local dt = t.dt
	local temp = dt.PTemp

	if temp > config.YellowGauge then
		t.TempColor = col1
	end

	if temp > config.RedGauge then
		t.TempColor = col2
	end

	if temp < config.WhiteGauge then
		t.TempColor = col3
	end

	local ang, pos = Entity_GetAngles(self), Entity_GetPos(self)
	t.Angle = ang
	t.Pos = pos

	ang:RotateAroundAxis(ang:Up(), 180)
	local S = t.S_Model
	if not (EyePos():Distance(IsValid(S) and S:GetPos() or pos) < 1000) then return end

	Entity_DrawModel(self)

	local MR, MG, MB = dt.MainColorR, dt.MainColorG, dt.MainColorB
	local main = t._main
	if not main or MR ~= t._mr or MG ~= t._mg or MB ~= t._mb then
		main = Color(MR,MG,MB)
		t._main, t._mr, t._mg, t._mb = main, MR, MG, MB
	end

	local BR, BG, BB = dt.BgColorR, dt.BgColorG, dt.BgColorB
	local bg = t._bg
	if not bg or BR ~= t._br or BG ~= t._bgg or BB ~= t._bb then
		bg = Color(BR,BG,BB)
		t._bg, t._br, t._bgg, t._bb = bg, BR, BG, BB
	end

	local Charge = dt.Charge
	local fast = FastText()

	cam_Start3D2D(pos + ang:Up() *8.25 , ang , 0.108)

	if fast then
		surface_SetFont(font)
	end

	draw.RoundedBox(0,-125,-90,250,170,bg)
	draw.RoundedBox(0,-97,17,200,50,main)
	draw.RoundedBox(5,-87,22,180,40,col7)
	DrawSlot(Slot(t, "_sOwner", t.owner or "unknown", MakeOwner), 3, 30, col4, fast)
	draw.RoundedBox(0,-97,-30,97,40,main)
	draw.RoundedBox(0,6,-30,97,40,main)
	draw.RoundedBox(0,-97,-77,200,40,main)
	draw.RoundedBox(0,-87,-72,Charge,30,col8)
	quad.w = Charge
	draw.TexturedQuad(quad)
	surface_SetDrawColor( 255, 255, 255, 255 )
	surface_SetMaterial( mat1 )
	surface_DrawTexturedRect( -95, -30, 40, 40 )
	surface_SetMaterial( mat2 )
	surface_DrawTexturedRect( 10, -30, 40, 40 )
	draw.RoundedBox(5,-53,-28,50,35,col5)
	draw.RoundedBox(5,50,-28,50,35,col5)
	DrawSlot(Slot(t, "_sTemp", math_floor(temp), MakeTemp), 75, -23, t.TempColor, fast)
	DrawSlot(Slot(t, "_sLvl", dt.Upgradelvl, MakeLvl), -28, -23, col4, fast)
	cam_End3D2D()

	local money = dt.Money

	ang:RotateAroundAxis(ang:Forward(), 90)
	cam_Start3D2D(pos + ang:Up() *18.50 , ang , 0.1)
	DrawSlot(Slot(t, "_sMoney", money, MakeMoney), 77, -48, col4, fast)
	cam_End3D2D()
end

if IsValid(Frame) then
	Frame:Remove()
	Frame = nil
end

local printerFrame

local function IsPrinterAvailable(printer)
	return IsValid(printer) and printer:GetClass() == "derma_printer"
		and printer.GetDestroyed ~= nil and not printer:GetDestroyed()
end

net.Receive("ActiveP",function()

	local printer = net.ReadEntity()
	if not IsPrinterAvailable(printer) then return end
	if IsValid(printerFrame) then
		printerFrame:Remove()
	end
	local Frame = vgui.Create("ui_frame")
	printerFrame = Frame
	Frame:SetSize( 600, 350 )
	Frame:SetPos( ScrW()/2-(Frame:GetWide()/2), ScrH()/2-(Frame:GetTall()/2) )
	Frame:SetTitle( "Настройки принтера" )
	Frame:SetVisible( true )
	Frame:ShowCloseButton( false )
	Frame:MakePopup()
	Frame.Think = function(self)
		if not IsPrinterAvailable(printer) or printer:GetActivator() ~= LocalPlayer() then
			self:Remove()
		end
	end

	local ButtonX = vgui.Create("DButton", Frame)
	ButtonX:SetText("X")
	ButtonX:SetPos( Frame:GetWide()-30, 0 )
	ButtonX:SetSize( 30, 30 )
	ButtonX.DoClick = function()
		Frame:Close()
	end
	ButtonX.Paint = function(self, w, h)
		draw.RoundedBox(6,0,0,w,h,config.accent)
	end

	local grad = vgui.Create("DButton", Frame)
	grad:SetText("")
	grad:SetPos( 20, 345 )
	grad:SetSize( 40, 40 )
	grad.Paint = function(self, w, h)
		draw.TexturedQuad{texture = surface.GetTextureID "gui/gradient_up",color = col8,x = 0,y = 0,w = w,h = h}
	end

	local Rechargeb = vgui.Create("ui_button", Frame)
	Rechargeb:SetText("")
	Rechargeb:SetPos( 15, 40 )
	Rechargeb:SetSize( 200, 50 )
	Rechargeb.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		net.Start("RechargeP")
		net.WriteEntity(printer)
		net.SendToServer()

	end
	Rechargeb.PaintOver = function(self, w, h)
		if not IsPrinterAvailable(printer) then return end

		if Rechargeb:IsHovered() then
			draw.SimpleText( "$"..printer:GetRechargeprice(), "ui.33", w/2, h/2, config.primary_text,1,1)
		else
			draw.SimpleText( "Перезарядка", "ui.33", w/2, h/2, config.primary_text,1,1)
		end

	end

	local Coolingb = vgui.Create("ui_button", Frame)
	Coolingb:SetText("")
	Coolingb:SetPos( 15, 100 )
	Coolingb:SetSize( 200, 50 )
	Coolingb.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		net.Start("CoolingP")
		net.WriteEntity(printer)
		net.SendToServer()

	end
	Coolingb.PaintOver = function(self, w, h)
		if not IsPrinterAvailable(printer) then return end

		local level = printer:GetCoolinglvl()
		local Coolingprice = "N/A"
		if level == 3 then
			Coolingprice  = "$"..printer:GetCooling3price()
		elseif level == 2 then
			Coolingprice  = "$"..printer:GetCooling2price()
		elseif level == 1 then
			Coolingprice = "$"..printer:GetCooling1price()
		end

		if Coolingb:IsHovered() == true then

			draw.SimpleText( Coolingprice, "ui.33", w/2, h/2, config.primary_text,1,1)

		else

			draw.SimpleText( "Охлаждение", "ui.33", w/2, h/2, config.primary_text,1,1)

		end
	end

	local Amountb = vgui.Create("ui_button", Frame)
	Amountb:SetText("")
	Amountb:SetPos( 15, 160 )
	Amountb:SetSize( 200, 50 )
	Amountb.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		net.Start("UpgradeP")
		net.WriteEntity(printer)
		net.SendToServer()

	end
	Amountb.PaintOver = function(self, w, h)
		if not IsPrinterAvailable(printer) then return end

		local level = printer:GetUpgradelvl()
		local lvlprice = "N/A"
		if level == 3 then
			lvlprice = "$"..printer:Getlvl4price()
		elseif level == 2 then
			lvlprice = "$"..printer:Getlvl3price()
		elseif level == 1 then
			lvlprice = "$"..printer:Getlvl2price()
		end

		if Amountb:IsHovered() == true then
			draw.SimpleText( lvlprice, "ui.33", w/2, h/2, config.primary_text,1,1)
		else
			draw.SimpleText( "Улучшение", "ui.33", w/2, h/2, config.primary_text,1,1)
		end

	end

	local withdrawb = vgui.Create("ui_button", Frame)
	withdrawb:SetText("")
	withdrawb:SetPos( 15, 220 )
	withdrawb:SetSize( 200, 50 )
	withdrawb.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		net.Start("withdrawp")
		net.WriteEntity(printer)
		net.SendToServer()

	end
	withdrawb.PaintOver = function(self, w, h)
		if not IsPrinterAvailable(printer) then return end

		if withdrawb:IsHovered() == true then
			draw.SimpleText( "$"..printer:GetMoney(), "ui.33", w/2, h/2, config.primary_text,1,1)
		else
			draw.SimpleText( "Снять деньги", "ui.33", w/2, h/2, config.primary_text,1,1)
		end
	end

	local ToggleOnOff = vgui.Create("DButton", Frame)
	ToggleOnOff:SetText("")
	ToggleOnOff:SetPos( 15, 280 )
	ToggleOnOff:SetSize( 200, 50 )
	ToggleOnOff.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		net.Start("Togglep")
		net.WriteEntity(printer)
		net.SendToServer()
	end

	ToggleOnOff.PaintOver = function(self, w, h)
		if not IsPrinterAvailable(printer) then return end

		draw.RoundedBox(5,0,0,50,h,config.primary)

		if printer:Gettoggle() == true then
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( mat3 )
			surface.DrawTexturedRect( 10, 10, 30, 30 )

			draw.SimpleText('Выключить', 'ui.28', 50+(w-50)/2, h/2, config.primary_text, 1, 1)
		else
			surface.SetDrawColor( 200, 200, 200, 255 )
			surface.SetMaterial( mat4 )
			surface.DrawTexturedRect( 10, 10, 30, 30 )

			draw.SimpleText('Включить', 'ui.28', 50+(w-50)/2, h/2, config.primary_text, 1, 1)
		end
	end

	local Mixer = vgui.Create( "DColorMixer", Frame )
	Mixer:SetPos(265,50)
	Mixer:SetSize(300,200)
	Mixer:SetPalette( true )
	Mixer:SetAlphaBar( false )
	Mixer:SetWangs( true )
	Mixer:SetColor( col5 )

	local ColorA = vgui.Create("DButton", Frame)
	ColorA:SetText("")
	ColorA:SetPos( 255, 280 )
	ColorA:SetSize( 100, 50 )
	ColorA.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		net.Start("ColorP")
		net.WriteEntity(printer)
		local color = Mixer:GetColor()
		net.WriteColor(Color(color.r,color.g,color.b))
		net.SendToServer()

	end
	ColorA.Paint = function(self, w, h)

		draw.RoundedBox(6,0,0,w,h,config.primary)
		draw.DrawText( " Установить\nЦвет принтера", "ui.15", w/2, 9, config.primary_text, 1)

	end

	local ColorB = vgui.Create("DButton", Frame)
	ColorB:SetText("")
	ColorB:SetPos( 365, 280 )
	ColorB:SetSize( 100, 50 )
	ColorB.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		local color = Mixer:GetColor()
		net.Start("ColorB")
			net.WriteEntity(printer)
			net.WriteColor(Color(color.r, color.g, color.b))
		net.SendToServer()
		
	end
	ColorB.Paint = function(self, w, h)

		draw.RoundedBox(5,0,0,w,h,config.primary)
		draw.DrawText( " Установить\nЦвет обводки", "ui.15", w/2, 9, config.primary_text, 1)

	end

	local ColorC = vgui.Create("DButton", Frame)
	ColorC:SetText("")
	ColorC:SetPos( 475, 280 )
	ColorC:SetSize( 100, 50 )
	ColorC.DoClick = function()
		if not IsPrinterAvailable(printer) then return end

		local color = Mixer:GetColor()
	
		--sets color background--
		net.Start("ColorC")
			net.WriteEntity(printer)
			net.WriteColor(Color(color.r, color.g, color.b))
		net.SendToServer()
		
	end
	ColorC.Paint = function(self, w, h)

		draw.RoundedBox(5,0,0,w,h,config.primary)
		draw.DrawText( " Установить\nЦвет фона", "ui.15", w/2, 9, config.primary_text, 1)

	end

end)

