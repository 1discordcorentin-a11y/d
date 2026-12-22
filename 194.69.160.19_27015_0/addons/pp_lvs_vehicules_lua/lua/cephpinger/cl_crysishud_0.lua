-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/cephpinger/cl_crysishud.lua
local P = CEPHPINGER

local RED = Color( 255, 55, 35, 255 )
local RED_HI = Color( 255, 135, 105, 255 )
local RED_DIM = Color( 255, 55, 35, 70 )
local RED_FAINT = Color( 255, 55, 35, 28 )
local PANEL = Color( 35, 0, 0, 120 )
local WHITE = Color( 255, 228, 218, 255 )

local WEAPON_NAMES = { "CANONS À PLASMA", "PLASMA CHARGÉ", "ONDE IEM", "RUGISSEMENT" }
local COMPASS = { [ 0 ] = "N", [ 45 ] = "NE", [ 90 ] = "E", [ 135 ] = "SE", [ 180 ] = "S", [ 225 ] = "SO", [ 270 ] = "O", [ 315 ] = "NO" }

local S = 1

local function MakeFonts()
	S = ScrH() / 1080

	surface.CreateFont( "CephHUD_Tiny", { font = "Roboto Condensed", size = math.max( math.floor( 14 * S ), 10 ), weight = 500, extended = true } )
	surface.CreateFont( "CephHUD_Small", { font = "Roboto Condensed", size = math.max( math.floor( 18 * S ), 12 ), weight = 500, extended = true } )
	surface.CreateFont( "CephHUD_Med", { font = "Roboto Condensed", size = math.max( math.floor( 24 * S ), 14 ), weight = 600, extended = true } )
	surface.CreateFont( "CephHUD_Big", { font = "Roboto Light", size = math.max( math.floor( 58 * S ), 24 ), weight = 300, extended = true } )
end

MakeFonts()

hook.Add( "OnScreenSizeChanged", "cephpinger_hud_fonts", MakeFonts )

local function Poly( Pts, Col )
	draw.NoTexture()
	surface.SetDrawColor( Col )
	surface.DrawPoly( Pts )
end

local function Para( x, y, w, h, Skew, Col )
	Poly( {
		{ x = x + Skew, y = y },
		{ x = x + w + Skew, y = y },
		{ x = x + w, y = y + h },
		{ x = x, y = y + h },
	}, Col )
end

local function Line( x1, y1, x2, y2, Col )
	surface.SetDrawColor( Col )
	surface.DrawLine( x1, y1, x2, y2 )
end

local glyphs = {}
local widths = {}

local function measureGlyphs(value, font, spacing)
	surface.SetFont(font)

	local total, count = 0, 0
	for char in string.gmatch(value, utf8.charpattern) do
		count = count + 1
		glyphs[count] = char
		widths[count] = surface.GetTextSize(char)
		total = total + widths[count]
	end

	return total + math.max(count - 1, 0) * spacing, count
end


local function Spaced(value, font, x, y, color, align, tracking)
	local total, count = measureGlyphs(value, font, tracking)
	if align == TEXT_ALIGN_RIGHT then
		x = x - total
	elseif align == TEXT_ALIGN_CENTER then
		x = x - total * 0.5
	end

	surface.SetTextColor(color)
	for i = 1, count do
		surface.SetTextPos(x, y)
		surface.DrawText(glyphs[i])
		x = x + widths[i] + tracking
	end

	return total
end

local function SegBar( x, y, w, h, n, Frac, Col, Dim )
	local Gap = 3 * S
	local sw = ( w - Gap * ( n - 1 ) ) / n
	local Skew = h * 0.45

	for i = 0, n - 1 do
		local Lit = ( i + 0.5 ) / n <= Frac

		Para( x + i * ( sw + Gap ), y, sw, h, Skew, Lit and Col or Dim )
	end
end

local function Panel( x, y, w, h, Cut )
	Poly( {
		{ x = x, y = y },
		{ x = x + w - Cut, y = y },
		{ x = x + w, y = y + Cut },
		{ x = x + w, y = y + h },
		{ x = x, y = y + h },
	}, PANEL )

	Line( x, y, x + w - Cut, y, RED_DIM )
	Line( x + w - Cut, y, x + w, y + Cut, RED_DIM )
	Line( x, y, x, y + h, RED_DIM )

	surface.SetDrawColor( RED )
	surface.DrawRect( x, y, 18 * S, 2 * S )
end

local function Corners( W, H )
	local m, l = 34 * S, 70 * S

	for _, c in ipairs( { { m, m, 1, 1 }, { W - m, m, -1, 1 }, { m, H - m, 1, -1 }, { W - m, H - m, -1, -1 } } ) do
		Line( c[ 1 ], c[ 2 ], c[ 1 ] + l * c[ 3 ], c[ 2 ], RED_DIM )
		Line( c[ 1 ], c[ 2 ], c[ 1 ], c[ 2 ] + l * 0.6 * c[ 4 ], RED_DIM )
	end

	surface.SetDrawColor( RED_FAINT.r, RED_FAINT.g, RED_FAINT.b, 6 )

	for y = 0, H, math.max( math.floor( 3 * S ), 2 ) do
		surface.DrawRect( 0, y, W, 1 )
	end
end

local function Bearing( Yaw )
	return ( 90 - Yaw ) % 360
end

local function Compass( ent, W )
	local cx, y = W * 0.5, 34 * S
	local w = 560 * S
	local ppd = w / 120
	local B = Bearing( EyeAngles().y )

	for d = math.floor( ( B - 60 ) / 5 ) * 5, B + 60, 5 do
		local x = cx + ( d - B ) * ppd
		local Edge = 1 - math.abs( x - cx ) / ( w * 0.5 )

		if Edge > 0 then
			local dd = d % 360
			local Major = dd % 15 == 0
			local a = 255 * Edge ^ 0.6

			Line( x, y, x, y + ( Major and 10 or 5 ) * S, Color( RED.r, RED.g, RED.b, a * ( Major and 0.9 or 0.45 ) ) )

			if COMPASS[ dd ] then
				draw.SimpleText( COMPASS[ dd ], "CephHUD_Small", x, y + 12 * S, Color( RED_HI.r, RED_HI.g, RED_HI.b, a ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
			end
		end
	end

	local Body = Bearing( ent:GetAngles().y )
	local Off = math.NormalizeAngle( Body - B )

	if math.abs( Off ) < 58 then
		local bx = cx + Off * ppd

		Poly( { { x = bx, y = y - 2 * S }, { x = bx - 6 * S, y = y - 10 * S }, { x = bx + 6 * S, y = y - 10 * S } }, RED )
	end

	Para( cx - 30 * S, y + 34 * S, 60 * S, 22 * S, 0, PANEL )
	Line( cx - 30 * S, y + 34 * S, cx + 30 * S, y + 34 * S, RED )
	draw.SimpleText( string.format( "%03d", math.Round( B ) % 360 ), "CephHUD_Med", cx, y + 45 * S, WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	surface.SetDrawColor( WHITE )
	surface.DrawRect( cx - 1, y - 4 * S, 2, 16 * S )
end

local function Ring( x, y, R, n, Frac, Col, Dim, Thick )
	local Gap = 0.18

	for i = 0, n - 1 do
		local a1 = ( i + Gap * 0.5 ) / n * math.pi * 2 - math.pi * 0.5
		local a2 = ( i + 1 - Gap * 0.5 ) / n * math.pi * 2 - math.pi * 0.5
		local c = ( i + 0.5 ) / n <= Frac and Col or Dim

		if c then
			local r1, r2 = R, R + Thick

			Poly( {
				{ x = x + math.cos( a1 ) * r1, y = y + math.sin( a1 ) * r1 },
				{ x = x + math.cos( a1 ) * r2, y = y + math.sin( a1 ) * r2 },
				{ x = x + math.cos( a2 ) * r2, y = y + math.sin( a2 ) * r2 },
				{ x = x + math.cos( a2 ) * r1, y = y + math.sin( a2 ) * r1 },
			}, c )
		end
	end
end

local function Crosshair( ent, W, H )
	local cx, cy = W * 0.5, H * 0.5
	local Spread = math.max( ent:PG_Recoil( ent:GetShotL() ), ent:PG_Recoil( ent:GetShotR() ) )
	local g = ( 9 + 12 * Spread ) * S
	local l = 9 * S

	surface.SetDrawColor( WHITE )
	surface.DrawRect( cx - 1, cy - 1, 2, 2 )

	Line( cx - g - l, cy, cx - g, cy, WHITE )
	Line( cx + g, cy, cx + g + l, cy, WHITE )
	Line( cx, cy + g, cx, cy + g + l, WHITE )
	Line( cx, cy - g - l, cx, cy - g, Color( WHITE.r, WHITE.g, WHITE.b, 120 ) )

	local Eye = ent:PG_EyePos()
	local _, HAng = ent:PG_HeadFrame( ent._pgHeadYaw, ent._pgHeadPitch )
	local tr = util.TraceLine( { start = Eye, endpos = Eye + HAng:Forward() * 30000, filter = ent:PG_TraceFilter(), mask = MASK_SHOT } )
	local Sc = tr.HitPos:ToScreen()

	if Sc.visible then
		local r, k = 20 * S, 7 * S

		for _, c in ipairs( { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } ) do
			local x, y = Sc.x + r * c[ 1 ], Sc.y + r * c[ 2 ]

			Line( x, y, x - k * c[ 1 ], y, RED )
			Line( x, y, x, y - k * c[ 2 ], RED )
		end
	end

	local Charge = ent:PG_Charge()

	if Charge > 0 then
		local Full = Charge >= 1
		local Col = Full and ( math.floor( RealTime() * 8 ) % 2 == 0 and WHITE or RED_HI ) or RED

		Ring( cx, cy, 38 * S, 24, Charge, Col, RED_DIM, 5 * S )
		Spaced( Full and "CHARGE MAX." or string.format( "CHARGE %d%%", Charge * 100 ), "CephHUD_Tiny", cx, cy + 50 * S, Col, TEXT_ALIGN_CENTER, 2 * S )
	end

	local Ping = ent:PG_PingCharge()

	if Ping > 0 then
		local R = ( 60 + 140 * ( 1 - Ping ) ) * S

		Ring( cx, cy, R, 32, 1, Color( RED.r, RED.g, RED.b, 80 + 175 * Ping ), nil, 3 * S )
		Spaced( "ONDE IEM", "CephHUD_Small", cx, cy - 70 * S, RED_HI, TEXT_ALIGN_CENTER, 4 * S )
	end
end

local function Chip( x, y, Text, Lit, Frac )
	local w, h = 70 * S, 18 * S

	Para( x, y, w, h, 5 * S, Lit and Color( RED.r, RED.g, RED.b, 150 ) or PANEL )

	if Frac and Frac < 1 then
		Para( x, y + h - 3 * S, w * Frac, 3 * S, 0, RED )
	end

	draw.SimpleText( Text, "CephHUD_Tiny", x + w * 0.5 + 2 * S, y + h * 0.5, Lit and WHITE or RED_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

local function Status( ent, W, H )
	local w, h = 400 * S, 150 * S
	local x, y = 60 * S, H - h - 60 * S

	Panel( x, y, w, h, 18 * S )

	Spaced( "PINGER CEPH", "CephHUD_Small", x + 14 * S, y + 10 * S, RED_HI, TEXT_ALIGN_LEFT, 3 * S )
	Spaced( "INTÉGRITÉ", "CephHUD_Tiny", x + w - 24 * S, y + 12 * S, RED, TEXT_ALIGN_RIGHT, 3 * S )

	local Frac = math.Clamp( ent:GetHP() / math.max( ent:GetMaxHP(), 1 ), 0, 1 )
	local Low = Frac < 0.25
	local Blink = Low and math.floor( RealTime() * 4 ) % 2 == 0

	surface.SetFont( "CephHUD_Big" )

	local Num = tostring( math.ceil( Frac * 100 ) )
	local tw = surface.GetTextSize( Num )

	draw.SimpleText( Num, "CephHUD_Big", x + 14 * S, y + 30 * S, Blink and RED or WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
	draw.SimpleText( "%", "CephHUD_Med", x + 18 * S + tw, y + 62 * S, RED_HI, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

	SegBar( x + 14 * S, y + 96 * S, 250 * S, 9 * S, 25, Frac, Blink and RED_HI or RED, RED_DIM )

	local Spd = ( ent._pgVel and ent._pgVel:Length() or 0 ) * 0.06858

	draw.SimpleText( string.format( "%d", Spd ), "CephHUD_Med", x + 14 * S, y + 112 * S, WHITE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
	Spaced( "km/h", "CephHUD_Tiny", x + 58 * S, y + 118 * S, RED, TEXT_ALIGN_LEFT, 2 * S )

	local DodgeLeft = ( ent:GetDodgeT() + ent.DodgeCooldown ) - CurTime()
	local EMP = ( P.EMPList and ( P.EMPList[ ent ] or 0 ) or 0 ) > CurTime()

	Chip( x + 112 * S, y + 116 * S, "SPRINT", ent:GetSprinting() )
	Chip( x + 190 * S, y + 116 * S, "ESQUIVE", DodgeLeft <= 0, DodgeLeft > 0 and 1 - DodgeLeft / ent.DodgeCooldown or nil )
	Chip( x + 268 * S, y + 116 * S, "IEM", EMP and math.floor( RealTime() * 6 ) % 2 == 0 )

	local hx, hy, hr = x + w - 70 * S, y + 66 * S, 34 * S
	local Yaw = ent._pgHeadYaw or 0

	for a = -60, 60, 10 do
		local r = math.rad( a - 90 )
		local Major = a % 30 == 0

		Line( hx + math.cos( r ) * hr, hy + math.sin( r ) * hr, hx + math.cos( r ) * ( hr - ( Major and 6 or 3 ) * S ), hy + math.sin( r ) * ( hr - ( Major and 6 or 3 ) * S ), RED_DIM )
	end

	local hrad = math.rad( -Yaw - 90 )

	Line( hx, hy, hx + math.cos( hrad ) * hr, hy + math.sin( hrad ) * hr, WHITE )
	Poly( { { x = hx, y = hy - 9 * S }, { x = hx + 7 * S, y = hy + 7 * S }, { x = hx, y = hy + 3 * S }, { x = hx - 7 * S, y = hy + 7 * S } }, RED )
	Spaced( "TÊTE", "CephHUD_Tiny", hx, hy + 14 * S, RED_DIM, TEXT_ALIGN_CENTER, 2 * S )
end

local function PingLeft( ent )
	local Fired = ent:GetPingFired()

	if Fired <= 0 then return 0 end

	return math.max( P.PingCooldown() - ( CurTime() - ( Fired - P.Ping.charge ) ), 0 )
end

local function RoarLeft( ent )
	local T = ent:GetRoarT()

	if T <= 0 then return 0 end

	return math.max( P.Roar.cooldown - ( CurTime() - T ), 0 )
end

local function Weapons( ent, W, H )
	local w, h = 400 * S, 174 * S
	local x, y = W - w - 60 * S, H - h - 60 * S

	Panel( x, y, w, h, 18 * S )

	Spaced( "ARMEMENT", "CephHUD_Small", x + 14 * S, y + 10 * S, RED_HI, TEXT_ALIGN_LEFT, 3 * S )

	local Sel = ent:GetSelectedWeapon()
	local Heat = ent:GetNWHeat()
	local Over = ent:GetNWOverheated()

	for i, Name in ipairs( WEAPON_NAMES ) do
		local ry = y + ( 14 + i * 24 ) * S
		local On = i == Sel

		if On then
			Para( x + 10 * S, ry - 2 * S, w - 40 * S, 22 * S, 6 * S, Color( RED.r, RED.g, RED.b, 140 ) )
		end

		draw.SimpleText( tostring( i ), "CephHUD_Small", x + 22 * S, ry + 9 * S, On and WHITE or RED_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		Spaced( Name, "CephHUD_Small", x + 40 * S, ry, On and WHITE or RED, TEXT_ALIGN_LEFT, 2 * S )

		local State

		if i == 3 or i == 4 then
			local Left = i == 3 and PingLeft( ent ) or RoarLeft( ent )

			State = Left > 0 and string.format( "%.1fs", Left ) or "PRÊT"
		elseif On then
			State = Over and "REFROID." or ( i == 1 and string.format( "%d%%", Heat * 100 ) or "PRÊT" )
		end

		if State then
			draw.SimpleText( State, "CephHUD_Tiny", x + w - 36 * S, ry + 9 * S, On and WHITE or RED_DIM, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
		end
	end

	local Label = Over and "SURCHAUFFE" or ( Sel >= 3 and "RECHARGE" or "CHALEUR" )
	local Col = Over and ( math.floor( RealTime() * 5 ) % 2 == 0 and RED_HI or RED ) or RED

	Spaced( Label, "CephHUD_Tiny", x + 14 * S, y + h - 26 * S, Col, TEXT_ALIGN_LEFT, 3 * S )
	SegBar( x + 142 * S, y + h - 24 * S, w - 166 * S, 9 * S, 30, Heat, Col, RED_DIM )
end

local function OwnHUD()
	return not P.cvHUD or P.cvHUD:GetBool()
end

local function LVSBase( Name )
	if Name == "LVSHudPaintVehicleHealth" then return PPLVSVehicles.Health end
	if Name == "LVSHudPaintWeaponInfo" then return PPLVSVehicles.Ammo end
	if Name == "LVSHudPaintSeatSwitcher" then return PPLVSVehicles.Seats end

	local Stored = scripted_ents.GetStored( "lvs_base" )

	return Stored and Stored.t[ Name ]
end

for _, Name in ipairs( { "LVSHudPaintVehicleHealth", "LVSHudPaintInfoText", "LVSHudPaintWeapons", "LVSHudPaintWeaponInfo", "LVSHudPaintSeatSwitcher" } ) do
	ENT[ Name ] = function( self, ... )
		if OwnHUD() then return end

		local Fn = LVSBase( Name )

		if Fn then return Fn( self, ... ) end
	end
end

function ENT:LVSHudPaint( X, Y, ply )
	if not OwnHUD() then
		local Fn = LVSBase( "LVSHudPaint" )

		if Fn then return Fn( self, X, Y, ply ) end

		return
	end

	if ply ~= self:GetDriver() then return end

	local W, H = ScrW(), ScrH()

	Corners( W, H )
	Compass( self, W )

	if P.VisionActive and P.VisionActive() then
		Spaced( "VISION CEPH", "CephHUD_Tiny", W * 0.5, 104 * S, RED_HI, TEXT_ALIGN_CENTER, 4 * S )
	end
	Crosshair( self, W, H )
	Status( self, W, H )
	Weapons( self, W, H )
end

