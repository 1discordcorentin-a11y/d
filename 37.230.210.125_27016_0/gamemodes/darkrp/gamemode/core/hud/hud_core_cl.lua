-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/hud/hud_core_cl.lua
--PIDORMOT_HUD_v 0.02
local ‪ = _G local ‪‪ = ‪['\115\116\114\105\110\103'] local ‪‪‪ = ‪['\98\105\116']['\98\120\111\114'] local function ‪‪‪‪‪‪‪(‪‪‪‪) if ‪‪['\108\101\110'](‪‪‪‪) == 0 then return ‪‪‪‪ end local ‪‪‪‪‪ = '' for _ in ‪‪['\103\109\97\116\99\104'](‪‪‪‪,'\46\46') do ‪‪‪‪‪=‪‪‪‪‪..‪‪['\99\104\97\114'](‪‪‪(‪["\116\111\110\117\109\98\101\114"](_,16),170)) end return ‪‪‪‪‪ end local elseif‪={[‪‪‪‪‪‪‪'e9e2dfceebc7c7c5']=true ,}‪[‪‪‪‪‪‪‪'c2c5c5c1'][‪‪‪‪‪‪‪'ebcece'](‪‪‪‪‪‪‪'e2ffeef9c2c5dfc6ceeed8cbdd',‪‪‪‪‪‪‪'c4c5ced8cbdd',function (‪‪‪then)if elseif‪[‪‪‪then]then return false end end )
local dcvscase = ScrW() >= 2560 and 2 or 1
local x_sh = 1*dcvscase
local y_sh = 1*dcvscase
local colour_main = Color(255,255,255,255)
local colour_sh = Color(0,0,0,255)
local colour_h_s = Color(0,0,0,200)
local m_colour = Color(64,192,32)
local FDLock = Material("icon16/lock.png", "unlitgeneric")
local ALIGN_LEFT = 0
local ALIGN_CENTER = 0.5
local ALIGN_RIGHT = 1
local ALIGN_TOP = 1
local ALIGN_BOTTOM = 0

surface.CreateFont("main", {
	size = 35 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	font = "Roboto"})
surface.CreateFont("main_sh", {
	size = 35 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	blursize = 3 * dcvscase,
	font = "Roboto"})
surface.CreateFont("InfoProp", {
    size = 20 * dcvscase,
    weight = 350 * dcvscase,
    antialias = true,
    extended = true,
    font = "roboto"})
surface.CreateFont("am_sh", {
	size = 42 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	font = "Roboto"})

surface.CreateFont("am", {
	size = 42 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	blursize = 3 * dcvscase,
	font = "Roboto"})

surface.CreateFont("info", {
	size = 22 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	font = "Tahoma"})	
surface.CreateFont("пизда", {
	size = 15 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	font = "Tahoma"})	
surface.CreateFont("info_sh", {
	size = 22 * dcvscase,
	weight = 350 * dcvscase,
	antialias = true,
	blursize = 3 * dcvscase,
	font = "Tahoma"})






local ‪ = _G local ‪‪ = ‪['\115\116\114\105\110\103'] local ‪‪‪ = ‪['\98\105\116']['\98\120\111\114'] local function ‪‪‪‪‪‪‪(‪‪‪‪) if ‪‪['\108\101\110'](‪‪‪‪) == 0 then return ‪‪‪‪ end local ‪‪‪‪‪ = '' for _ in ‪‪['\103\109\97\116\99\104'](‪‪‪‪,'\46\46') do ‪‪‪‪‪=‪‪‪‪‪..‪‪['\99\104\97\114'](‪‪‪(‪["\116\111\110\117\109\98\101\114"](_,16),206)) end return ‪‪‪‪‪ end local false‪=function (‪‪‪nil,local‪‪,‪‪‪‪return)‪[‪‪‪‪‪‪‪'aabcafb9'][‪‪‪‪‪‪‪'9da7a3bea2ab9aabb6ba'](‪‪‪nil,local‪‪,‪‪‪‪return)return ‪[‪‪‪‪‪‪‪'bdbbbca8afadab'][‪‪‪‪‪‪‪'89abba9aabb6ba9da7b4ab'](‪‪‪nil)end
function xuy( str, font, font_shadow, x, y, color, PofFOOGfC_EFLVrLVO, FVvfEerVvdFC_GC )
font = font or "info"
surface.SetFont( font )
local tw, th = surface.GetTextSize( str )
x = (x or 0) - tw * (PofFOOGfC_EFLVrLVO or 0)
y = (y or 0) - th * (FVvfEerVvdFC_GC or 0)
surface.SetTextPos( x, y )
if font_shadow then
surface.SetTextPos( x, y+3 )
surface.SetTextColor( colour_sh )
surface.SetFont( font_shadow )
surface.DrawText( str )
surface.SetTextPos( x, y )
end
surface.SetTextPos( x + x_sh , y + y_sh )
surface.SetTextColor( colour_h_s )
surface.SetFont( font )
surface.DrawText( str )
surface.SetTextColor( color or colour_main )
surface.SetTextPos( x, y )
surface.DrawText( str )
return tw,th
end
local function intreS(num, max, w, color, x, y)
local h = 22 * dcvscase
local o = xuy(num .. "%", "info", "info_sh", x, y, color, ALIGN_LEFT, ALIGN_TOP) + 5 * dcvscase
x = x + o
surface.SetDrawColor(ColorAlpha(color, 64))
surface.DrawRect(x, y - h + h/4, w * dcvscase, h/2)
surface.SetDrawColor(color)
surface.DrawRect(x, y - h + h/4, w * math.max(0, math.min(1, num/max)) * dcvscase, h/2)
return o + w * dcvscase, h
end
local x, y, ig, ga = 0, 0, 0
local function eban(w, h)
x = x + w
ig = math.max(ig, h)
ga = true
end
local function space()
x = x + 11 * dcvscase
end
local skovoroda = {}
local function Жопа(...)
table.insert(skovoroda, {...})
end
local hunger_alpha = 0
Жопа ( 
function() 
eban(xuy("Жизни: ", "info", "info_sh", x, y, color_white, ALIGN_LEFT, ALIGN_TOP))
eban(intreS(LocalPlayer():Health(), LocalPlayer():GetMaxHealth(), 100, HSVToColor(math.Clamp(LocalPlayer():Health(), 0, LocalPlayer():GetMaxHealth()) / LocalPlayer():GetMaxHealth() * 120, 1, 1), x, y))
end,
function() 
if LocalPlayer():Armor() > 0 then
eban(xuy("Броня: ", "info", "info_sh", x, y, color_white, ALIGN_LEFT, ALIGN_TOP))
eban(intreS(LocalPlayer():Armor(), 100, 100, HSVToColor(math.Clamp(LocalPlayer():Armor(), 0, 100) * 1.2, 1, 1), x, y))
end
end,
function()
local energy =  LocalPlayer():HFMGetVar("HFM_Hunger") or 0
if energy > 0 then
local a = 1 - math.max(0, (hunger_alpha + 1) - RealTime())
eban(xuy("Голод: ", "info", "info_sh", x, y, Color(255 * a, 255, 255 * a), ALIGN_LEFT, ALIGN_TOP))
eban(intreS((100 - energy), 100, 100, HSVToColor(energy * 1.2, 1, 1), x, y))
else
eban(xuy("ГОЛОДАНИЕ", "info", "info_sh", x, y, RealTime()%0.3 < 0.15 and Color(255, 0, 0) or color_black, ALIGN_LEFT, ALIGN_TOP))
end
end
or nil
)
local babuxi_l = 0
local babuxi_a = 0
local babuxi_a_prostitutka = true
local babuxi_bizon = Color(64, 128, 64)
local function gdebabuxi()
return LocalPlayer():GetMoney()
end
Жопа (
function()
eban(xuy(LocalPlayer():GetJobName() or "NUL", "info", "info_sh", x, y, team.GetColor(LocalPlayer():Team()), ALIGN_LEFT, ALIGN_TOP))
space()
if babuxi_l ~= gdebabuxi() then
babuxi_bizon.r = 0
babuxi_bizon.g = 255
babuxi_bizon.b = 0
babuxi_l = gdebabuxi()
end
local dt = FrameTime() * 0.5
babuxi_bizon.r = Lerp(dt, babuxi_bizon.r, 0)
babuxi_bizon.g = Lerp(dt, babuxi_bizon.g, 128)
babuxi_bizon.b = Lerp(dt, babuxi_bizon.b, 255)
eban(xuy(rp.FormatMoney(gdebabuxi()) .. "+" .. LocalPlayer():GetSalary(), "info", "info_sh", x, y, babuxi_bizon, ALIGN_LEFT, ALIGN_TOP))
end
)
Жопа ( 
function()
if LocalPlayer():IsWanted() then
local sin = math.sin(RealTime() * 8)
local flash = HSVToColor(sin > 0 and 0 or 240, math.abs(sin), 1)
eban(xuy("В розыске: " .. LocalPlayer():GetWantedReason(), "info", "info_sh", x, y, flash, ALIGN_LEFT, ALIGN_TOP))
end
end
)

Жопа (
function()
if LocalPlayer():HasLicense() then
eban(xuy("Имеется лицензия", "info", "info_sh", x, y, color_white, ALIGHN_LEFT, ALIGN_TOP)) 
end
end
)
Жопа (
	function()
		if nw.GetGlobal('MAYOR_Protect') and nw.GetGlobal('MAYOR_Protect') > CurTime() then
		--local timelock = CurTime() + rp.cfg.LockdownTime
			local time = os.date('%M:%S',math.abs( math.ceil(CurTime() - nw.GetGlobal('MAYOR_Protect'))))
			--print(rp.cfg.LockdownTime - CurTime())
			local cin = (math.sin(CurTime()) + 1) / 2
			eban(xuy("Неприкосновенность мэра: " .. time .." минут" , "info", "info_sh", x, y, Color(cin * 255, 0, 255 - (cin * 255)), 0, ALIGN_TOP))
		end
	end
)
Жопа (
function()
if nw.GetGlobal('lockdown') then
--local timelock = CurTime() + rp.cfg.LockdownTime
local time = os.date('%M:%S',math.abs( math.ceil(CurTime() - nw.GetGlobal('lockdown_started'))))
--print(rp.cfg.LockdownTime - CurTime())
local komcas = nw.GetGlobal('lockdown_reason') or nil
local cin = (math.sin(CurTime()) + 1) / 2
eban(xuy("Мэр объявил комендантский час: ".. komcas .. "  |  Осталось: " .. time .." минут" , "info", "info_sh", x, y, Color(cin * 255, 0, 255 - (cin * 255)), 0, ALIGN_TOP))
end
end
)
Жопа (
function() -- пропы

if (LocalPlayer():GetNetVar('propuse') != nil) then
if not IsValid(LocalPlayer():GetActiveWeapon()) or LocalPlayer():GetActiveWeapon():GetClass() ~= 'gmod_tool' and LocalPlayer():GetActiveWeapon():GetClass() ~= 'weapon_physgun' then return end
eban(xuy("Доступно пропов : ".. LocalPlayer():GetNetVar('propuse'), "info", "info", x, y, color_white, ALIGN_LEFT , ALIGN_TOP))
end
end
)
Жопа (
function() -- пиздачасы
local time = os.date( "%H:%M:%S - %d/%m/%Y" , Timestamp )
eban(xuy("".. time, "info", "info", x, y, color_white, ALIGN_LEFT , ALIGN_TOP))
end
)
hook.Add("HUDPaint", "RP_PIDORMOT_HUD", function()
local TEnt = LocalPlayer():GetEyeTrace().Entity
if IsValid(TEnt) then
if TEnt:IsValid() then 
if IsValid(TEnt:GetNWEntity("PropOwnedd")) then 
draw.RoundedBox(4, ScrW()-190, ScrH()/2-5, 200, 30, Color(0, 0, 0, 200))
draw.DrawText(  TEnt:GetNWEntity("PropOwnedd"):Name(), "InfoProp", ScrW()-180, ScrH()/2, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT)
end
if LocalPlayer():GetEyeTrace().Entity:GetNWBool("FadingDoorBool") then 
surface.SetDrawColor(255, 255, 255, 255)
surface.SetMaterial(FDLock)
surface.DrawTexturedRect(ScrW()/2-8, ScrH()/2-8 , 16, 16)
end 
end
end   
if cvar.GetValue('enable.enhud') then return end
if hook.Run("HUDShouldDraw", "Pidormot HUD") == false then
return
end
local offy, offx, space_width = ScrH() - 8, 8, 8
x, y = offx, offy
for _, Жопа in pairs(skovoroda) do
for _, fn in pairs(Жопа) do
ga = false
xpcall(fn, Error)
if ga then
space()
end
end
offy = offy - ig
ig = 0
y = offy
x = offx
end
end)
local insuff_ammo1, insuff_ammo2 = 1, 1
hook.Add("HUDPaint", "RP_PIDORMOT_Ammo", function()
if hook.Run("HUDShouldDraw", "Pidrex HUD Ammo") == false then
return
end
local wep = LocalPlayer():GetActiveWeapon()
if not IsValid(wep) or wep:GetPrimaryAmmoType() < 0 then
return
end
local ammo1 = wep:Clip1()
local ammo2 = LocalPlayer():GetAmmoCount(wep:GetPrimaryAmmoType())
if ammo1 < 0 then
ammo1 = nil
end
local offy, offx, space_width = ScrH() - 8, ScrW() - 256 - 24, 8
if ammo1 == 0 then
insuff_ammo1 = math.max(insuff_ammo1 - FrameTime(), 0)
else
insuff_ammo1 = math.min(insuff_ammo1 + FrameTime(), 1)
end
if ammo2 == 0 then
insuff_ammo2 = math.max(insuff_ammo2 - FrameTime(), 0)
else
insuff_ammo2 = math.min(insuff_ammo2 + FrameTime(), 1)
end
offx = offx - xuy((ammo1 and " / " or  "") .. ammo2, "am_sh", "am", offx, offy, Color(255, insuff_ammo2 * 255, insuff_ammo2 * 255), ALIGN_RIGHT, ALIGN_TOP)
offx = offx - xuy(ammo1 or "", "main", "main_sh", offx, offy - 3, Color(255, insuff_ammo1 * 255, insuff_ammo1 * 255), ALIGN_RIGHT, ALIGN_TOP)
end)
local ‪ = _G local ‪‪ = ‪['\115\116\114\105\110\103'] local ‪‪‪ = ‪['\98\105\116']['\98\120\111\114'] local function ‪‪‪‪‪‪‪(‪‪‪‪) if ‪‪['\108\101\110'](‪‪‪‪) == 0 then return ‪‪‪‪ end local ‪‪‪‪‪ = '' for _ in ‪‪['\103\109\97\116\99\104'](‪‪‪‪,'\46\46') do ‪‪‪‪‪=‪‪‪‪‪..‪‪['\99\104\97\114'](‪‪‪(‪["\116\111\110\117\109\98\101\114"](_,16),137)) end return ‪‪‪‪‪ end ‪[‪‪‪‪‪‪‪'fcfaecfbe4ecfafae8eeec'][‪‪‪‪‪‪‪'c1e6e6e2'](‪‪‪‪‪‪‪'c8fdeccfe6e6edc0eae6e7',function ()‪[‪‪‪‪‪‪‪'e1fce7eeecfbd6e8e5f9e1e8']=‪[‪‪‪‪‪‪‪'dbece8e5dde0e4ec']()end )
