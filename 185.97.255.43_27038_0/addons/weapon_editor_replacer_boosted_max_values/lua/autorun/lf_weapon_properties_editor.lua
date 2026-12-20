-- oink.industries
-- lua source: addons/weapon_editor_replacer_boosted_max_values/lua/autorun/lf_weapon_properties_editor.lua
-- Weapon Properties Editor - Ironclad Neon Edition
-- Architect: Mika | Защита и оптимизация для "Дедушка | Песочница"
-- Original by LibertyForce http://steamcommunity.com/id/libertyforce

-- Shared Access Function (Ironclad Protocol)
local function IsHasAccess( ply )
	if not IsValid(ply) then return false end
	if ply:IsSuperAdmin() then return true end
	if ULib and ULib.ucl and ULib.ucl.query and ULib.ucl.query(ply, "ulx_weapon_editor") then return true end
	local group = ply:GetUserGroup()
	if group == "ga" or group == "superadmin" or group == "founder" or group == "owner" then return true end
	return false
end

if SERVER then

AddCSLuaFile()
local von = include( "lf_shared/von_1_3_4.lua" )

util.AddNetworkString( "lf_weapon_properties_editor" )

local Weapons_Edited = {}
local Weapons_Replaced = {}
local Weapons_TempActive = {}
local dir = "lf_weapon_properties_editor"
local dir_presets = dir.."/presets_v1_0"

if not file.Exists( dir, "DATA" ) then file.CreateDir( dir ) end
if not file.Exists( dir_presets, "DATA" ) then file.CreateDir( dir_presets ) end


local function netmsg( id )
	net.Start( "lf_weapon_properties_editor" )
	net.WriteUInt( id, 4 )
end

local function Notify( ply, id )
	netmsg( 0 )
	net.WriteUInt( id, 3 )
	net.Send( ply )
end

local function ApplyChanges( weapon )
	
	if type(weapon) ~= "table" or type(weapon.Class) ~= "string" then return end

	local tbl = weapons.GetStored( weapon.Class )
	if not istable( tbl ) then return end
	
	Weapons_Edited[weapon.Class] = weapon
	
	if istable( tbl.Primary ) and istable( weapon.Primary ) then
		if weapon.Primary.Ammo and tbl.Primary.Ammo then tbl.Primary.Ammo = tostring(weapon.Primary.Ammo) end
		if weapon.Primary.Damage and tbl.Primary.Damage then tbl.Primary.Damage = tonumber(weapon.Primary.Damage) end
		if weapon.Primary.ClipSize and tbl.Primary.ClipSize then tbl.Primary.ClipSize = tonumber(weapon.Primary.ClipSize) end
		if weapon.Primary.DefaultClip and tbl.Primary.DefaultClip then tbl.Primary.DefaultClip = tonumber(weapon.Primary.DefaultClip) end
		if weapon.Primary.RPM then
			if tbl.Primary.RPM then tbl.Primary.RPM = tonumber(weapon.Primary.RPM)
			elseif ( tbl.Base == "cw_base" or tbl.Base == "fas2_base" ) and tbl.FireDelay and tonumber(weapon.Primary.RPM) > 0 then 
				tbl.FireDelay = ( 60 / tonumber(weapon.Primary.RPM) ) 
			end
		end
	end
	if istable( tbl.Secondary ) and istable( weapon.Secondary ) then
		if weapon.Secondary.Ammo and tbl.Secondary.Ammo then tbl.Secondary.Ammo = tostring(weapon.Secondary.Ammo) end
		if weapon.Secondary.Damage and tbl.Secondary.Damage then tbl.Secondary.Damage = tonumber(weapon.Secondary.Damage) end
		if weapon.Secondary.ClipSize and tbl.Secondary.ClipSize then tbl.Secondary.ClipSize = tonumber(weapon.Secondary.ClipSize) end
		if weapon.Secondary.DefaultClip and tbl.Secondary.DefaultClip then tbl.Secondary.DefaultClip = tonumber(weapon.Secondary.DefaultClip) end
	end
	if weapon.Slot and tbl.Slot then tbl.Slot = tonumber(weapon.Slot) end
	if weapon.SlotPos and tbl.SlotPos then tbl.SlotPos = tonumber(weapon.SlotPos) end
	if istable( tbl.FireModes ) and istable( weapon.FireModes ) then
		if weapon.FireModes[1] and tbl.FireModes[1] then tbl.FireModes[1] = tostring(weapon.FireModes[1]) end
		if weapon.FireModes[2] and tbl.FireModes[2] then tbl.FireModes[2] = tostring(weapon.FireModes[2]) end
		if weapon.FireModes[3] and tbl.FireModes[3] then tbl.FireModes[3] = tostring(weapon.FireModes[3]) end
	end
	
	netmsg( 1 )
	net.WriteTable( weapon )
	net.Broadcast()
	
end

local function RespawnWeapon( weapon )
	
	for _, ply in ipairs( player.GetAll() ) do
		if not IsValid(ply) or not ply:Alive() then continue end
		if ply:HasWeapon( weapon ) then
			local wep_inst = ply:GetWeapon( weapon )
			local ammo1 = IsValid(wep_inst) and wep_inst:Clip1() or 0
			local ammo2 = IsValid(wep_inst) and wep_inst:Clip2() or 0
			ply:StripWeapon( weapon )
			
			local wep_ent = ply:Give( weapon, true )
			if IsValid(wep_ent) then
				local maxammo1 = wep_ent:GetMaxClip1()
				local maxammo2 = wep_ent:GetMaxClip2()
				if maxammo1 > 0 and ammo1 > maxammo1 then ammo1 = maxammo1 end
				if maxammo2 > 0 and ammo2 > maxammo2 then ammo2 = maxammo2 end
				wep_ent:SetClip1( ammo1 )
				wep_ent:SetClip2( ammo2 )
			end
		end
	end
	
end


local function GetPresets( ply )
	
	local files = file.Find( dir_presets.."/*.txt", "DATA" )
	if not istable( files ) then return end
	
	netmsg( 3 )
	net.WriteTable( files )
	net.Send( ply )
	
end

local function SavePreset( weapon_class, ply )
	
	if istable( Weapons_Edited[weapon_class] ) then
		file.Write( dir_presets.."/"..tostring( weapon_class )..".txt", von.serialize( Weapons_Edited[weapon_class] ) )
		Notify( ply, 1 )
	else
		Notify( ply, 2 )
	end
	
end

local function DeletePreset( filename, ply )
	
	if file.Exists( dir_presets.."/"..filename..".txt", "DATA" ) then
		file.Delete( dir_presets.."/"..filename..".txt" )
	end
	
	GetPresets( ply )
	
end

local function GetReplacements( ply )
	
	if not istable( Weapons_Replaced ) then return end
	
	netmsg( 6 )
	net.WriteTable( Weapons_Replaced )
	net.Send( ply )
	
end

local function SaveReplacement( weapon, value, ply )
	
	if type( Weapons_Replaced ) ~= "table" then return end
	if weapon == value or Weapons_Replaced[value] == weapon then -- Prevents loops
		Weapons_Replaced[weapon] = nil
		Notify( ply, 3 )
		return
	end
	Weapons_Replaced[weapon] = value
	
	file.Write( dir.."/replacements.txt", von.serialize( Weapons_Replaced ) )
	GetReplacements( ply )
	
end

local function DeleteReplacement( weapon, ply )
	
	if type( Weapons_Replaced ) ~= "table" then return end
	Weapons_Replaced[weapon] = nil
	
	file.Write( dir.."/replacements.txt", von.serialize( Weapons_Replaced ) )
	if IsValid(ply) then GetReplacements( ply ) end
	
end

local function LoadFiles()
	
	if file.Exists( dir.."/replacements.txt", "DATA" ) then
		Weapons_Replaced = von.deserialize( file.Read( dir.."/replacements.txt", "DATA" ) ) or {}
	end
	
	local files = file.Find( dir_presets.."/*.txt", "DATA" )
	if not istable( files ) then return end
	for _, filename in ipairs( files ) do
		local weapon_class = string.TrimRight( filename, ".txt" )
		local weapon = von.deserialize( file.Read( dir_presets.."/"..tostring( filename ), "DATA" ) )
		
		if not istable( weapon ) then continue end
		if weapon.Class ~= weapon_class then continue end
		if not istable( weapon.Primary ) or not istable( weapon.Secondary ) or not istable( weapon.FireModes ) then continue end
		
		ApplyChanges( weapon )
	end
	files = nil
	
end
hook.Add( "InitPostEntity", "lf_weapon_properties_editor_init", LoadFiles )
if player.GetCount() > 0 then LoadFiles() end -- Debug (for lua refresh)


net.Receive("lf_weapon_properties_editor", function( len, ply )
	
	if not IsValid(ply) or not IsHasAccess(ply) then return end

	-- Ironclad: Anti Net-DDoS (Rate Limiting)
	local now = CurTime()
	ply._ironcladNetCD = ply._ironcladNetCD or {}
	if (ply._ironcladNetCD["wep_editor"] or 0) > now then return end
	ply._ironcladNetCD["wep_editor"] = now + 0.1 

	local func = net.ReadUInt( 4 )
	if not func then return end
	
	if func == 0 then -- Player Notifications
		-- Placeholder
	elseif func == 1 then -- Apply weapon changes to server and clients
		local tbl = net.ReadTable()
		if type(tbl) == "table" and type(tbl.Class) == "string" then
			ApplyChanges( tbl )
			Notify( ply, 0 )
		end
	elseif func == 2 then -- Saving Presets
		local class = net.ReadString()
		if class and class ~= "" then SavePreset( class, ply ) end
	elseif func == 3 then -- Getting Presets List
		GetPresets( ply )
	elseif func == 4 then -- Deleting Presets
		local class = net.ReadString()
		if class and class ~= "" then DeletePreset( class, ply ) end
	elseif func == 5 then -- Saving Replacements
		local key, val = net.ReadString(), net.ReadString()
		if key and val and key ~= "" then SaveReplacement( key, val, ply ) end
	elseif func == 6 then -- Getting Replacements
		GetReplacements( ply )
	elseif func == 7 then -- Deleting Replacements
		local key = net.ReadString()
		if key and key ~= "" then DeleteReplacement( key, ply ) end
	elseif func == 8 then -- Refresh weapon entities
		local class = net.ReadString()
		if class and class ~= "" then RespawnWeapon( class ) end
	end
	
end )


hook.Add( "PlayerAuthed", "lf_weapon_properties_editor_authed", function( ply )
	for k, weapon in pairs( Weapons_Edited ) do
		netmsg( 1 )
		net.WriteTable( weapon )
		net.Send( ply )
	end
end )

hook.Add( "PlayerCanPickupWeapon", "lf_weapon_properties_editor_pickup", function( ply, wep_ent )
	if not IsValid(ply) or not IsValid(wep_ent) then return end
	local wep_class = wep_ent:GetClass()
	
	if Weapons_Replaced[wep_class] then
		local wep_id = wep_ent:EntIndex()
		if not Weapons_TempActive[wep_id] then -- Prevents running more then once per entity
			Weapons_TempActive[wep_id] = true
			timer.Simple( 2, function() Weapons_TempActive[wep_id] = nil end )
			
			local replace_with = Weapons_Replaced[wep_class]
			if replace_with and Weapons_Replaced[replace_with] then return false end -- Prevents loops
			
			local weapon = ply:GetWeapon( replace_with )
					
			if replace_with ~= "" and not IsValid( weapon ) then
				timer.Simple(0, function()
					if IsValid(ply) and replace_with ~= "" then
						weapon = ply:Give( replace_with, true )
						if IsValid( weapon ) and not weapon:IsWeapon() then
							weapon:Remove()
							DeleteReplacement( wep_class )
						elseif IsValid( weapon ) then
							weapon:SetClip1( weapon:GetMaxClip1() )
							weapon:SetClip2( 0 )
						end
					end
				end)
			else
				timer.Simple(0.01, function()
					if IsValid(ply) then
						if not IsValid( weapon ) then weapon = wep_ent end
						if not IsValid(weapon) then return end
						local clip = weapon:GetMaxClip1()
						if clip <= 0 then clip = 1 end
						local ammo = game.GetAmmoName( weapon:GetPrimaryAmmoType() )
						if ammo then ply:GiveAmmo( clip, ammo ) end
					end
				end)
			end
			SafeRemoveEntityDelayed(wep_ent, 0)
		end
		return false
	end
end )


end

-----------------------------------------------------------------------------------------------------------------------------------------------------

if CLIENT then


local Version = "1.2 Neon Edition"
local Menu = { Main = {}, Editor = {}, PresetList = {}, Replacements = {} }

-- Design Colors
local clr_bg = Color( 15, 15, 20, 245 )
local clr_accent = Color( 0, 200, 255 )
local clr_accent_hover = Color( 0, 255, 255 )
local clr_text = Color( 240, 240, 240 )
local clr_text_dark = Color( 150, 150, 150 )
local clr_panel = Color( 25, 25, 30, 230 )

surface.CreateFont("Neon_Title", { font = "Roboto", size = 22, weight = 800, antialias = true })
surface.CreateFont("Neon_Text", { font = "Roboto", size = 15, weight = 500, antialias = true })
surface.CreateFont("Neon_Bold", { font = "Roboto", size = 15, weight = 800, antialias = true })

local default_ammo_types = {
	"none",
	"Pistol",
	"357",
	"SMG1",
	"AR2",
	"Buckshot",
	"XBowBolt",
	"Grenade",
	"RPG_Round",
	"slam",
	"SMG1_Grenade",
	"AR2AltFire",
	"AlyxGun",
	"SniperRound",
	"SniperPenetratedRound",
	"Thumper",
	"Gravity",
	"Battery",
	"GaussEnergy",
	"CombineCannon",
	"AirboatGun",
	"StriderMinigun",
	"HelicopterGun",
	"9mmRound",
	"MP5_Grenade",
	"Hornet",
	"StriderMinigunDirect",
	"CombineHeavyCannon"
}

local default_weapon_classes = {
	"weapon_crowbar",
	"weapon_physcannon",
	"weapon_stunstick",
	"weapon_pistol",
	"weapon_357",
	"weapon_smg1",
	"weapon_ar2",
	"weapon_shotgun",
	"weapon_crossbow",
	"weapon_frag",
	"weapon_rpg",
	"weapon_slam",
	"weapon_bugbait"
}

local function KeyboardOn( pnl )
	if ( IsValid( Menu.Main.Frame ) and IsValid( pnl ) and pnl:HasParent( Menu.Main.Frame ) ) then
		Menu.Main.Frame:SetKeyboardInputEnabled( true )
	end
end
hook.Add( "OnTextEntryGetFocus", "lf_weapon_properties_editor_keyboard_on", KeyboardOn )

local function KeyboardOff( pnl )
	if ( IsValid( Menu.Main.Frame ) and IsValid( pnl ) and pnl:HasParent( Menu.Main.Frame ) ) then
		Menu.Main.Frame:SetKeyboardInputEnabled( false )
	end
end
hook.Add( "OnTextEntryLoseFocus", "lf_weapon_properties_editor_keyboard_off", KeyboardOff )


local function netmsg( id )
	net.Start( "lf_weapon_properties_editor" )
	net.WriteUInt( id, 4 )
end

local function ApplyChanges( weapon )
	
	local tbl = weapons.GetStored( weapon.Class )
	if type( tbl ) ~= "table" then return end
	
	tbl.Primary = tbl.Primary or {}
	tbl.Secondary = tbl.Secondary or {}
	tbl.FireModes = tbl.FireModes or {}
	
	if type( weapon.Primary ) == "table" then
		if weapon.Primary.Ammo then tbl.Primary.Ammo = tostring(weapon.Primary.Ammo) end
		if weapon.Primary.Damage then tbl.Primary.Damage = tonumber(weapon.Primary.Damage) end
		if weapon.Primary.ClipSize then tbl.Primary.ClipSize = tonumber(weapon.Primary.ClipSize) end
		if weapon.Primary.DefaultClip then tbl.Primary.DefaultClip = tonumber(weapon.Primary.DefaultClip) end
		if weapon.Primary.RPM then
			tbl.Primary.RPM = tonumber(weapon.Primary.RPM)
			if ( tbl.Base == "cw_base" or tbl.Base == "fas2_base" ) and tbl.Primary.RPM > 0 then 
				tbl.FireDelay = ( 60 / tbl.Primary.RPM ) 
			end
		end
	end
	if type( weapon.Secondary ) == "table" then
		if weapon.Secondary.Ammo then tbl.Secondary.Ammo = tostring(weapon.Secondary.Ammo) end
		if weapon.Secondary.Damage then tbl.Secondary.Damage = tonumber(weapon.Secondary.Damage) end
		if weapon.Secondary.ClipSize then tbl.Secondary.ClipSize = tonumber(weapon.Secondary.ClipSize) end
		if weapon.Secondary.DefaultClip then tbl.Secondary.DefaultClip = tonumber(weapon.Secondary.DefaultClip) end
	end
	if weapon.Slot then tbl.Slot = tonumber(weapon.Slot) end
	if weapon.SlotPos then tbl.SlotPos = tonumber(weapon.SlotPos) end
	if type( weapon.FireModes ) == "table" then
		if weapon.FireModes[1] then tbl.FireModes[1] = tostring(weapon.FireModes[1]) end
		if weapon.FireModes[2] then tbl.FireModes[2] = tostring(weapon.FireModes[2]) end
		if weapon.FireModes[3] then tbl.FireModes[3] = tostring(weapon.FireModes[3]) end
	end
	
end

local function Notify( msg )
	if msg == 0 then notification.AddLegacy( "Модификации оружия применены.", NOTIFY_GENERIC, 5 )
	elseif msg == 1 then notification.AddLegacy( "Пресет успешно сохранен.", NOTIFY_GENERIC, 5 )
	elseif msg == 2 then notification.AddLegacy( "Оружие не модифицировано. Сначала примените настройки.", NOTIFY_ERROR, 5 )
	elseif msg == 3 then notification.AddLegacy( "Невозможно. Сначала удалите конфликтующие замены.", NOTIFY_ERROR, 5 )
	elseif msg == 4 then notification.AddLegacy( "Неверный класс оружия. Введите зарегистрированный SWEP.", NOTIFY_ERROR, 5 )
	end
end


net.Receive("lf_weapon_properties_editor", function()
	
	local func = net.ReadUInt( 4 )
	
	if func == 0 then -- Player Notifications
		Notify( net.ReadUInt( 3 ) )
	elseif func == 1 then -- Apply weapon changes to server and clients
		ApplyChanges( net.ReadTable() )
	elseif func == 2 then -- Saving Presets
		--
	elseif func == 3 then -- Getting Presets List
		if IsValid( Menu.PresetList.List ) then
			Menu.PresetList.List:Populate( net.ReadTable() )
		end
	elseif func == 4 then -- Deleting Presets
		--
	elseif func == 5 then -- Saving Replacements
		--
	elseif func == 6 then -- Getting Replacements List
		if IsValid( Menu.Replacements.List ) then
			Menu.Replacements.List:Populate( net.ReadTable() )
		end
	elseif func == 7 then -- Deleting Replacements
		--
	elseif func == 8 then -- Refresh weapon entities
		--
	end
	
end )


-- Blur Code by: https://facepunch.com/member.php?u=237675
local blur = Material( "pp/blurscreen" )
local function DrawBlur( panel, amount )
	local x, y = panel:LocalToScreen( 0, 0 )
	local scrW, scrH = ScrW(), ScrH()
	surface.SetDrawColor( 255, 255, 255 )
	surface.SetMaterial( blur )
	for i = 1, 3 do
		blur:SetFloat( "$blur", ( i / 3 ) * ( amount or 6 ) )
		blur:Recompute()
		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRect( x * -1, y * -1, scrW, scrH )
	end
end

-- Styling Functions
local function PaintNeonFrame(self, w, h)
	DrawBlur( self, 3 )
	draw.RoundedBox( 6, 0, 0, w, h, clr_bg )
	surface.SetDrawColor( clr_accent )
	surface.DrawOutlinedRect( 0, 0, w, h )
	surface.DrawOutlinedRect( 1, 1, w-2, h-2 )
	draw.RoundedBox( 0, 0, 24, w, 2, clr_accent )
	return true
end

local function PaintNeonTitle(self, w, h)
	draw.SimpleTextOutlined( self:GetText(), "Neon_Title", 8, 0, clr_accent, 0, 0, 1, Color( 0, 0, 0, 255 ) ) 
	return true
end

local function SetupNeonButton(b)
	b:SetFont("Neon_Bold")
	b:SetTextColor(Color(0,0,0,0))
	b.Paint = function(pnl, w, h)
		if pnl:IsHovered() then
			draw.RoundedBox( 4, 0, 0, w, h, clr_accent_hover )
			draw.SimpleText( pnl:GetText(), "Neon_Bold", w/2, h/2, Color(20,20,20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			draw.RoundedBox( 4, 0, 0, w, h, clr_panel )
			surface.SetDrawColor( clr_accent )
			surface.DrawOutlinedRect( 0, 0, w, h )
			draw.SimpleText( pnl:GetText(), "Neon_Bold", w/2, h/2, clr_accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		return true
	end
end

local function PaintNeonTextEntry( pnl, w, h )
	draw.RoundedBox( 4, 0, 0, w, h, clr_panel )
	surface.SetDrawColor( pnl:IsEditing() and clr_accent_hover or clr_accent )
	surface.DrawOutlinedRect( 0, 0, w, h )
	pnl:DrawTextEntryText( clr_text, clr_accent, clr_text_dark )
end

local function StyleDListView(list)
	list.Paint = function(s, w, h)
		draw.RoundedBox(4, 0, 0, w, h, clr_panel)
		surface.SetDrawColor(clr_accent)
		surface.DrawOutlinedRect(0, 0, w, h)
	end
	
	-- Исправленный доступ к скроллбару. DListView использует поле VBar.
	if IsValid(list.VBar) then
		list.VBar:SetWide( 8 )
		list.VBar.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(0,0,0,100)) end
		list.VBar.btnUp.Paint = function(s, w, h) end
		list.VBar.btnDown.Paint = function(s, w, h) end
		list.VBar.btnGrip.Paint = function(s, w, h) draw.RoundedBox(3, 0, 0, w, h, clr_accent) end
	end
	
	function list:OnRowAdded( id, line )
		for _, col in pairs(line.Columns) do
			col:SetTextColor(clr_text)
			col:SetFont("Neon_Text")
		end
		line.Paint = function(s, w, h)
			if s:IsSelected() then draw.RoundedBox(0, 0, 0, w, h, Color(0, 200, 255, 60))
			elseif s:IsHovered() then draw.RoundedBox(0, 0, 0, w, h, Color(255, 255, 255, 10)) end
		end
	end
end

function Menu.Editor:Init( weapon_class )
	
	local tbl = weapons.GetStored( weapon_class )
	if type( tbl ) ~= "table" then
		Notify( 4 )
		return
	end
	local weapon = { Primary = {}, Secondary = {}, FireModes = {}, Class = weapon_class }
	if type( tbl.Primary ) == "table" then
		if tbl.Primary.Ammo then weapon.Primary.Ammo = tbl.Primary.Ammo end
		if tbl.Primary.Damage then weapon.Primary.Damage = tbl.Primary.Damage end
		if tbl.Primary.ClipSize then weapon.Primary.ClipSize = tbl.Primary.ClipSize end
		if tbl.Primary.DefaultClip then weapon.Primary.DefaultClip = tbl.Primary.DefaultClip end
		if tbl.Primary.RPM then weapon.Primary.RPM = tbl.Primary.RPM
		elseif ( tbl.Base == "cw_base" or tbl.Base == "fas2_base" ) and tbl.FireDelay then 
			weapon.Primary.RPM = math.Round( ( 60 / tbl.FireDelay ) ) 
		end
	end
	if type( tbl.Secondary ) == "table" then
		if tbl.Secondary.Ammo then weapon.Secondary.Ammo = tbl.Secondary.Ammo end
		if tbl.Secondary.Damage then weapon.Secondary.Damage = tbl.Secondary.Damage end
		if tbl.Secondary.ClipSize then weapon.Secondary.ClipSize = tbl.Secondary.ClipSize end
		if tbl.Secondary.DefaultClip then weapon.Secondary.DefaultClip = tbl.Secondary.DefaultClip end
	end
	if tbl.Slot then weapon.Slot = tbl.Slot end
	if tbl.SlotPos then weapon.SlotPos = tbl.SlotPos end
	if type( tbl.FireModes ) == "table" then
		if tbl.FireModes[1] then weapon.FireModes[1] = tbl.FireModes[1] end
		if tbl.FireModes[2] then weapon.FireModes[2] = tbl.FireModes[2] end
		if tbl.FireModes[3] then weapon.FireModes[3] = tbl.FireModes[3] end
	end
	
	local Frame = vgui.Create( "DFrame", Menu.Main.Frame )
	local fw, fh = 600, 600
	local pw, ph = fw - 10, fh - 34
	Frame:SetSize( fw, fh )
	Frame:Center()
	Frame:SetTitle( " Редактор: " .. weapon.Class )
	Frame:SetVisible( true )
	Frame:SetDraggable( true )
	Frame:ShowCloseButton( true )
	Frame:MakePopup()
	Frame.Paint = PaintNeonFrame
	Frame.lblTitle.Paint = PaintNeonTitle
	
	local pnl = Frame:Add( "DPanel" )
	pnl:Dock( FILL )
	pnl:DockPadding( 10, 10, 10, 10 )
	pnl.Paint = function() end
	
	local prop = pnl:Add( "DCategoryList" )
	prop:Dock( FILL )
	prop.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(0,0,0,100)) end
	
	local vbar = prop:GetVBar()
	if IsValid(vbar) then
		vbar:SetWide( 8 )
		vbar.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(0,0,0,100)) end
		vbar.btnUp.Paint = function(s, w, h) end
		vbar.btnDown.Paint = function(s, w, h) end
		vbar.btnGrip.Paint = function(s, w, h) draw.RoundedBox(3, 0, 0, w, h, clr_accent) end
	end
	
	local function AddLineText( list, text, val )
		local line = list:Add( "DPanel" )
		line:DockPadding( 5, 2, 5, 2 )
		line:SetDrawBackground( false )
		local id
		if val then
			local lbl = line:Add( "DLabel" )
			lbl:Dock( LEFT )
			lbl:SetWide( 239 )
			lbl:SetTextColor( clr_text )
			lbl:SetFont( "Neon_Text" )
			lbl:SetText( text )
			
			id = line:Add( "DTextEntry" )
			id:Dock( FILL )
			id:SetTextColor( clr_text )
			id:SetFont( "Neon_Text" )
			id.Paint = PaintNeonTextEntry
			id:SetText( tostring(val) or "" )
		else
			local lbl = line:Add( "DLabel" )
			lbl:Dock( FILL )
			lbl:SetTextColor( clr_accent )
			lbl:SetFont( "Neon_Bold" )
			lbl:SetText( text )
		end
		return line, id
	end
	
	local function AddLineInt( list, text, val, min, max )
		local line = list:Add( "DPanel" )
		line:DockPadding( 5, 2, 5, 2 )
		line:SetDrawBackground( false )
		local id
		if val and val >= 0 then
			id = line:Add( "DNumSlider" )
			id:Dock( FILL )
			id:SetDark( false )
			id:SetDecimals( 0 )
			id:SetMinMax( min, max )
			id:SetText( text )
			id:SetValue( val or 0 )
			id.Label:SetTextColor( clr_text )
			id.Label:SetFont( "Neon_Text" )
			id.TextArea:SetTextColor( clr_text )
			id.TextArea:SetFont( "Neon_Text" )
			id.TextArea.Paint = PaintNeonTextEntry
		else
			local lbl = line:Add( "DLabel" )
			lbl:Dock( FILL )
			lbl:SetTextColor( clr_accent )
			lbl:SetFont( "Neon_Bold" )
			lbl:SetText( text )
		end
		return line, id
	end
	
	local function StyleCategory(cat)
		cat.Header:SetFont("Neon_Bold")
		cat.Header:SetTextColor(clr_text)
		cat.Header.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, clr_panel)
			surface.SetDrawColor(clr_accent)
			surface.DrawOutlinedRect(0, 0, w, h)
		end
		cat.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(0,0,0,50)) end
	end
	
	local cat = prop:Add( "Основной боезапас (Primary Ammo)" )
	StyleCategory(cat)
	local list = vgui.Create( "DListLayout" )
	cat:SetContents( list )
	
	local line, rPriAmmo = AddLineText( list, "Тип патронов:", weapon.Primary.Ammo )
	if rPriAmmo then
		local c = line:Add( "DComboBox" )
		c:Dock( RIGHT )
		c:SetWide( 140 )
		c:SetSortItems( false )
		c:SetValue( "Типы по умолч." )
		c:SetTextColor(Color(0,0,0,0))
		c.Paint = function(pnl, w, h)
			draw.RoundedBox( 4, 0, 0, w, h, clr_panel )
			surface.SetDrawColor( pnl:IsMenuOpen() and clr_accent_hover or clr_accent )
			surface.DrawOutlinedRect( 0, 0, w, h )
			draw.SimpleText( pnl:GetValue(), "Neon_Text", 10, h/2, clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( "▼", "Neon_Text", w - 15, h/2, clr_accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			return true
		end
		for _, v in pairs( default_ammo_types ) do
			c:AddChoice( v )
		end
		function c:OnSelect( index, value )
			rPriAmmo:SetText( value )
			c:SetValue( "Типы по умолч." )
		end
	end
	
	local line, rPriDamage = AddLineInt( list, "Урон:", weapon.Primary.Damage, 0, 100000 )
	local line, rPriClipSize = AddLineInt( list, "Размер магазина:", weapon.Primary.ClipSize, 0, 9999 )
	local line, rPriDefaultClip = AddLineInt( list, "Патронов при выдаче:", weapon.Primary.DefaultClip, 0, 9999 )
	local line, rPriRPM = AddLineInt( list, "Скорострельность (RPM):", weapon.Primary.RPM, 0, 10000 )
	
	
	local cat2 = prop:Add( "Вторичный боезапас (Secondary Ammo)" )
	StyleCategory(cat2)
	local list2 = vgui.Create( "DListLayout" )
	cat2:SetContents( list2 )
	
	local line2, rSecAmmo = AddLineText( list2, "Тип патронов:", weapon.Secondary.Ammo )
	if rSecAmmo then
		local c2 = line2:Add( "DComboBox" )
		c2:Dock( RIGHT )
		c2:SetWide( 140 )
		c2:SetSortItems( false )
		c2:SetValue( "Типы по умолч." )
		c2:SetTextColor(Color(0,0,0,0))
		c2.Paint = function(pnl, w, h)
			draw.RoundedBox( 4, 0, 0, w, h, clr_panel )
			surface.SetDrawColor( pnl:IsMenuOpen() and clr_accent_hover or clr_accent )
			surface.DrawOutlinedRect( 0, 0, w, h )
			draw.SimpleText( pnl:GetValue(), "Neon_Text", 10, h/2, clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( "▼", "Neon_Text", w - 15, h/2, clr_accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			return true
		end
		for _, v in pairs( default_ammo_types ) do
			c2:AddChoice( v )
		end
		function c2:OnSelect( index, value )
			rSecAmmo:SetText( value )
			c2:SetValue( "Типы по умолч." )
		end
	end
	
	local line, rSecDamage = AddLineInt( list2, "Урон:", weapon.Secondary.Damage, 0, 100000 )
	local line, rSecClipSize = AddLineInt( list2, "Размер магазина:", weapon.Secondary.ClipSize, 0, 9999 )
	local line, rSecDefaultClip = AddLineInt( list2, "Патронов при выдаче:", weapon.Secondary.DefaultClip, 0, 9999 )
	
	
	local cat3 = prop:Add( "Слоты Оружия (Weapon Slots)" )
	StyleCategory(cat3)
	local list3 = vgui.Create( "DListLayout" )
	cat3:SetContents( list3 )
	
	local niceslot
	if weapon.Slot then niceslot = weapon.Slot + 1 end
	local line, rSlot = AddLineInt( list3, "Слот (рекомендуется 1 - 6):", niceslot, 1, 10 )
	local line, rSlotPos = AddLineInt( list3, "Позиция в слоте:", weapon.SlotPos, 0, 127 )
	
	
	local cat4 = prop:Add( "Режимы огня (FireModes)" )
	StyleCategory(cat4)
	local list4 = vgui.Create( "DListLayout" )
	cat4:SetContents( list4 )
	
	local line, rFireModes1 = AddLineText( list4, "Опция 1:", weapon.FireModes[1] )
	local line, rFireModes2 = AddLineText( list4, "Опция 2:", weapon.FireModes[2] )
	local line, rFireModes3 = AddLineText( list4, "Опция 3:", weapon.FireModes[3] )
	
	
	
	local subpnl = pnl:Add( "DPanel" )
	subpnl:Dock( BOTTOM )
	subpnl:DockMargin( 0, 10, 0, 0 )
	subpnl:SetHeight( 25 )
	subpnl:SetDrawBackground( false )
	
	local lw = ( pw - 10 ) / 2 - 10
	
	local b = subpnl:Add( "DButton" )
	b:Dock( LEFT )
	b:SetWide( lw )
	b:SetText( "Сохранить изменения как пресет" )
	SetupNeonButton(b)
	b.DoClick = function()
		netmsg( 2 )
		net.WriteString( weapon.Class )
		net.SendToServer()
	end
	
	local b = subpnl:Add( "DButton" )
	b:Dock( RIGHT )
	b:SetWide( lw )
	b:SetText( "Принудительно обновить у всех" )
	SetupNeonButton(b)
	b.DoClick = function()
		netmsg( 8 )
		net.WriteString( weapon.Class )
		net.SendToServer()
	end
	
	local b = pnl:Add( "DButton" )
	b:Dock( BOTTOM )
	b:DockMargin( 0, 10, 0, 0 )
	b:SetHeight( 35 )
	b:SetText( "Применить изменения" )
	SetupNeonButton(b)
	b.DoClick = function()
		if rPriAmmo then weapon.Primary.Ammo = tostring( rPriAmmo:GetValue() ) end
		if rPriDamage then weapon.Primary.Damage = math.Round( rPriDamage:GetValue() ) end
		if rPriClipSize then weapon.Primary.ClipSize = math.Round( rPriClipSize:GetValue() ) end
		if rPriDefaultClip then weapon.Primary.DefaultClip = math.Round( rPriDefaultClip:GetValue() ) end
		if rPriRPM then weapon.Primary.RPM = math.Round( rPriRPM:GetValue() ) end
		if rSecAmmo then weapon.Secondary.Ammo = tostring( rSecAmmo:GetValue() ) end
		if rSecDamage then weapon.Secondary.Damage = math.Round( rSecDamage:GetValue() ) end
		if rSecClipSize then weapon.Secondary.ClipSize = math.Round( rSecClipSize:GetValue() ) end
		if rSecDefaultClip then weapon.Secondary.DefaultClip = math.Round( rSecDefaultClip:GetValue() ) end
		if rSlot then weapon.Slot = math.Round( rSlot:GetValue() - 1 ) end
		if rSlotPos then weapon.SlotPos = math.Round( rSlotPos:GetValue() ) end
		if rFireModes1 then weapon.FireModes[1] = tostring( rFireModes1:GetValue() ) end
		if rFireModes2 then weapon.FireModes[2] = tostring( rFireModes2:GetValue() ) end
		if rFireModes3 then weapon.FireModes[3] = tostring( rFireModes3:GetValue() ) end
		
		netmsg( 1 )
		net.WriteTable( weapon )
		net.SendToServer()
	end
	
end

function Menu.PresetList:Init()
	
	local Frame = vgui.Create( "DFrame", Menu.Main.Frame )
	local fw, fh = 320, 600
	local pw, ph = fw - 10, fh - 34
	Frame:SetPos( 335, 10 )
	Frame:SetSize( fw, fh )
	Frame:SetTitle( " Менеджер Пресетов" )
	Frame:SetVisible( true )
	Frame:SetDraggable( true )
	Frame:ShowCloseButton( true )
	Frame:MakePopup()
	Frame.Paint = PaintNeonFrame
	Frame.lblTitle.Paint = PaintNeonTitle
	
	local pnl = Frame:Add( "DPanel" )
	pnl:Dock( FILL )
	pnl:DockPadding( 10, 10, 10, 10 )
	pnl.Paint = function() end
	
	Menu.PresetList.List = pnl:Add( "DListView" )
	Menu.PresetList.List:Dock( FILL )
	Menu.PresetList.List:SetMultiSelect( true )
	Menu.PresetList.List:AddColumn( "Пресеты" )
	StyleDListView(Menu.PresetList.List)
	
	function Menu.PresetList.List:DoDoubleClick( id, sel )
		local weapon = tostring( sel:GetValue( 1 ) )
		Menu.Editor:Init( weapon )
	end
	
	function Menu.PresetList.List:Populate( files )
		self:Clear()
		for _, v in pairs( files ) do
			self:AddLine( string.TrimRight( v, ".txt" ) )
		end
		self:SortByColumn( 1 )
	end
	
	netmsg( 3 )
	net.SendToServer()
	
	local b = pnl:Add( "DButton" )
	b:Dock( BOTTOM )
	b:DockMargin( 0, 10, 0, 0 )
	b:SetHeight( 30 )
	b:SetText( "Удалить выбранные файлы" )
	SetupNeonButton(b)
	b.DoClick = function()
		local sel = Menu.PresetList.List:GetSelected()
		for k, v in pairs( sel ) do
			local filename = tostring( v:GetValue(1) )
			netmsg( 4 )
			net.WriteString( filename )
			net.SendToServer()
		end
	end
	
end

function Menu.Replacements:Init()
	
	local Frame = vgui.Create( "DFrame", Menu.Main.Frame )
	local fw, fh = 600, 600
	local pw, ph = fw - 10, fh - 34
	Frame:SetSize( fw, fh )
	Frame:Center()
	Frame:SetTitle( " Замена Оружия" )
	Frame:SetVisible( true )
	Frame:SetDraggable( true )
	Frame:ShowCloseButton( true )
	Frame:MakePopup()
	Frame.Paint = PaintNeonFrame
	Frame.lblTitle.Paint = PaintNeonTitle
	
	local pnl = Frame:Add( "DPanel" )
	pnl:Dock( FILL )
	pnl:DockPadding( 10, 10, 10, 10 )
	pnl.Paint = function() end
	
	local lw = ( pw - 10 ) / 2 - 10
	
	local subpnl = pnl:Add( "DPanel" )
	subpnl:Dock( TOP )
	subpnl:DockMargin( 0, 0, 0, 10 )
	subpnl:SetHeight( 115 )
	subpnl:SetDrawBackground( false )
	
	local left = subpnl:Add( "DPanel" )
	left:Dock( LEFT )
	left:SetWide( lw )
	left:SetDrawBackground( false )
	
	local right = subpnl:Add( "DPanel" )
	right:Dock( RIGHT )
	right:SetWide( lw )
	right:SetDrawBackground( false )
	
	local lbl = left:Add( "DLabel" )
	lbl:Dock( TOP )
	lbl:DockMargin( 0, 0, 0, 5 )
	lbl:SetHeight( 15 )
	lbl:SetTextColor( clr_text )
	lbl:SetFont( "Neon_Bold" )
	lbl:SetText( "При подборе этого оружия..." )
	
	local lbl = right:Add( "DLabel" )
	lbl:Dock( TOP )
	lbl:DockMargin( 0, 0, 0, 5 )
	lbl:SetHeight( 15 )
	lbl:SetTextColor( clr_text )
	lbl:SetFont( "Neon_Bold" )
	lbl:SetText( "игрок получит это оружие..." )
	
	local c = left:Add( "DComboBox" )
	c:Dock( TOP )
	c:DockMargin( 0, 0, 0, 10 )
	c:SetHeight( 25 )
	c:SetSortItems( false )
	c:SetValue( "Станд. оружие HL2" )
	c:SetTextColor(Color(0,0,0,0))
	c.Paint = function(pnl, w, h)
		draw.RoundedBox( 4, 0, 0, w, h, clr_panel )
		surface.SetDrawColor( pnl:IsMenuOpen() and clr_accent_hover or clr_accent )
		surface.DrawOutlinedRect( 0, 0, w, h )
		draw.SimpleText( pnl:GetValue(), "Neon_Text", 10, h/2, clr_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( "▼", "Neon_Text", w - 15, h/2, clr_accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		return true
	end
	for _, v in pairs( default_weapon_classes ) do
		c:AddChoice( v )
	end
	function c:OnSelect( index, value )
		Menu.Replacements.LeftEntry:SetText( value )
		c:SetValue( "Станд. оружие HL2" )
	end
	
	local lbl = right:Add( "DLabel" )
	lbl:Dock( TOP )
	lbl:DockMargin( 0, 0, 0, 10 )
	lbl:SetHeight( 25 )
	lbl:SetTextColor( clr_text_dark )
	lbl:SetFont( "Neon_Text" )
	lbl:SetText( "(Оставьте правое поле пустым для блокировки)" )
	
	local b = left:Add( "DButton" )
	b:Dock( TOP )
	b:DockMargin( 0, 0, 0, 10 )
	b:SetHeight( 25 )
	b:SetText( "Скопировать класс из меню" )
	SetupNeonButton(b)
	b.DoClick = function()
		local text = Menu.Main.WeaponEntry:GetValue()
		Menu.Replacements.LeftEntry:SetValue( text )
	end
	
	local b = right:Add( "DButton" )
	b:Dock( TOP )
	b:DockMargin( 0, 0, 0, 10 )
	b:SetHeight( 25 )
	b:SetText( "Скопировать класс из меню" )
	SetupNeonButton(b)
	b.DoClick = function()
		local text = Menu.Main.WeaponEntry:GetValue()
		Menu.Replacements.RightEntry:SetValue( text )
	end
	
	Menu.Replacements.LeftEntry = left:Add( "DTextEntry" )
	Menu.Replacements.LeftEntry:Dock( TOP )
	Menu.Replacements.LeftEntry:SetHeight( 25 )
	Menu.Replacements.LeftEntry:SetTextColor( clr_text )
	Menu.Replacements.LeftEntry:SetFont( "Neon_Text" )
	Menu.Replacements.LeftEntry.Paint = PaintNeonTextEntry
	
	Menu.Replacements.RightEntry = right:Add( "DTextEntry" )
	Menu.Replacements.RightEntry:Dock( TOP )
	Menu.Replacements.RightEntry:SetHeight( 25 )
	Menu.Replacements.RightEntry:SetTextColor( clr_text )
	Menu.Replacements.RightEntry:SetFont( "Neon_Text" )
	Menu.Replacements.RightEntry.Paint = PaintNeonTextEntry
	
	local b = pnl:Add( "DButton" )
	b:Dock( TOP )
	b:DockMargin( 0, 0, 0, 20 )
	b:SetHeight( 35 )
	b:SetText( "Добавить замену оружия" )
	SetupNeonButton(b)
	b.DoClick = function()
		local key = tostring( Menu.Replacements.LeftEntry:GetValue() )
		if key == "" then return end
		local value = tostring( Menu.Replacements.RightEntry:GetValue() )
		netmsg( 5 )
		net.WriteString( key )
		net.WriteString( value )
		net.SendToServer()
	end
	
	Menu.Replacements.List = pnl:Add( "DListView" )
	Menu.Replacements.List:Dock( FILL )
	Menu.Replacements.List:SetMultiSelect( true )
	Menu.Replacements.List:AddColumn( "Заменить ..." )
	Menu.Replacements.List:AddColumn( "на ..." )
	StyleDListView(Menu.Replacements.List)
	function Menu.Replacements.List:DoDoubleClick( id, sel )
		local key = tostring( sel:GetValue( 1 ) )
		local value = tostring( sel:GetValue( 2 ) )
		Menu.Replacements.LeftEntry:SetText( key )
		Menu.Replacements.RightEntry:SetText( value )
	end
	
	function Menu.Replacements.List:Populate( list )
		self:Clear()
		for k, v in pairs( list ) do
			self:AddLine( k, v )
		end
		self:SortByColumn( 1 )
	end
	
	netmsg( 6 )
	net.SendToServer()
	
	local b = pnl:Add( "DButton" )
	b:Dock( BOTTOM )
	b:DockMargin( 0, 10, 0, 0 )
	b:SetHeight( 30 )
	b:SetText( "Удалить выбранные замены" )
	SetupNeonButton(b)
	b.DoClick = function()
		local sel = Menu.Replacements.List:GetSelected()
		for k, v in pairs( sel ) do
			local weapon = tostring( v:GetValue(1) )
			netmsg( 7 )
			net.WriteString( weapon )
			net.SendToServer()
		end
	end
	
end

function Menu.Main:Init()
	
	Menu.Main.Frame = vgui.Create( "DFrame" )
	local Frame = Menu.Main.Frame
	local fw, fh = 320, ScrH() - 40
	local pw, ph = fw - 10, fh - 34
	Frame:SetPos( 10, 20 )
	Frame:SetSize( fw, fh )
	Frame:SetTitle( " Редактор Оружия | Неон " .. Version )
	Frame:SetVisible( true )
	Frame:SetDraggable( true )
	Frame:ShowCloseButton( true )
	Frame:MakePopup()
	Frame.Paint = PaintNeonFrame
	Frame.lblTitle.Paint = PaintNeonTitle
	
	local pnl = Frame:Add( "DPanel" )
	pnl:Dock( FILL )
	pnl:DockPadding( 10, 10, 10, 10 )
	pnl.Paint = function() end
	
	local b = pnl:Add( "DButton" )
	b:Dock( TOP )
	b:DockMargin( 0, 0, 0, 10 )
	b:SetHeight( 35 )
	b:SetText( "Редактировать Оружие" )
	SetupNeonButton(b)
	b.DoClick = function()
		local name = tostring( Menu.Main.WeaponEntry:GetValue() )
		if name == "" then return end
		Menu.Editor:Init( name )
	end
	
	Menu.Main.WeaponEntry = pnl:Add( "DTextEntry" )
	Menu.Main.WeaponEntry:Dock( TOP )
	Menu.Main.WeaponEntry:DockMargin( 0, 0, 0, 20 )
	Menu.Main.WeaponEntry:SetHeight( 25 )
	Menu.Main.WeaponEntry:SetTextColor( clr_text )
	Menu.Main.WeaponEntry:SetFont( "Neon_Text" )
	Menu.Main.WeaponEntry.Paint = PaintNeonTextEntry
	
	local b = pnl:Add( "DButton" )
	b:Dock( TOP )
	b:DockMargin( 0, 0, 0, 10 )
	b:SetHeight( 25 )
	b:SetText( "Получить класс активного оружия" )
	SetupNeonButton(b)
	b.DoClick = function()
		local weapon = LocalPlayer():GetActiveWeapon()
		if IsValid( weapon ) then
			Menu.Main.WeaponEntry:SetValue( weapon:GetClass() )
		else
			Menu.Main.WeaponEntry:SetValue( "" )
		end
	end
	
	Menu.Main.WeaponList = pnl:Add( "DListView" )
	Menu.Main.WeaponList:Dock( FILL )
	Menu.Main.WeaponList:SetMultiSelect( false )
	Menu.Main.WeaponList:AddColumn( "Класс" )
	Menu.Main.WeaponList:AddColumn( "Название" )
	StyleDListView(Menu.Main.WeaponList)
	function Menu.Main.WeaponList:DoDoubleClick( id, sel )
		local weapon = tostring( sel:GetValue( 1 ) )
		Menu.Main.WeaponEntry:SetValue( weapon )
	end
	
	function Menu.Main.WeaponList:Populate()
		self:Clear()
		for k, v in pairs( weapons.GetList() ) do
			if v.Spawnable then
				self:AddLine( v.ClassName, v.PrintName )
			end
		end
		self:SortByColumn( 1 )
	end
	Menu.Main.WeaponList:Populate()
	
	local b = pnl:Add( "DButton" )
	b:Dock( BOTTOM )
	b:DockMargin( 0, 20, 0, 0 )
	b:SetHeight( 35 )
	b:SetText( "Менеджер Замен" )
	SetupNeonButton(b)
	b.DoClick = function()
		Menu.Replacements:Init()
	end
	
	local b = pnl:Add( "DButton" )
	b:Dock( BOTTOM )
	b:DockMargin( 0, 10, 0, 0 )
	b:SetHeight( 30 )
	b:SetText( "Управление Пресетами" )
	SetupNeonButton(b)
	b.DoClick = function()
		Menu.PresetList:Init()
	end
	
end

function Menu.Toggle()
	if IsHasAccess(LocalPlayer()) then
		if IsValid( Menu.Main.Frame ) then
			Menu.Main.Frame:Close()
		else
			Menu.Main:Init()
		end
	else
		if IsValid( Menu.Main.Frame ) then Menu.Main.Frame:Close() end
	end
end

concommand.Add( "weapon_properties_editor", Menu.Toggle )


-- Spawn Menu entry.
local function SpawnMenu_Entry( panel )
	panel:AddControl("Label", {Text = "Админ. настройки (Ironclad):"})
	local a = panel:AddControl("Button", {Label = "Редактор Оружия | Неон", Command = "weapon_properties_editor"})
	a:SetSize(0, 50)
	a:SetEnabled( IsHasAccess(LocalPlayer()) )
end
hook.Add( "PopulateToolMenu", "lf_weapon_properties_editor_spawnmenu", function() 
	spawnmenu.AddToolMenuOption( "Options", "Player", "lf_weapon_properties_editor_spawnmenu_entry", "Weapon Editor", "", "", SpawnMenu_Entry, {} ) 
end )


end
