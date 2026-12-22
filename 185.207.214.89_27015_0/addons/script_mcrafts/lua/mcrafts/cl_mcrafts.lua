-- oink.industries
-- lua source: addons/script_mcrafts/lua/mcrafts/cl_mcrafts.lua
local color_yellow = Color( 200, 200, 0 )
local color_red = Color( 255, 0, 0 )
local color_new = Color( 45, 225, 245 )
local color_recipe = Color( 205, 30, 30 )

--[[ local craftEffects = {
	[ "sphere_effect" ] = function( ply )
		if not IsValid(ply) then
			return
		end

		local created = {}
		for i = 0, 2 do
			local ent = ents.CreateClientside( "pfx4_09" )
			table.insert( created, ent )
			ent:SetPos( ply:GetPos( ) )
			ent:SetParent( ply )
			ent:Spawn( )

			ent:SetAnimOffset( i * 120 )
		end

		return created
	end
}

local function loadPlayerEffects( ply, visible )
	if !IsValid( ply ) or !ply:IsPlayer( ) then return end
	if ply == LocalPlayer( ) then
		visible = LocalPlayer( ):ShouldDrawLocalPlayer( )
	end

	local accessories = ply:GetNetVar( "PlayerAccessory" ) or {}

	if ply.effects then
		for k, v in pairs( ply.effects ) do
			if IsValid( v ) then
				v:Remove( )
			end
		end
		ply.effects = nil
	end

	MCrafts.Effects[ ply ] = nil

	if !visible or ply:GetNoDraw( ) then
		return
	end

	ply.effects = {}
	for k, v in pairs( accessories ) do
		if craftEffects[ k ] then
			local items = craftEffects[ k ]( ply )
			table.Add( ply.effects, items )
		end
	end

	MCrafts.Effects[ ply ] = true
end

hook.Add("EntityRemoved", "MCrafts.EffectsClear", function(ent)
	if not ent:IsPlayer() then
		return
	end

	local accs = ent.MAccs
	if accs then
		for id, mdl in pairs(accs) do
			mdl:Remove()
		end
	end

	local effs = ent.effects
	if effs then
		for k, v in pairs(effs) do
			if IsValid(v) then
				v:Remove()
			end
		end

		MCrafts.Effects[ent] = nil
	end
end)

MCrafts.Effects = MCrafts.Effects or {}

timer.Create( "MCrafts.EffectsValidator", 1, 0, function( )
	for ply, eff in pairs( MCrafts.Effects ) do
		if !IsValid( ply ) then
			MCrafts.Effects[ ply ] = nil
			break
		end

		local visible = !ply:GetNoDraw( )
		if (!visible and ply.effects) or (visible and !ply.effects) then
			print("handle", visible, ply.effects)
			loadPlayerEffects( ply )
		end
	end
end )

local oldVisible = false
timer.Create( "MCrafts.Effects", 1, 0, function( )
	if !IsValid( LocalPlayer( ) ) then return end
	local visible = LocalPlayer( ):ShouldDrawLocalPlayer( )
	if oldVisible != visible then
		oldVisible = visible
		loadPlayerEffects( LocalPlayer( ), visible )
	end
end )

hook.Add( "NotifyShouldTransmit", "mcrafts.accessories", loadPlayerEffects )
hook.Add( "ThirdPersonChanged", "MCrafts.Effects", function(visible)
	loadPlayerEffects( LocalPlayer( ), visible )
end)
hook.Add( "OnPlayerAccessoriesLoaded", "mcrafts.accessories", function( ply, data )
	if !IsValid( ply ) or !ply:IsPlayer( ) then return end

	loadPlayerEffects( ply, !ply:IsDormant( ) )
end )--]]

hook.Add( "AccessoryNetworkUpdate", "mcrafts.accessory", function( pl, data )
    if not IsValid( pl ) then
        return
    end

    pl.MAccs = pl.MAccs or {}

    for id, mdl in pairs( pl.MAccs ) do
        mdl:Remove( )
        pl.MAccs[id] = nil
    end

    for k in pairs( data ) do
        if not data[k] then
            continue
        end

        local acc = MCrafts.accessories[k]
        if not acc then
            continue
        end

        local mdl = ClientsideModel( acc.model, RENDERGROUP_OPAQUE )
        mdl:SetNoDraw( true )

        pl.MAccs[k] = mdl
    end
end )

net.Receive( "mcrafts.accessory", function( )
    hook.Run( "AccessoryNetworkUpdate", net.ReadEntity( ), net.ReadTable( ) )
end )

hook.Add( "PostPlayerDraw", "mcraft.accs", function( pl )
    if not IsValid( pl ) or pl:Health( ) <= 0 then
        return
    end

    local accs = pl.MAccs
    if not accs then
        return
    end

    for id, mdl in pairs( accs ) do
        if not IsValid( mdl ) then
            continue
        end

        local acc = MCrafts.accessories[id]

        local bone_id = pl:LookupBone( acc.bone )
        if not bone_id then
            continue
        end

        local matrix = pl:GetBoneMatrix( bone_id )
        if not matrix then
            continue
        end
        local pos, ang = matrix:GetTranslation(), matrix:GetAngles()
        pos, ang = acc.pos( pos, ang, mdl )

        mdl:SetPos( pos )
        mdl:SetAngles( ang )

        mdl:SetRenderOrigin( pos )
        mdl:SetRenderAngles( ang )

        mdl:SetupBones( )
        mdl:DrawModel( )

        mdl:SetRenderOrigin( )
        mdl:SetRenderAngles( )

        if acc.scale then
            mdl:SetModelScale( acc.scale )
        end

        if acc.anim then
            mdl:SetSequence( acc.anim )
        end
    end
end )

local nextDown = 0
hook.Add( "PreRender", "BindCrafts", function( )
    if gui.IsGameUIVisible( ) or (not input.IsKeyDown( KEY_M )) or (CurTime( ) < nextDown) then
        return
    end

    local focus = vgui.GetKeyboardFocus( )
    if IsValid( focus ) then
        return
    end

    cmd.Run( "crafts" )
    nextDown = CurTime( ) + 0.25
end )

--[[ hook.Add("ThirdPersonChanged", "NotDrawAccessory((", function(state)
	for _, v in pairs(LocalPlayer():GetChildren()) do
		if !v.isacc then continue end
		v:SetNoDraw(!state)
	end
end) ]]

local ids = {
    [24] = 24,
    [25] = 25,
    [26] = 26,
    [27] = 27,
    [28] = 28,
    [29] = 29,
    [30] = 30,
    [31] = 31,
    [45] = 45,
    [46] = 46,
    [47] = 47,
    [48] = 48,
    [49] = 49,
    [50] = 50,
    [51] = 51,
    [52] = 52,
    [53] = 53,
    [54] = 54,
    [55] = 55,
    [56] = 56,
    [57] = 57,
    [58] = 58,
    [59] = 59,
    [60] = 60,
    [61] = 61,
    [62] = 62,
    [63] = 63,
    [64] = 64,
    [65] = 65,
    [67] = 67,
    [68] = 68,
    [73] = 73,
    [74] = 74,
    [75] = 75,
    [76] = 76,
    [77] = 77,
    [79] = 79,
    [80] = 80,
    [81] = 81,
    [82] = 82,
    [83] = 83,
    [84] = 84,
    [85] = 85,
    [86] = 86,
    [87] = 87,
    [88] = 88,
    [89] = 89,
    [90] = 90,
    [91] = 91,
    [92] = 92,
    [93] = 93,
    [94] = 94,
    [95] = 95,
    [96] = 96,
    [97] = 97,
    [98] = 98,
    [99] = 99,
    [100] = 100,
    [101] = 101
}

local idsp = {
    [32] = 32,
    [33] = 33,
    [34] = 34,
    [35] = 35,
    [36] = 36,
    [37] = 37,
    [38] = 38,
    [39] = 39
}

function MCrafts.OpenPetMenu( )
    local modelframe = vgui.Create( "ui_frame" )
    modelframe:SetSize( 500, 700 )
    modelframe:Center( )
    modelframe:MakePopup( )
    modelframe:SetTitle( "Меню питомцев" )

    local modelscroll = vgui.Create( "DScrollPanel", modelframe )
    modelscroll:Dock( FILL )

    local client = LocalPlayer( )
    local owned = {}
    for id, info in pairs( MCrafts.lists ) do
        if info.type ~= MCRAFTS_TYPES_PET then
            continue
        end

        if not client:HasMCraftsItem( info.uid ) then
            continue
        end

        owned[#owned + 1] = info
    end
    MCrafts.SortByRarity( owned )

    for _, info in ipairs( owned ) do
        local modellist = vgui.Create( "ui_button", modelscroll )
        modellist:Dock( TOP )
        modellist:DockMargin( 5, 5, 5, 0 )
        modellist:SetText( info.name )
        modellist:SetTextColor( info.recipe and color_red or (info.limit and color_yellow or color_white) )

        modellist.DoClick = function( )
            net.Start( "mcrafts.dopet" )
            net.WriteString( info.uid )
            net.SendToServer( )
        end
    end
end

function MCrafts.OpenModelMenu( )
    local modelframe = vgui.Create( "ui_frame" )
    modelframe:SetSize( 500, 700 )
    modelframe:Center( )
    modelframe:MakePopup( )
    modelframe:SetTitle( "Меню моделей" )

    local modelscroll = vgui.Create( "DScrollPanel", modelframe )
    modelscroll:Dock( FILL )
    modelscroll:DockMargin( 0, 5, 0, 0 )

    local client = LocalPlayer( )
    local owned = {}
    for id, info in pairs( MCrafts.lists ) do
        if info.type ~= MCRAFTS_TYPES_OTHER then
            continue
        end

        if info.target == nil then
            continue
        end

        if not client:HasMCraftsItem( info.uid ) then
            continue
        end

        owned[#owned + 1] = info
    end
    MCrafts.SortByRarity( owned )

    for _, info in ipairs( owned ) do
        local modellist = vgui.Create( "ui_button", modelscroll )
        modellist:Dock( TOP )
        modellist:DockMargin( 5, 5, 5, 0 )
        modellist:SetText( info.name )
        modellist:SetTextColor( info.recipe and color_red or (info.limit and color_yellow or color_white) )

        modellist.DoClick = function( )
            net.Start( "mcrafts.domodel" )
            net.WriteUInt( 2, 3 )
            net.WriteString( info.uid )
            net.SendToServer( )
        end
    end

    local customModels = LocalPlayer( ):GetNetVar( "PlayerModels" ) or {}
    for _, modelUid in pairs( customModels ) do
        local modelInfo = MCrafts.Models[modelUid]
        if not modelInfo then
            continue
        end

        local modellist = vgui.Create( "ui_button", modelscroll )
        modellist:Dock( TOP )
        modellist:DockMargin( 5, 5, 5, 0 )
        modellist:SetText( modelInfo.name )
        modellist:SetBackgroundColor( Color( 111, 202, 83 ) )

        modellist.DoClick = function( )
            net.Start( "mcrafts.domodel" )
            net.WriteUInt( 1, 3 )
            net.WriteString( modelUid )
            net.SendToServer( )
        end
    end

    local backmodel = vgui.Create( "ui_button", modelframe )
    backmodel:Dock( BOTTOM )
    backmodel:DockMargin( 5, 5, 5, 0 )
    backmodel:SetText( "Вернуть модель" )

    backmodel.DoClick = function( )
        net.Start( "mcrafts.domodel" )
        net.WriteUInt( 0, 3 )
        net.SendToServer( )
    end
end

// ЭТО БЛЯТЬ ЭКСПЕРИМЕНТ НАХУЙ ПОШЛИ НАХУЙ ШКОЛЬНИКИ ЕБАНЫЕ

surface.CreateFont( "mcrafts.simple", {
    font = "Roboto",
    extended = false,
    size = 13,
    weight = 800,
    antialias = true
} )

surface.CreateFont( "mcrafts.header", {
    font = "Arial",
    extended = true,
    size = 24,
    weight = 900,
    antialias = true
} )

surface.CreateFont( "mcrafts.text", {
    font = "Arial",
    extended = true,
    size = 20,
    weight = 900,
    antialias = true
} )

surface.CreateFont( "mcrafts.text2", {
    font = "Arial",
    extended = false,
    size = 24,
    weight = 300,
    antialias = true
} )

surface.CreateFont( "mcrafts.text3", {
    font = "Arial",
    extended = false,
    size = 28,
    weight = 700,
    antialias = true
} )

surface.CreateFont( "mcrafts.text4", {
    font = "Arial",
    extended = false,
    size = 16,
    weight = 900,
    antialias = true
} )

net.Receive( "mcrafts.limits", function( )
    MCrafts.Limits = net.ReadTable( )
end )

if true then
    return
end
function MCrafts.ShowMenu( )
    hook.Run( "MCraftsOpened" )

    ImgurImage( "XoQPCx7.png" )
    ImgurImage( "OlabxCI.png" )
    ImgurImage( "WlxLtw2.png" )
    ImgurImage( "iHKNDqY.png" )
    ImgurImage( "kabCGNu.png" )
    ImgurImage( "XVpM73b.png" )
    ImgurImage( "ALAg72B.png" )
    ImgurImage( "RXgQbhp.png" )
    ImgurImage( "KBbzHzb.png" )

    local mcols = {}

    mcols.bg = Color( 26, 26, 26 )
    mcols.orange = Color( 247, 183, 51 )
    mcols.orange.hovered = Color( 250, 193, 61 )
    mcols.button = Color( 30, 30, 30 )
    mcols.button.hovered = Color( 35, 35, 35 )
    mcols.panels = Color( 35, 35, 35 )
    mcols.content = Color( 45, 45, 45 )
    mcols.red = Color( 235, 75, 75 )
    mcols.gr = Color( 96, 242, 88 )
    mcols.green = Color( 0, 200, 0 )

    local ply = LocalPlayer( )

    // todo : Смени блять шрифты заебал

    local blur = Material( "pp/blurscreen" )
    local function DrawBlur( x, y, w, h, amount, passes )

        local x2, y2 = x / ScrW( ), y / ScrH( )
        local w2, h2 = (x + w) / ScrW( ), (y + h) / ScrH( )

        amount = amount or 5

        surface.SetMaterial( blur )
        surface.SetDrawColor( 255, 255, 255 )

        for i = -(passes or 0.2), 1, 0.2 do
            blur:SetFloat( "$blur", i * amount )
            blur:Recompute( )
            render.UpdateScreenEffectTexture( )
            surface.DrawTexturedRectUV( x, y, w, h, x2, y2, w2, h2 )
        end

    end

    local surface_SetFont = surface.SetFont
    local surface_GetTextSize = surface.GetTextSize
    local string_Explode = string.Explode
    local ipairs = ipairs

    local function StringWrap( font, text, width )
        surface_SetFont( font )

        local sw = surface_GetTextSize( " " )
        local ret = {}

        local w = 0
        local s = ""

        local t = string_Explode( "\n", text )
        for i = 1, #t do
            local t2 = string_Explode( " ", t[i], false )
            for i2 = 1, #t2 do
                local neww = surface_GetTextSize( t2[i2] )

                if (w + neww >= width) then
                    ret[#ret + 1] = s
                    w = neww + sw
                    s = t2[i2] .. " "
                else
                    s = s .. t2[i2] .. " "
                    w = w + neww + sw
                end
            end
            ret[#ret + 1] = s
            w = 0
            s = ""
        end

        if (s ~= "") then
            ret[#ret + 1] = s
        end

        return ret
    end

    local function DrawIcon( x, y, w, h, color, icon )

        surface.SetDrawColor( color )
        surface.SetMaterial( icon )
        surface.DrawTexturedRect( x, y, w, h )

    end

    local function SimpleText( text, font, w, h, color )
        return draw.SimpleText( text, font, w, h, color, 1, 1 )
    end

    if IsValid( MCraftsPanel ) then
        MCraftsPanel:Remove( )
    end

    local function clearSelecting( )
        if IsValid( MCraftsPanel.CraftsButton ) then
            MCraftsPanel.CraftsButton.selected = false
        end
        if IsValid( MCraftsPanel.UpgradeButton ) then
            MCraftsPanel.UpgradeButton.selected = false
        end
        if IsValid( MCraftsPanel.Inventory ) then
            MCraftsPanel.Inventory.selected = false
        end
    end

    MCraftsPanel = vgui.Create( "EditablePanel" )
    MCraftsPanel:SetSize( 1250, 710 )
    MCraftsPanel:Center( )
    MCraftsPanel:MakePopup( )
    MCraftsPanel.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 40, w, h - 30, mcols.bg )
    end

    MCraftsPanel.CloseButton = vgui.Create( "DButton", MCraftsPanel )
    MCraftsPanel.CloseButton:SetSize( 26, 26 )
    MCraftsPanel.CloseButton:SetText( "" )
    MCraftsPanel.CloseButton:SetPos( MCraftsPanel:GetWide( ) * .98, MCraftsPanel:GetTall( ) * .009 )
    MCraftsPanel.CloseButton.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, mcols.bg )
        DrawIcon( 7, 7, 13, 13, mcols.orange, ImgurImage( "Oj4KNwE.png" ) )
    end

    MCraftsPanel.CloseButton.DoClick = function( )
        if IsValid( MCraftsPanel ) then
            MCraftsPanel:Remove( )
        end
    end

    net.Start( "getples" )
    net.SendToServer( )

    local ch = 0

    net.Receive( "getples", function( )
        ch = net.ReadUInt( 10 )
    end )

    local tt, xx = surface.GetTextSize( "Топливо удачи: " .. (ch or 0) .. " / Баланс Руб.: " .. ply:IGSFunds( ) .. "руб." )
    MCraftsPanel.Balance = vgui.Create( "EditablePanel", MCraftsPanel )
    MCraftsPanel.Balance:SetSize( 492, 26 )
    MCraftsPanel.Balance:SetPos( MCraftsPanel:GetWide( ) - 580, MCraftsPanel:GetTall( ) * .009 )
    MCraftsPanel.Balance.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, mcols.bg )
        surface.SetDrawColor( mcols.orange )
        surface.DrawOutlinedRect( 0, 0, MCraftsPanel.Balance:GetWide( ), MCraftsPanel.Balance:GetTall( ), 2 )
        SimpleText( "Топливо удачи: " .. (ch or 0) .. " / Баланс Руб.: " .. ply:IGSFunds( ) .. "руб.", "mcrafts.text", w / 2, h / 2, color_white )
    end

    MCraftsPanel.AddFunds = vgui.Create( "DButton", MCraftsPanel )
    MCraftsPanel.AddFunds:SetSize( 26, 26 )
    MCraftsPanel.AddFunds:SetPos( MCraftsPanel:GetWide( ) - 80, MCraftsPanel:GetTall( ) * .009 )
    MCraftsPanel.AddFunds:SetText( "" )
    MCraftsPanel.AddFunds.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, mcols.bg )
        surface.SetDrawColor( mcols.orange )
        surface.DrawOutlinedRect( 0, 0, MCraftsPanel.AddFunds:GetWide( ), MCraftsPanel.AddFunds:GetTall( ), 2 )
        SimpleText( "+", "mcrafts.text", w / 2, h / 2, mcols.orange )
    end

    MCraftsPanel.AddFunds.DoClick = function( )
        IGS.WIN.Deposit( )
        if IsValid( MCraftsPanel ) then
            MCraftsPanel:Remove( )
        end
    end

    MCraftsPanel.ButtonLists = vgui.Create( "EditablePanel", MCraftsPanel )
    MCraftsPanel.ButtonLists:SetSize( 1200, 75 )
    MCraftsPanel.ButtonLists:Dock( LEFT )
    MCraftsPanel.ButtonLists:DockMargin( 25, 60, 20, 560 )

    local function SetCraftContent( )
        if IsValid( MCraftsPanel.ContentsCrafting ) then
            MCraftsPanel.ContentsCrafting:Remove( )
        end

        MCraftsPanel.ContentsCrafting = vgui.Create( "EditablePanel", MCraftsPanel.ContentPanel )
        MCraftsPanel.ContentsCrafting:Dock( FILL )

        MCraftsPanel.ContentsCrafting.CraftsPanel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting )
        MCraftsPanel.ContentsCrafting.CraftsPanel:Dock( LEFT )
        MCraftsPanel.ContentsCrafting.CraftsPanel:SetWide( 375 )

        local function SetContent( list )
            if IsValid( MCraftsPanel.ContentsCrafting.CategoryFillPanel ) then
                MCraftsPanel.ContentsCrafting.CategoryFillPanel:Remove( )
            end

            MCraftsPanel.ContentsCrafting.CategoryFillPanel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftsPanel )
            MCraftsPanel.ContentsCrafting.CategoryFillPanel:SetTall( 446 )
            MCraftsPanel.ContentsCrafting.CategoryFillPanel:Dock( TOP )

            MCraftsPanel.ContentsCrafting.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.ContentsCrafting.CategoryFillPanel )
            MCraftsPanel.ContentsCrafting.Scroll:Dock( FILL )
            MCraftsPanel.ContentsCrafting.Scroll:DockMargin( 0, 10, 0, 0 )
            local vbar = MCraftsPanel.ContentsCrafting.Scroll:GetVBar( )
            vbar:SetHideButtons( true )
            vbar.Paint = function( )
            end
            vbar.btnGrip.Paint = function( s, w, h )
                surface.SetDrawColor( mcols.orange.hovered )
                surface.DrawRect( 0, 0, w, h )
            end

            local function UnselectList( panel )
                for k, v in pairs( panel:GetParent( ):GetChildren( ) ) do
                    v.selected = false
                end
            end

            local function DrawItemWeapon( item )
                if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel ) then
                    MCraftsPanel.ContentsCrafting.CraftPanel:Remove( )
                    MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:Remove( )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting )
                MCraftsPanel.ContentsCrafting.CraftPanel:Dock( LEFT )
                MCraftsPanel.ContentsCrafting.CraftPanel:SetWide( 418 )
                MCraftsPanel.ContentsCrafting.CraftPanel:SetTall( 356 )
                MCraftsPanel.ContentsCrafting.CraftPanel:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:Dock( LEFT )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:SetTall( 536 )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:SetWide( 490 )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.bg = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.bg:Dock( LEFT )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.bg:SetWide( 375 )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.bg.Paint = function( self, w, h )
                    DrawIcon( 0, 30, 365, 490, color_white, ImgurImage( "IidJwhN.png" ) )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.label = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.label:SetSize( 200, 100 )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.label:SetPos( 100, 0 )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.label.Paint = function( self, w, h )
                    SimpleText( "О П И С А Н И Е", "mcrafts.text2", w / 2 - 20, h / 2 - 40 )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Desclabel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Desclabel:SetSize( MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:GetWide( ),
                                                                                             MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:GetTall( ) )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Desclabel:SetPos( MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Desclabel:GetX( ),
                                                                                            MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Desclabel:GetY( ) + 50 )
                MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Desclabel.Paint = function( self, w, h )
                    for _, v in pairs( table.Reverse( StringWrap( "mcrafts.text2", item.description, 320 ) ) ) do
                        SimpleText( v, "mcrafts.text2", w / 2 - 50, h / 2 - (_ * 20) )
                    end
                end

                -- MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel = vgui.Create("DLabel", MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.subs)
                -- //MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel:SetPos(MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.subs:GetWide() / 2, 10)
                -- MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel:SetContentAlignment(5)
                -- MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel:SetFontInternal("mcrafts.text3")
                -- MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel:SetTextColor(mcols.orange)
                -- MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel:SetText(item.name)
                -- MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel.Itemlabel:SetSize(300, 100)

                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:Dock( TOP )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:SetSize( 418, 356 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                end

                local x, y = item.icon:Width( ), item.icon:Height( )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.icon = vgui.Create( "DImage", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.icon:SetSize( x, y )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.icon:SetPos( (MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) - x) / 2,
                                                                                (MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetTall( ) - y) / 2 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.icon:SetMaterial( item.icon )

                MCraftsPanel.ContentsCrafting.CraftPanel.Fade = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.Fade:Dock( BOTTOM )
                MCraftsPanel.ContentsCrafting.CraftPanel.Fade:SetTall( 251 )
                MCraftsPanel.ContentsCrafting.CraftPanel.Fade.Paint = function( self, w, h )
                    DrawIcon( 0, 50, 418, 251, color_white, ImgurImage( "Z4Nr5dU.png" ) )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.SecondFade = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.SecondFade:Dock( TOP )
                MCraftsPanel.ContentsCrafting.CraftPanel.SecondFade:SetTall( 251 )
                MCraftsPanel.ContentsCrafting.CraftPanel.SecondFade.Paint = function( self, w, h )
                    DrawIcon( 0, -50, 418, 251, color_white, ImgurImage( "1awXry2.png" ) )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label = vgui.Create( "DLabel", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label:SetSize( 200, 100 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label:SetPos( MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) / 2.5, 0 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label:SetTextColor( color_white )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label:SetFontInternal( "mcrafts.text2" )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label:SetText( "К Р А Ф Т" )

                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.name = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.name:SetSize( MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ), 50 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.name:SetPos( 0, 50 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.name.Paint = function( self, w, h )
                    SimpleText( item.name, "mcrafts.text3", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) / 2, h / 2, mcols.orange )
                end

                if item.limit and (MCrafts.Limits[item.uid] or 0) <= 0 then
                    local limitedText = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel )
                    limitedText:Dock( FILL )
                    limitedText:DockMargin( 0, 10, 0, 0 )
                    limitedText.Paint = function( self, w, h )
                        draw.RoundedBox( 4, 0, 0, w, h, mcols.button )
                        local texts = StringWrap( "mcrafts.text2",
                                                  "Это лимитированный скин, который выпускался в ограниченном тираже.\nИх можно приобрести у игроков на торговых лавках или в дискорде",
                                                  300 )
                        local count = #texts
                        local th = draw.GetFontHeight( "mcrafts.text2" )
                        local y = h / 2 - th * count / 2
                        local color = HSLToColor( 0, math.abs( math.sin( CurTime( ) ) ), 0.5 )
                        for i = 1, count do
                            draw.SimpleText( texts[i], "mcrafts.text2", w / 2, y + (i - 1) * th, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
                        end
                    end
                    local nameLabel = MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.name
                    nameLabel:SetY( 25 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label:Remove( )
                    return
                end

                local craftproc = ply:GetNetVar( "PlayerOnCraft" )

                local startTime, endTime = 0, 0
                local sub_color = Color( 60, 208, 237 )

                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.percent = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.percent:SetSize( MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ), 50 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.percent:SetPos( 0, 270 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.percent.Paint = function( self, w, h )
                    local text = ply:GetMCraftsChance( ) .. "%"
                    surface.SetFont( "mcrafts.text3" )
                    local tw = surface.GetTextSize( text )
                    local sub = ply:GetNetVar( "GmodRPPlus" )
                    SimpleText( text, "mcrafts.text3", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) / 2 - (sub and (tw / 2) or 0), h / 2, mcols.orange )
                    if sub then
                        SimpleText( " +20%", "mcrafts.text3", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) / 2 + (tw / 2) + 6, h / 2, sub_color )
                    end
                end

                local function ShowProcessButtons( chance, shouldGive )
                    local success = shouldGive or (chance < item.chance + (ply:GetNetVar( "GmodRPPlus" ) and 10 or 0))
                    if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst ) then
                        MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst:Remove( )
                    end
                    if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond ) then
                        MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond:Remove( )
                    end
                    if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton ) then
                        MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:Remove( )
                    end
                    if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton ) then
                        MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton:Remove( )
                    end

                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftPanel )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:Dock( TOP )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:SetTall( 75 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:SetText( "" )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:DrawOutlinedRect( )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                        draw.RoundedBox( 0, 0, 0, (math.Truncate( endTime - CurTime( ) )) > 0 and w - (math.Truncate( endTime - CurTime( ) ) * 27) or 0, h, mcols.orange )
                        surface.SetDrawColor( mcols.orange )
                        -- print((math.Truncate(endTime - CurTime())))
                        surface.DrawOutlinedRect( 0, 0, MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:GetWide( ),
                                                  MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonProcessFirst:GetTall( ), 3 )
                        draw.SimpleText( (math.Truncate( endTime - CurTime( ) )) > 0 and "ОСТАЛОСЬ " .. (math.Truncate( endTime - CurTime( ) )) or success and "УДАЧНО"
                                             or "НЕУДАЧНО", "mcrafts.header", w / 2, h / 2, color_white, 1, 1 )
                    end

                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonprocessSecond = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftPanel )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonprocessSecond:Dock( TOP )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonprocessSecond:SetTall( 75 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonprocessSecond:SetText( "" )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonprocessSecond:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonprocessSecond.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                        draw.SimpleText( "шанс на успех " .. (ply:GetMCraftsChance( ) + (ply:GetNetVar( "GmodRPPlus" ) and 20 or 0)) .. "%", "mcrafts.header", w / 2, h / 2, mcols.orange, 1,
                                         1 )
                    end

                    timer.Simple( 15, function( )
                        if IsValid( MCraftsPanel ) and IsValid( MCraftsPanel.ContentsCrafting ) and IsValid( MCraftsPanel.ContentsCrafting.CraftPanel ) then
                            MCraftsPanel.ContentsCrafting.CraftPanel:Remove( )
                            MCraftsPanel.ContentsCrafting.CraftPanel.DescriptionPanel:Remove( )
                        end
                    end )

                end

                local function ShowBuyButtons( )

                    if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton ) then
                        MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:Remove( )
                    end
                    if IsValid( MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton ) then
                        MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton:Remove( )
                    end

                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftPanel )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst:Dock( TOP )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst:SetTall( 75 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst:SetText( "" )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst:DockMargin( 0, 10, 0, 0 )
                    local sub = ply:GetNetVar( "GmodRPPlus" )
                    -- sub = false
                    local oldCost = item.costs.rub
                    local Mcostsrub = item.costs.rub
                    if sub then
                        Mcostsrub = math.Round( item.costs.rub / 100 * 85 )
                    end
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst.Paint = function( self, w, h )
                        if sub then
                            local text = oldCost
                            local text2 = "за донат "
                            local text3 = "за донат " .. oldCost .. " " .. Mcostsrub .. " ₽"
                            surface.SetFont( "mcrafts.header" )
                            local tw, th = surface.GetTextSize( text )
                            local tw2, th2 = surface.GetTextSize( text2 )
                            local tw3, th3 = surface.GetTextSize( text3 )
                            draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                            draw.SimpleText( "за донат " .. oldCost .. " " .. Mcostsrub .. " ₽", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                            surface.SetDrawColor( Color( 60, 208, 237 ) )
                            surface.DrawLine( tw2 + (w - tw3) / 2, h / 2, tw2 + tw + (w - tw3) / 2, h / 2 )
                        else
                            draw.SimpleText( "за донат " .. Mcostsrub .. " ₽", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                        end
                    end

                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonFirst.DoClick = function( )
                        if ply:IGSFunds( ) < Mcostsrub then
                            chat.AddText( "У вас недостаточно донат валюты" )
                            return
                        end

                        startTime = CurTime( )
                        endTime = CurTime( ) + 15
                        craftwep = item.name
                        print( uid, "start" )

                        net.Start( "mcrafts.startupprocess", true )
                        net.WriteString( item.uid )
                        net.WriteBool( true )
                        net.SendToServer( )

                        net.Receive( "mcrafts.startupchance", function( )
                            local chance = net.ReadUInt( 8 )
                            local shouldGive = net.ReadBool( )

                            ShowProcessButtons( chance, shouldGive )
                        end )

                    end

                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftPanel )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond:Dock( TOP )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond:SetTall( 75 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond:SetText( "" )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                        draw.SimpleText( "добавить 1 топливо удачи", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                    end

                    MCraftsPanel.ContentsCrafting.CraftPanel.PostCraftButtonSecond.DoClick = function( )
                        net.Start( "givechance2" )
                        net.SendToServer( )
                    end
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.chancelabel = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.chancelabel:SetSize( MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ), 50 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.chancelabel:SetPos( 0, 300 )
                MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel.label.chancelabel.Paint = function( self, w, h )
                    local y = h / 2
                    if item.limit then
                        y = h / 3.2
                    end
                    local _, th = SimpleText( "Ш А Н С", "mcrafts.text2", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) / 2, y, color_white )

                    if item.limit then
                        SimpleText( "осталось " .. (MCrafts.Limits[item.uid] or 1) .. " шт", "mcrafts.text", MCraftsPanel.ContentsCrafting.CraftPanel.IconPanel:GetWide( ) / 2, h - y,
                                    color_white )
                    end
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:Dock( TOP )
                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:SetTall( 75 )
                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:SetText( "" )
                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                    draw.SimpleText( !craftproc and "НАЧАТЬ КРАФТ" or "ЧТО-ТО УЖЕ КРАФТИТСЯ", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                end

                if item.recipe and !ply:CanCraftWithoutRecipe( ) and !ply:HasMCraftsRecipe( item.uid ) then
                    MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:SetEnabled( false )
                    MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:SetCursor( "no" )
                    MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton:SetTooltip( "Необходим рецепт" )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.CraftButton.DoClick = function( )
                    if craftproc then
                        return
                    end
                    ShowBuyButtons( )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftPanel )
                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton:Dock( TOP )
                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton:SetTall( 75 )
                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton:SetText( "" )
                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                    draw.SimpleText( ply:GetMCraftsChance( ) < 30 and "повысить шанс на 10% за 59 ₽" or "У вас максимальный шанс", "mcrafts.header", w / 2, h / 2,
                                     mcols.button, 1, 1 )
                end

                MCraftsPanel.ContentsCrafting.CraftPanel.ChanceButton.DoClick = function( )
                    if ply:GetMCraftsChance( ) > 30 then
                        return
                    end
                    net.Start( "mcrafts.startupchances" )
                    net.SendToServer( )
                end
            end

            for k, item in pairs( list or {} ) do
                if item.blocked or item.name == "" then
                    continue
                end

                local btn = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.Scroll )
                btn:Dock( TOP )
                btn:SetTall( 64 )
                btn:DockMargin( 0, 10, 0, 0 )
                btn:SetText( "" )
                btn.selected = false
                btn.Paint = function( self, w, h )
                    local xx = surface.GetTextSize( item.name )

                    draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )

                    if ply:HasMCraftsItem( item.uid ) then
                        DrawIcon( w * .9, 24, 20, 20, color_white, ImgurImage( "A3ZTEVF.png" ) )
                    end
                end

                function btn:DoClick( )
                    if ply:HasMCraftsItem( item.uid ) then
                        return
                    end
                    UnselectList( self )
                    self.selected = true
                    DrawItemWeapon( item )
                end

                local name = item.name
                if item.recipe then
                    name = name .. " (Особое)"
                elseif item.new then
                    name = name .. " (Новинка!)"
                end

                btn.label = vgui.Create( "DLabel", btn )
                btn.label:SetSize( 375, 64 )
                btn.label:SetPos( 20, 0 )
                btn.label:SetTextColor( color_white )
                btn.label:SetFont( "mcrafts.text" )
                btn.label:SetText( name )
                btn.label.Think = function( s )
                    local color = color_white

                    if item.new and !btn.selected then
                        color = color_new
                    end

                    if item.recipe and !btn.selected then
                        color = color_recipe
                    end

                    if item.limit and !btn.selected then
                        color = color_yellow
                    end

                    if s:GetTextColor( ) == color then
                        return
                    end

                    s:SetTextColor( color )
                end

            end
        end

        local categories = {
            {
                icon = ImgurImage( "Py0AhnF.png" ),
                callback = function( )
                    SetContent( MCrafts.GetList( MCRAFTS_TYPES_GUN ) )
                end
            }, {
                icon = ImgurImage( "kBlZv49.png" ),
                callback = function( )
                    local content = MCrafts.GetList( MCRAFTS_TYPES_ACCESSORY )
                    table.Merge( content, MCrafts.GetList( MCRAFTS_TYPES_EFFECT ) )
                    table.Merge( content, MCrafts.GetList( MCRAFTS_TYPES_ZONE ) )
                    table.Merge( content, MCrafts.GetList( MCRAFTS_TYPES_HEAD ) )
                    table.Merge( content, MCrafts.GetList( MCRAFTS_TYPES_AURA ) )
                    table.Merge( content, MCrafts.GetList( MCRAFTS_TYPES_TRAIL ) )

                    SetContent( content )
                end
            }, {
                icon = ImgurImage( "5nBHUlo.png" ),
                callback = function( )
                    SetContent( MCrafts.GetList( MCRAFTS_TYPES_OTHER ) )
                end
            }, {
                icon = ImgurImage( "DIX1sAX.png" ),
                callback = function( )
                    SetContent( MCrafts.GetList( MCRAFTS_TYPES_JOB ) )
                end
            }, {
                icon = ImgurImage( "DngTXRJ.png" ),
                callback = function( )
                    SetContent( MCrafts.GetList( MCRAFTS_TYPES_PET ) )
                end
            }
        }

        MCraftsPanel.ContentsCrafting.CraftsCategoryPanels = vgui.Create( "EditablePanel", MCraftsPanel.ContentsCrafting.CraftsPanel )
        MCraftsPanel.ContentsCrafting.CraftsCategoryPanels:Dock( TOP )
        MCraftsPanel.ContentsCrafting.CraftsCategoryPanels:SetTall( 75 )

        selectedweapon = nil

        local function UnselectCategories( )
            for _, v in pairs( MCraftsPanel.ContentsCrafting.CraftsCategoryPanels:GetChildren( ) ) do
                v.selected = false
            end
        end

        for i = 1, 5 do

            MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button = vgui.Create( "DButton", MCraftsPanel.ContentsCrafting.CraftsCategoryPanels )
            MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button:Dock( LEFT )
            MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button:SetWide( 75 )
            MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button:SetText( "" )
            MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button.selected = false
            MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button.Paint = function( self, w, h )
                draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                DrawIcon( 75 * .34, 75 * .36, 24, 24, color_white, categories[i].icon )
            end

            function MCraftsPanel.ContentsCrafting.CraftsCategoryPanels.Button:DoClick( )
                UnselectCategories( )
                categories[i].callback( )
                self.selected = true
            end
        end
    end

    local function SetUpdateContent( )
        if IsValid( MCraftsPanel.UpdateContents ) then
            MCraftsPanel.UpdateContents:Remove( )
        end

        MCraftsPanel.UpdateContents = vgui.Create( "EditablePanel", MCraftsPanel.ContentPanel )
        MCraftsPanel.UpdateContents:Dock( FILL )

        MCraftsPanel.UpdateContents.CraftsPanel = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents )
        MCraftsPanel.UpdateContents.CraftsPanel:Dock( LEFT )
        MCraftsPanel.UpdateContents.CraftsPanel:SetWide( 375 )

        local function SetContent( list )
            if IsValid( MCraftsPanel.UpdateContents.CategoryFillPanel ) then
                MCraftsPanel.UpdateContents.CategoryFillPanel:Remove( )
            end

            MCraftsPanel.UpdateContents.CategoryFillPanel = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.CraftsPanel )
            MCraftsPanel.UpdateContents.CategoryFillPanel:SetTall( 520 )
            MCraftsPanel.UpdateContents.CategoryFillPanel:Dock( TOP )

            MCraftsPanel.UpdateContents.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.UpdateContents.CategoryFillPanel )
            MCraftsPanel.UpdateContents.Scroll:Dock( FILL )
            MCraftsPanel.UpdateContents.Scroll:DockMargin( 0, 10, 0, 0 )
            MCraftsPanel.UpdateContents.Scroll:GetVBar( ):SetWide( 0 )

            local function UnselectList( panel )
                for k, v in pairs( panel:GetParent( ):GetChildren( ) ) do
                    v.selected = false
                end
            end

            local function DrawItemWeapon( item )
                if IsValid( MCraftsPanel.UpdateContents.UpdatePanel ) then
                    MCraftsPanel.UpdateContents.UpdatePanel:Remove( )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel:Remove( )
                end

                MCraftsPanel.UpdateContents.UpdatePanel = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents )
                MCraftsPanel.UpdateContents.UpdatePanel:Dock( LEFT )
                MCraftsPanel.UpdateContents.UpdatePanel:SetWide( 418 )
                MCraftsPanel.UpdateContents.UpdatePanel:SetTall( 356 )
                MCraftsPanel.UpdateContents.UpdatePanel:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.UpdatePanel )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:Dock( TOP )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:SetSize( 418, 438 )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                end

                local x, y = item.icon:Width( ), item.icon:Height( )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon = vgui.Create( "DImage", MCraftsPanel.UpdateContents.UpdatePanel.IconPanel )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:SetSize( x, y )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:SetPos( (MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:GetWide( ) - x) / 2,
                                                                               (MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:GetTall( ) - y) / 2 )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:SetMaterial( item.icon )

                MCraftsPanel.UpdateContents.UpdatePanel.Fade = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.UpdatePanel.IconPanel )
                MCraftsPanel.UpdateContents.UpdatePanel.Fade:Dock( BOTTOM )
                MCraftsPanel.UpdateContents.UpdatePanel.Fade:SetTall( 251 )
                MCraftsPanel.UpdateContents.UpdatePanel.Fade.Paint = function( self, w, h )
                    DrawIcon( 0, 50, 418, 251, color_white, ImgurImage( "Z4Nr5dU.png" ) )
                end

                MCraftsPanel.UpdateContents.UpdatePanel.SecondFade = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.UpdatePanel.IconPanel )
                MCraftsPanel.UpdateContents.UpdatePanel.SecondFade:Dock( TOP )
                MCraftsPanel.UpdateContents.UpdatePanel.SecondFade:SetTall( 251 )
                MCraftsPanel.UpdateContents.UpdatePanel.SecondFade.Paint = function( self, w, h )
                    DrawIcon( 0, -50, 418, 251, color_white, ImgurImage( "1awXry2.png" ) )
                end

                local selectedupg

                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent = vgui.Create( "DLabel", MCraftsPanel.UpdateContents.UpdatePanel.IconPanel )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetSize( 200, 50 )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetTextColor( mcols.orange )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetFontInternal( "mcrafts.text3" )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetText( ply:GetMCraftsUpgradeProcess( item.uid, selectedupg ) .. " из 100" )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetPos( ((MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:GetWide( ) - 85)
                                                                                      - MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:GetText( ):len( )) / 2, 340 )

                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.UpdatePanel.IconPanel )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:SetSize( MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:GetWide( ), 50 )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:SetPos( 0, 370 )
                MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel.Paint = function( self, w, h )
                    SimpleText( "П Р О Г Р Е С С", "mcrafts.text2", MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:GetWide( ) / 2, h / 2, color_white )
                end

                local startTime, endTime = 0, 0

                local function ShowProcess( )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton = vgui.Create( "DButton", MCraftsPanel.UpdateContents.UpdatePanel )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:Dock( TOP )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:SetTall( 75 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:SetText( "" )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:SetFontInternal( "mcrafts.header" )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:SetTextColor( color_white )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                        draw.RoundedBox( 0, 0, 0, (math.Truncate( endTime - CurTime( ) )) > 0 and w - (math.Truncate( endTime - CurTime( ) ) * 83) or 0, h, mcols.orange )
                        surface.SetDrawColor( mcols.orange )
                        surface.DrawOutlinedRect( 0, 0, MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:GetWide( ), MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:GetTall( ), 3 )
                        MCraftsPanel.UpdateContents.UpdatePanel.CraftProcessButton:SetText( (math.Truncate( endTime - CurTime( ) )) > 0 and "УЛУЧШАЕМ" or "УСПЕХ" )
                    end

                    timer.Simple( 5, function( )
                        if IsValid( MCraftsPanel.UpdateContents.UpdatePanel ) then
                            MCraftsPanel.UpdateContents.UpdatePanel:Remove( )
                            MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel:Remove( )
                        end
                    end )

                end

                local function ShowUpgradeBuybuttons( )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton = vgui.Create( "DButton", MCraftsPanel.UpdateContents.UpdatePanel )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:Dock( TOP )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:SetTall( 75 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:SetText( "За " .. item.upgrades[selectedupg].costs.rub .. "руб." )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:SetFontInternal( "mcrafts.header" )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:SetTextColor( mcols.button )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                    end

                    function MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:DoClick( )
                        if !selectedupg or ply:HasMCraftsUpgrade( item.uid, selectedupg ) then
                            return
                        end
                        if ply:GetNetVar( "PlayerOnUpgrade" ) then
                            return
                        end
                        if ply:IGSFunds( ) < item.upgrades[selectedupg].costs.rub then
                            chat.AddText( "Недостаточно донат валюты" )
                            return
                        end
                        net.Start( "mcrafts.upgradeprocess" )
                        net.WriteString( item.item_ref )
                        net.WriteUInt( selectedupg, 10 )
                        net.WriteBool( true )
                        net.SendToServer( )
                        ShowProcess( )
                        startTime = CurTime( )
                        endTime = CurTime( ) + 5
                        MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:Remove( )
                        MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:Remove( )

                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:SizeTo( 418, 356, 0, 0, 0 )
                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:SetPos( 0, MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:GetY( ) + 70 )
                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetY( MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:GetY( ) + 70 )
                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:SetPos( MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:GetX( ),
                                                                                       MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:GetY( ) + 50 )
                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:SizeTo( 418, 428, 0, 0, 0 )
                    end

                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton = vgui.Create( "DButton", MCraftsPanel.UpdateContents.UpdatePanel )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:Dock( TOP )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:SetTall( 75 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:SetText( "10 улучшений сразу за " .. (item.upgrades[selectedupg].costs.rub * 10) .. "руб." ) // ..item.upgrades[selectedupg].costs.game.."$"
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:SetFontInternal( "mcrafts.header" )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:SetTextColor( mcols.orange )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                    end

                    function MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:DoClick( )
                        if !selectedupg or ply:HasMCraftsUpgrade( item.uid, selectedupg ) then
                            return
                        end
                        if ply:GetNetVar( "PlayerOnUpgrade" ) then
                            return
                        end
                        if ply:IGSFunds( ) < item.upgrades[selectedupg].costs.rub then
                            chat.AddText( "Недостаточно донат валюты" )
                            return
                        end
                        net.Start( "mcrafts.upgradeprocess" )
                        net.WriteString( item.item_ref )
                        net.WriteUInt( selectedupg, 10 )
                        net.WriteBool( false )
                        net.SendToServer( )
                        ShowProcess( )
                        startTime = CurTime( )
                        endTime = CurTime( ) + 5
                        MCraftsPanel.UpdateContents.UpdatePanel.CraftDollarButton:Remove( )
                        MCraftsPanel.UpdateContents.UpdatePanel.CraftRubButton:Remove( )

                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:SizeTo( 418, 356, 0, 0, 0 )
                        -- if IsValid(MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.label) then
                        //	MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.label.chancelabel:SetPos(0, MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:GetY() + 70)
                        //	MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.label.percent:SetY(MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:GetY() + 70)
                        -- end
                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:SetPos( MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:GetX( ),
                                                                                       MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:GetY( ) + 50 )
                        MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:SizeTo( 418, 428, 0, 0, 0 )
                    end
                end

                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton = vgui.Create( "DButton", MCraftsPanel.UpdateContents.UpdatePanel )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:Dock( TOP )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:SetTall( 75 )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:SetText( ply:GetNetVar( "PlayerOnUpgrade" ) and "ИДЕТ УЛУЧШЕНИЕ" or "НАЧАТЬ УЛУЧШЕНИЕ" )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:SetFontInternal( "mcrafts.header" )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:SetTextColor( mcols.button )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                end

                MCraftsPanel.UpdateContents.UpdatePanel.CraftButton.DoClick = function( )
                    if !selectedupg then
                        return
                    end
                    if ply:GetNetVar( "PlayerOnUpgrade" ) then
                        return
                    end
                    if ply:GetMCraftsUpgradeProcess( uid, selectedupg ) >= 100 or ply:GetNetVar( "mcrafts.upgradeprocess" ) then
                        return
                    end
                    MCraftsPanel.UpdateContents.UpdatePanel.IconPanel:SizeTo( 418, 356, 0, 0, 0 )
                    MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:SetPos( 0, MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.chancelabel:GetY( ) - 70 )
                    MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetY( MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:GetY( ) - 70 )
                    MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:SetPos( MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:GetX( ),
                                                                                   MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.icon:GetY( ) - 50 )
                    MCraftsPanel.UpdateContents.UpdatePanel.CraftButton:Remove( )

                    ShowUpgradeBuybuttons( )
                end

                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents )
                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel:Dock( RIGHT )
                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel:SetTall( 536 )
                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel:SetWide( 375 )
                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel:DockMargin( 20, 0, 0, 0 )

                local function SetSecondContent( listUpgrades )

                    if IsValid( MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll ) then
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll:Remove( )
                    end

                    local function Unselectcat( )
                        for k, v in pairs( MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List:GetParent( ):GetChildren( ) ) do
                            v.selected = false
                        end
                    end

                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll:Dock( FILL )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll:SetSize( 536, 375 )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll:GetVBar( ):SetWide( 0 )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll:DockMargin( 0, 10, 0, 0 )

                    for k, v in pairs( listUpgrades || {} ) do
                        -- if item.upgrades[k].name != v.name then continue end
                        -- print(item.upgrades[k].name)
                        -- PrintTable(v)
                        if !item.upgrades[k] then
                            continue
                        end
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List = vgui.Create( "DButton", MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll )
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List:Dock( TOP )
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List:SetTall( 92 )
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List:DockMargin( 0, 10, 0, 0 )
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List:SetText( "" )
                        MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List.Paint = function( self, w, h )
                            draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                            surface.SetDrawColor( ply:HasMCraftsUpgrade( uid, k ) and mcols.green or (v.color or color_white) )
                            surface.DrawLine( w / 2 - 60, h / 2 - 10, w / 2 - 150, h / 2 - 10 )
                            surface.DrawLine( w / 2 + 60, h / 2 - 10, w / 2 + 150, h / 2 - 10 )
                            SimpleText( v.name or "", "mcrafts.text4", w / 2, h / 2 - 10, ply:HasMCraftsUpgrade( uid, k ) and mcols.green or (v.color or color_white) )
                            SimpleText( v.description or "", "mcrafts.text4", w / 2, h / 2 + 20, color_white )
                            if ply:HasMCraftsUpgrade( uid, k ) then
                                surface.DrawOutlinedRect( 0, 0, self:GetWide( ), self:GetTall( ), 3 )
                            end

                            if self.selected then
                                surface.SetDrawColor( mcols.orange )
                                surface.DrawOutlinedRect( 0, 0, self:GetWide( ), self:GetTall( ), 3 )
                            end
                        end
                        function MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Scroll.List:DoClick( )
                            if ply:HasMCraftsUpgrade( uid, k ) then
                                return
                            end
                            selectedupg = k
                            Unselectcat( )
                            self.selected = true
                            PrintTable( item )
                            print( item.item_ref, k, ply:GetMCraftsUpgradeProcess( item.item_ref, k ) )
                            MCraftsPanel.UpdateContents.UpdatePanel.IconPanel.percent:SetText( ply:GetMCraftsUpgradeProcess( item.item_ref, k ) .. " из 100" )
                        end
                    end
                end

                selectedweapon = nil

                local function getUpgradeCategories( category )
                    local result = {}
                    for _, upgrade in ipairs( item.upgrades or {} ) do
                        if upgrade.type == category then
                            result[_] = upgrade
                        end
                    end
                    return result
                end

                local updatecategories = {
                    {
                        icon = ImgurImage( "uXqZlDv.png" ),
                        callback = function( )
                            SetSecondContent( getUpgradeCategories( MCRAFTS_UPGRADETYPES_COMMON ) )
                        end
                    }, {
                        icon = ImgurImage( "7hYOA6p.png" ),
                        callback = function( )
                            SetSecondContent( getUpgradeCategories( MCRAFTS_UPGRADETYPES_RARE ) )
                        end
                    }, {
                        icon = ImgurImage( "tMeCLVm.png" ),
                        callback = function( )
                            SetSecondContent( getUpgradeCategories( MCRAFTS_UPGRADETYPES_OVERRARE ) )
                        end
                    }, {
                        icon = ImgurImage( "pUioBX1.png" ),
                        callback = function( )
                            SetSecondContent( getUpgradeCategories( MCRAFTS_UPGRADETYPES_EPIC ) )
                        end
                    }, {
                        icon = ImgurImage( "PCjSFoX.png" ),
                        callback = function( )
                            SetSecondContent( getUpgradeCategories( MCRAFTS_UPGRADETYPES_LEGENDARY ) )
                        end
                    }
                }

                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel )
                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories:Dock( TOP )
                MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories:SetTall( 75 )

                local function UnselectUpdateCategories( )
                    for _, v in pairs( MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories:GetChildren( ) ) do
                        v.selected = false
                    end
                end

                for i = 1, 5 do

                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories.Button = vgui.Create( "DButton", MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories.Button:Dock( LEFT )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories.Button:SetWide( 75 )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories.Button:SetText( "" )
                    MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories.Button.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.red or mcols.button )
                        DrawIcon( 75 * .34, 75 * .36, 24, 24, self.selected and color_black or color_white, updatecategories[i].icon )
                    end

                    function MCraftsPanel.UpdateContents.UpdatePanel.UpgradesPanel.Categories.Button:DoClick( )
                        UnselectUpdateCategories( )
                        updatecategories[i].callback( )
                        self.selected = true
                    end
                end
            end

            for k, item in pairs( list or {} ) do
                if !ply:HasMCraftsItem( item.uid ) then
                    continue
                end
                MCraftsPanel.UpdateContents.Scroll.list = vgui.Create( "DButton", MCraftsPanel.UpdateContents.Scroll )
                MCraftsPanel.UpdateContents.Scroll.list:Dock( TOP )
                MCraftsPanel.UpdateContents.Scroll.list:SetTall( 64 )
                MCraftsPanel.UpdateContents.Scroll.list:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.UpdateContents.Scroll.list:SetText( "" )
                MCraftsPanel.UpdateContents.Scroll.list.selected = false
                MCraftsPanel.UpdateContents.Scroll.list.Paint = function( self, w, h )
                    local xx = surface.GetTextSize( item.name )

                    draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                end

                function MCraftsPanel.UpdateContents.Scroll.list:DoClick( )
                    UnselectList( self )
                    self.selected = true
                    DrawItemWeapon( item )
                end

                MCraftsPanel.UpdateContents.Scroll.list.label = vgui.Create( "DLabel", MCraftsPanel.UpdateContents.Scroll.list )
                MCraftsPanel.UpdateContents.Scroll.list.label:SetSize( 375, 64 )
                MCraftsPanel.UpdateContents.Scroll.list.label:SetPos( 20, 0 )
                MCraftsPanel.UpdateContents.Scroll.list.label:SetTextColor( color_white )
                MCraftsPanel.UpdateContents.Scroll.list.label:SetFont( "mcrafts.text" )
                MCraftsPanel.UpdateContents.Scroll.list.label:SetText( item.name )

            end
        end

        local function getUpgradableItems( itemType )
            local result = {}
            for _, v in pairs( ply:GetMCraftsInventoryByValue( "type", itemType ) ) do
                if v.blocked then
                    continue
                end
                table.insert( result, v )
            end
            return result
        end

        local categories = {
            {
                icon = ImgurImage( "Oj4KNwE.png" ),
                callback = function( )
                    SetContent( {} )
                end
            }, {
                icon = ImgurImage( "kBlZv49.png" ),
                callback = function( )
                    SetContent( getUpgradableItems( MCRAFTS_TYPES_ACCESSORY ) )
                end
            }, {
                icon = ImgurImage( "Oj4KNwE.png" ), -- "5nBHUlo.png"
                callback = function( )
                    SetContent( {} )
                end // MCRAFTS_TYPES_OTHER
            }, {
                icon = ImgurImage( "Oj4KNwE.png" ), -- "DIX1sAX.png"
                callback = function( )
                    SetContent( {} )
                end -- MCRAFTS_TYPES_JOB
            }, {
                icon = ImgurImage( "Oj4KNwE.png" ), -- "DngTXRJ.png"
                callback = function( )
                    SetContent( {} )
                end -- MCRAFTS_TYPES_PET
            }
        }

        MCraftsPanel.UpdateContents.CraftsCategoryPanels = vgui.Create( "EditablePanel", MCraftsPanel.UpdateContents.CraftsPanel )
        MCraftsPanel.UpdateContents.CraftsCategoryPanels:Dock( TOP )
        MCraftsPanel.UpdateContents.CraftsCategoryPanels:SetTall( 75 )

        selectedweapon = nil

        local function UnselectCategories( )
            for _, v in pairs( MCraftsPanel.UpdateContents.CraftsCategoryPanels:GetChildren( ) ) do
                v.selected = false
            end
        end

        for i = 1, 5 do

            MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button = vgui.Create( "DButton", MCraftsPanel.UpdateContents.CraftsCategoryPanels )
            MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button:Dock( LEFT )
            MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button:SetWide( 75 )
            MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button:SetText( "" )
            MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button.selected = false
            MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button.Paint = function( self, w, h )
                draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                DrawIcon( 75 * .34, 75 * .36, 24, 24, color_white, categories[i].icon )
            end

            function MCraftsPanel.UpdateContents.CraftsCategoryPanels.Button:DoClick( )
                UnselectCategories( )
                categories[i].callback( )
                self.selected = true
            end
        end
    end

    local function UpdatePanels( )
        if IsValid( MCraftsPanel.ContentsCrafting ) then
            MCraftsPanel.ContentsCrafting:Remove( )
        end
        if IsValid( MCraftsPanel.UpdateContents ) then
            MCraftsPanel.UpdateContents:Remove( )
        end
        if IsValid( MCraftsPanel.Inventory.content ) then
            MCraftsPanel.Inventory.content:Remove( )
        end
    end

    local function SetInventoryContent( )
        if IsValid( MCraftsPanel.Inventory.content ) then
            MCraftsPanel.Inventory.content:Remove( )
        end

        local function unselectall( )
            if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel ) then
                MCraftsPanel.Inventory.AccesorySelectingPanel:Remove( )
            end
            if IsValid( MCraftsPanel.Inventory.WeaponrySelectingPanel ) then
                MCraftsPanel.Inventory.WeaponrySelectingPanel:Remove( )
            end
            if IsValid( MCraftsPanel.Inventory.SkinsSelectingPanel ) then
                MCraftsPanel.Inventory.SkinsSelectingPanel:Remove( )
            end
            if IsValid( MCraftsPanel.Inventory.JobsSelectingPanel ) and IsValid( MCraftsPanel.Inventory.JobsSelectingPanel.Description ) then
                MCraftsPanel.Inventory.JobsSelectingPanel.Description:Remove( )
            end
        end

        MCraftsPanel.Inventory.content = vgui.Create( "EditablePanel", MCraftsPanel.ContentPanel )
        MCraftsPanel.Inventory.content:Dock( FILL )

        MCraftsPanel.Inventory.categories = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.content )
        MCraftsPanel.Inventory.categories:Dock( TOP )
        MCraftsPanel.Inventory.categories:SetTall( 64 )

        local function SetAccesoryContent( )
            unselectall( )

            MCraftsPanel.Inventory.AccesorySelectingPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.content )
            MCraftsPanel.Inventory.AccesorySelectingPanel:Dock( FILL )
            MCraftsPanel.Inventory.AccesorySelectingPanel:DockMargin( 0, 20, 0, 0 )

            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.AccesorySelectingPanel )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting:Dock( LEFT )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting:SetWide( 375 )

            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel:Dock( TOP )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel:SetSize( 375, 300 )

            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel =
                vgui.Create( "EditablePanel", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel:Dock( LEFT )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel:SetWide( 375 )

            local function DrawItemWeapon( listItem )
                if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel.item ) then
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item:Remove( )
                end

                MCraftsPanel.Inventory.AccesorySelectingPanel.item = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.AccesorySelectingPanel )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item:Dock( LEFT )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item:SetWide( 418 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.AccesorySelectingPanel.item )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel:Dock( TOP )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel:SetSize( 418, 272 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                end

                local x, y = listItem.icon:Width( ), listItem.icon:Height( )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.icon = vgui.Create( "DImage", MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.icon:SetSize( x, y )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.icon:SetPos( (MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel:GetWide( ) - x) / 2,
                                                                                (MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel:GetTall( ) - y) / 2 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.icon:SetMaterial( listItem.icon )

                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel.name = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel.name:SetSize( MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel:GetWide( ), 50 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel.name:SetPos( 0, 20 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel.name.Paint = function( self, w, h )
                    SimpleText( listItem.name, "mcrafts.text3", MCraftsPanel.Inventory.AccesorySelectingPanel.item.IconPanel:GetWide( ) / 2, h / 2, mcols.orange )
                end
                if !listItem.nogame then
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton = vgui.Create( "DButton", MCraftsPanel.Inventory.AccesorySelectingPanel.item )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton:Dock( TOP )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton:SetTall( 75 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton:SetText( "" )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                        SimpleText( "ИСПОЛЬЗОВАТЬ", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                    end

                    MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton.DoClick = function( )

                        net.Start( "mcrafts.giveprocess" )
                        net.WriteUInt( MCRAFTS_TYPES_ACCESSORY, 8 )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                    end
                end

                local function setRepairButton( )
                    if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton ) then
                        MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton:Remove( )
                    end
                    if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton ) then
                        MCraftsPanel.Inventory.AccesorySelectingPanel.item.usebutton:Remove( )
                    end

                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair = vgui.Create( "DButton", MCraftsPanel.Inventory.AccesorySelectingPanel.item )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair:Dock( TOP )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair:SetTall( 75 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair:SetText( "" )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                        draw.SimpleText( "за донат " .. listItem.costs.rub .. " ₽", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                    end

                    MCraftsPanel.Inventory.AccesorySelectingPanel.Repair.DoClick = function( )
                        if ply:IGSFunds( ) < listItem.costs.repair_rub then
                            chat.AddText( "У вас недостаточно донат валюты" )
                            return
                        end

                        net.Start( "mcrafts.repairprocess" )
                        net.WriteBool( true )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                        unselectall( )

                    end

                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond = vgui.Create( "DButton", MCraftsPanel.Inventory.AccesorySelectingPanel.item )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond:Dock( TOP )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond:SetTall( 75 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond:SetText( "" )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                        draw.SimpleText( "за " .. (listItem.costs.repair_game) .. "$", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                    end

                    MCraftsPanel.Inventory.AccesorySelectingPanel.RepairSecond.DoClick = function( )
                        if ply:GetMoney( ) < listItem.costs.repair_game then
                            chat.AddText( "У вас недостаточно игровой валюты" )
                            return
                        end

                        net.Start( "mcrafts.repairprocess" )
                        net.WriteBool( false )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                        unselectall( )

                    end
                end

                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton = vgui.Create( "DButton", MCraftsPanel.Inventory.AccesorySelectingPanel.item )
                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton:Dock( TOP )
                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton:SetTall( 75 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton:SetText( "" )
                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton:DockMargin( 0, 5, 0, 0 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                    SimpleText( listItem.durability > 0 and "СОСТОЯНИЕ: " .. listItem.durability .. "%" or "ПОЧИНИТЬ", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                end

                MCraftsPanel.Inventory.AccesorySelectingPanel.repairbutton.DoClick = function( )
                    if listItem.durability > 0 then
                        return
                    end

                    setRepairButton( )
                end

            end

            local function SetSelecting( subtype )
                if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll ) then
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll:Remove( )
                end

                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll:Dock( LEFT )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll:SetWide( 375 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll:DockMargin( 0, -20, 0, 0 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll:GetVBar( ):SetWide( 0 )

                local function Unselecta( )
                    for k, v in pairs( MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels:GetParent( ):GetChildren( ) ) do
                        v.selected = false
                    end
                end

                for _, item in pairs( ply:GetMCraftsInventoryByValue( "subtype", subtype ) || {} ) do
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels = vgui.Create( "DButton", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels:Dock( TOP )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels:SetTall( 64 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels:SetText( "" )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels:DockMargin( 0, 0, 0, 10 )
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels.selected = false
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                        SimpleText( item.name, "mcrafts.text", 100, h / 2, color_white )
                    end

                    function MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.Scroll.Panels:DoClick( )
                        if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel.item ) then
                            MCraftsPanel.Inventory.AccesorySelectingPanel.item:Remove( )
                        end
                        DrawItemWeapon( item )
                        Unselecta( )
                        self.selected = true
                    end
                end
            end

            local categories = {
                {
                    icon = ImgurImage( "kBlZv49.png" ),
                    name = "Голова",
                    callback = function( )
                        SetSelecting( MCRAFTS_SUBTYPES_HAT )
                    end
                }, {
                    icon = ImgurImage( "gt3v5DD.png" ),
                    name = "Лицо",
                    callback = function( )
                        SetSelecting( MCRAFTS_SUBTYPES_FACE )
                    end
                }, {
                    icon = ImgurImage( "SUIYiEr.png" ),
                    name = "Тело",
                    callback = function( )
                        SetSelecting( MCRAFTS_SUBTYPES_BODY )
                    end
                }, {
                    icon = ImgurImage( "gMZHrAp.png" ),
                    name = "Ноги",
                    callback = function( )
                        SetSelecting( MCRAFTS_SUBTYPES_BOOT )
                    end
                }
            }

            local function UnselectCategories( )
                for _, v in pairs( MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel:GetChildren( ) ) do
                    v.selected = false
                end
            end

            for i = 1, #categories do
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button =
                    vgui.Create( "DButton", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button:Dock( TOP )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button:SetText( "" )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button:SetTall( 75 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                    DrawIcon( 75 * .34, 75 * .36, 24, 24, color_white, categories[i].icon )
                end
                function MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button:DoClick( )
                    if IsValid( MCraftsPanel.Inventory.AccesorySelectingPanel.item ) then
                        MCraftsPanel.Inventory.AccesorySelectingPanel.item:Remove( )
                    end
                    UnselectCategories( )
                    categories[i].callback( )
                    self.selected = true
                end

                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.label =
                    vgui.Create( "DLabel", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.label:SetSize( 200, 50 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.label:SetPos( 70, 15 )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.label:SetTextColor(
                    MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.selected and mcols.button or color_white )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.label:SetFont( "mcrafts.text" )
                MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.AccesoryPanel.CategoriesPanel.button.label:SetText( categories[i].name )
            end

            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.InventoryPanel = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.InventoryPanel:Dock( TOP )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.InventoryPanel:GetVBar( ):SetWide( 0 )
            MCraftsPanel.Inventory.AccesorySelectingPanel.Selecting.InventoryPanel:DockMargin( 0, 20, 0, 0 )

        end

        local function SetWeaponryContent( )
            unselectall( )

            MCraftsPanel.Inventory.WeaponrySelectingPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.content )
            MCraftsPanel.Inventory.WeaponrySelectingPanel:Dock( FILL )
            MCraftsPanel.Inventory.WeaponrySelectingPanel:DockMargin( 0, 20, 0, 0 )

            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.WeaponrySelectingPanel )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting:Dock( LEFT )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting:SetWide( 375 )

            local function DrawItemWeapon( listItem )
                if IsValid( MCraftsPanel.Inventory.WeaponrySelectingPanel.item ) then
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.item:Remove( )
                end

                MCraftsPanel.Inventory.WeaponrySelectingPanel.item = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.WeaponrySelectingPanel )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item:Dock( LEFT )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item:SetWide( 418 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.WeaponrySelectingPanel.item )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel:Dock( TOP )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel:SetSize( 418, 272 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                end

                local x, y = listItem.icon:Width( ), listItem.icon:Height( )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.icon = vgui.Create( "DImage", MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.icon:SetSize( x, y )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.icon:SetPos( (MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel:GetWide( ) - x) / 2,
                                                                                (MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel:GetTall( ) - y) / 2 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.icon:SetMaterial( listItem.icon )

                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel.name = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel.name:SetSize( MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel:GetWide( ), 50 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel.name:SetPos( 0, 20 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel.name.Paint = function( self, w, h )
                    SimpleText( listItem.name, "mcrafts.text3", MCraftsPanel.Inventory.WeaponrySelectingPanel.item.IconPanel:GetWide( ) / 2, h / 2, mcols.orange )
                end

                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton = vgui.Create( "DButton", MCraftsPanel.Inventory.WeaponrySelectingPanel.item )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton:Dock( TOP )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton:SetTall( 75 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton:SetText( "" )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                    SimpleText( "ИСПОЛЬЗОВАТЬ", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                end

                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton.DoClick = function( )

                    net.Start( "mcrafts.giveprocess" )
                    net.WriteUInt( MCRAFTS_TYPES_GUN, 8 )
                    net.WriteString( listItem.item_ref )
                    net.SendToServer( )
                end

                local function setRepairButton( )
                    if IsValid( MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton ) then
                        MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton:Remove( )
                    end
                    if IsValid( MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton ) then
                        MCraftsPanel.Inventory.WeaponrySelectingPanel.item.usebutton:Remove( )
                    end

                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair = vgui.Create( "DButton", MCraftsPanel.Inventory.WeaponrySelectingPanel.item )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair:Dock( TOP )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair:SetTall( 75 )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair:SetText( "" )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                        draw.SimpleText( "за донат " .. listItem.costs.rub .. " ₽", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                    end

                    MCraftsPanel.Inventory.WeaponrySelectingPanel.Repair.DoClick = function( )
                        if ply:IGSFunds( ) < listItem.costs.repair_rub then
                            chat.AddText( "У вас недостаточно донат валюты" )
                            return
                        end

                        net.Start( "mcrafts.repairprocess" )
                        net.WriteBool( true )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                        unselectall( )

                    end

                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond = vgui.Create( "DButton", MCraftsPanel.Inventory.WeaponrySelectingPanel.item )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond:Dock( TOP )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond:SetTall( 75 )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond:SetText( "" )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                        draw.SimpleText( "за " .. (listItem.costs.repair_game) .. "$", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                    end

                    MCraftsPanel.Inventory.WeaponrySelectingPanel.RepairSecond.DoClick = function( )
                        if ply:GetMoney( ) < listItem.costs.repair_game then
                            chat.AddText( "У вас недостаточно игровой валюты" )
                            return
                        end

                        net.Start( "mcrafts.repairprocess" )
                        net.WriteBool( false )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                        unselectall( )

                    end
                end

                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton = vgui.Create( "DButton", MCraftsPanel.Inventory.WeaponrySelectingPanel.item )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton:Dock( TOP )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton:SetTall( 75 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton:SetText( "" )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton:DockMargin( 0, 5, 0, 0 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                    SimpleText( listItem.durability > 0 and listItem.durability > 0 and "СОСТОЯНИЕ: " .. listItem.durability .. "%" or "ПОЧИНИТЬ" or "ПОЧИНИТЬ",
                                "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                end

                function MCraftsPanel.Inventory.WeaponrySelectingPanel.item.repairbutton:DoClick( )
                    if listItem.durability > 0 then
                        return
                    end

                    setRepairButton( )
                end
            end

            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll:Dock( LEFT )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll:SetWide( 375 )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll:DockMargin( 0, 0, 0, 0 )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll:GetVBar( ):SetWide( 0 )

            local function Unselecta( )
                for k, v in pairs( MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels:GetParent( ):GetChildren( ) ) do
                    v.selected = false
                end
            end

            for _, item in pairs( ply:GetMCraftsInventoryByValue( "type", MCRAFTS_TYPES_GUN ) ) do
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels = vgui.Create( "DButton", MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels:Dock( TOP )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels:SetTall( 64 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels:SetText( "" )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels:DockMargin( 0, 0, 0, 10 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.selected = false
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                end

                function MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels:DoClick( )
                    if IsValid( MCraftsPanel.Inventory.WeaponrySelectingPanel.item ) then
                        MCraftsPanel.Inventory.WeaponrySelectingPanel.item:Remove( )
                    end
                    DrawItemWeapon( item )
                    Unselecta( )
                    self.selected = true
                end

                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.label = vgui.Create( "DLabel", MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.label:SetSize( 200, 50 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.label:SetPos( 20, 10 )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.label:SetTextColor( color_white )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.label:SetFont( "mcrafts.text" )
                MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.Scroll.Panels.label:SetText( item.name )
            end

            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.InventoryPanel = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.InventoryPanel:Dock( TOP )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.InventoryPanel:GetVBar( ):SetWide( 0 )
            MCraftsPanel.Inventory.WeaponrySelectingPanel.Selecting.InventoryPanel:DockMargin( 0, 20, 0, 0 )

        end

        local function SetSkinsContent( )
            unselectall( )

            MCraftsPanel.Inventory.SkinsSelectingPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.content )
            MCraftsPanel.Inventory.SkinsSelectingPanel:Dock( FILL )
            MCraftsPanel.Inventory.SkinsSelectingPanel:DockMargin( 0, 20, 0, 0 )

            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.SkinsSelectingPanel )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting:Dock( LEFT )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting:SetWide( 375 )

            local function DrawItemWeapon( listItem )
                if IsValid( MCraftsPanel.Inventory.SkinsSelectingPanel.item ) then
                    MCraftsPanel.Inventory.SkinsSelectingPanel.item:Remove( )
                end

                MCraftsPanel.Inventory.SkinsSelectingPanel.item = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.SkinsSelectingPanel )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item:Dock( LEFT )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item:SetWide( 418 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.SkinsSelectingPanel.item )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel:Dock( TOP )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel:SetSize( 418, 272 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                end

                local x, y = listItem.icon:Width( ), listItem.icon:Height( )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.icon = vgui.Create( "DImage", MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.icon:SetSize( x, y )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.icon:SetPos( (MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel:GetWide( ) - x) / 2,
                                                                             (MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel:GetTall( ) - y) / 2 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.icon:SetMaterial( listItem.icon )

                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel.name = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel.name:SetSize( MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel:GetWide( ), 50 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel.name:SetPos( 0, 20 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel.name.Paint = function( self, w, h )
                    SimpleText( listItem.name, "mcrafts.text3", MCraftsPanel.Inventory.SkinsSelectingPanel.item.IconPanel:GetWide( ) / 2, h / 2, mcols.orange )
                end

                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton = vgui.Create( "DButton", MCraftsPanel.Inventory.SkinsSelectingPanel.item )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton:Dock( TOP )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton:SetTall( 75 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton:SetText( "" )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                    SimpleText( "ИСПОЛЬЗОВАТЬ", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                end
                MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton.DoClick = function( )

                    net.Start( "mcrafts.giveprocess" )
                    net.WriteUInt( listItem.type, 8 )
                    net.WriteString( listItem.item_ref )
                    net.SendToServer( )
                end

                local function setRepairButton( )
                    if IsValid( MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton ) then
                        MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton:Remove( )
                    end
                    if IsValid( MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton ) then
                        MCraftsPanel.Inventory.SkinsSelectingPanel.item.usebutton:Remove( )
                    end

                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair = vgui.Create( "DButton", MCraftsPanel.Inventory.SkinsSelectingPanel.item )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair:Dock( TOP )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair:SetTall( 75 )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair:SetText( "" )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                        draw.SimpleText( "за донат " .. listItem.costs.rub .. " ₽", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                    end

                    MCraftsPanel.Inventory.SkinsSelectingPanel.Repair.DoClick = function( )
                        if ply:IGSFunds( ) < listItem.costs.repair_rub then
                            chat.AddText( "У вас недостаточно донат валюты" )
                            return
                        end

                        net.Start( "mcrafts.repairprocess" )
                        net.WriteBool( true )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                        unselectall( )

                    end

                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond = vgui.Create( "DButton", MCraftsPanel.Inventory.SkinsSelectingPanel.item )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond:Dock( TOP )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond:SetTall( 75 )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond:SetText( "" )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond:DockMargin( 0, 10, 0, 0 )
                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond.Paint = function( self, w, h )
                        draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                        draw.SimpleText( "за " .. (listItem.costs.repair_game) .. "$", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                    end

                    MCraftsPanel.Inventory.SkinsSelectingPanel.RepairSecond.DoClick = function( )
                        if ply:GetMoney( ) < listItem.costs.repair_game then
                            chat.AddText( "У вас недостаточно игровой валюты" )
                            return
                        end

                        net.Start( "mcrafts.repairprocess" )
                        net.WriteBool( false )
                        net.WriteString( listItem.item_ref )
                        net.SendToServer( )
                        unselectall( )

                    end
                end

                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton = vgui.Create( "DButton", MCraftsPanel.Inventory.SkinsSelectingPanel.item )
                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton:Dock( TOP )
                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton:SetTall( 75 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton:SetText( "" )
                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton:DockMargin( 0, 5, 0, 0 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                    SimpleText( listItem.durability > 0 and "СОСТОЯНИЕ: " .. listItem.durability .. "%" or "ПОЧИНИТЬ", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                end

                MCraftsPanel.Inventory.SkinsSelectingPanel.repairbutton.DoClick = function( )
                    if listItem.durability > 0 then
                        return
                    end

                    setRepairButton( )
                end

            end

            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll:Dock( LEFT )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll:SetWide( 375 )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll:DockMargin( 0, 0, 0, 0 )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll:GetVBar( ):SetWide( 0 )

            local function Unselecta( )
                for k, v in pairs( MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels:GetParent( ):GetChildren( ) ) do
                    v.selected = false
                end
            end

            for _, item in pairs( ply:GetMCraftsInventoryByValue( "type", MCRAFTS_TYPES_PET, MCRAFTS_TYPES_OTHER, true ) || {} ) do
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels = vgui.Create( "DButton", MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels:Dock( TOP )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels:SetTall( 64 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels:SetText( "" )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels:DockMargin( 0, 0, 0, 10 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.selected = false
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                end

                function MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels:DoClick( )
                    if IsValid( MCraftsPanel.Inventory.SkinsSelectingPanel.item ) then
                        MCraftsPanel.Inventory.SkinsSelectingPanel.item:Remove( )
                    end
                    DrawItemWeapon( item )
                    Unselecta( )
                    self.selected = true
                end

                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.label = vgui.Create( "DLabel", MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.label:SetSize( 200, 50 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.label:SetPos( 20, 10 )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.label:SetTextColor( color_white )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.label:SetFont( "mcrafts.text" )
                MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.Scroll.Panels.label:SetText( item.name )
            end

            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.InventoryPanel = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.InventoryPanel:Dock( TOP )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.InventoryPanel:GetVBar( ):SetWide( 0 )
            MCraftsPanel.Inventory.SkinsSelectingPanel.Selecting.InventoryPanel:DockMargin( 0, 20, 0, 0 )

        end

        local function SetJobContent( )
            unselectall( )

            if IsValid( MCraftsPanel.Inventory.JobsSelectingPanel ) then
                MCraftsPanel.Inventory.JobsSelectingPanel:Remove( )
            end

            MCraftsPanel.Inventory.JobsSelectingPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.content )
            MCraftsPanel.Inventory.JobsSelectingPanel:Dock( FILL )
            MCraftsPanel.Inventory.JobsSelectingPanel:DockMargin( 0, 20, 0, 0 )

            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting:Dock( LEFT )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting:SetWide( 375 )

            local function drawdesc( item )
                if IsValid( MCraftsPanel.Inventory.JobsSelectingPanel.Description ) then
                    MCraftsPanel.Inventory.JobsSelectingPanel.Description:Remove( )
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.Description = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description:Dock( LEFT )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description:SetTall( 536 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description:SetWide( 490 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.Inventory.JobsSelectingPanel.Description.bg = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel.Description )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.bg:Dock( LEFT )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.bg:SetWide( 375 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.bg.Paint = function( self, w, h )
                    DrawIcon( 0, 30, 365, 400, color_white, ImgurImage( "IidJwhN.png" ) )
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.Description.label = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel.Description )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.label:SetSize( 200, 100 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.label:SetPos( 100, 0 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.label.Paint = function( self, w, h )
                    SimpleText( "О П И С А Н И Е", "mcrafts.text2", w / 2 - 20, h / 2 - 40 )
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.Description.Desclabel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel.Description )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.Desclabel:SetSize( MCraftsPanel.Inventory.JobsSelectingPanel.Description:GetWide( ),
                                                                                         MCraftsPanel.Inventory.JobsSelectingPanel.Description:GetTall( ) )
                MCraftsPanel.Inventory.JobsSelectingPanel.Description.Desclabel.Paint = function( self, w, h )
                    for _, v in pairs( table.Reverse( StringWrap( "mcrafts.text2", item.description, 300 ) ) ) do
                        SimpleText( v, "mcrafts.text2", w / 2 - 50, h / 1.2 - 50 - (_ * 30) )
                    end
                end
            end

            local function DrawItemWeapon( listItem )
                if IsValid( MCraftsPanel.Inventory.JobsSelectingPanel.item ) then
                    MCraftsPanel.Inventory.JobsSelectingPanel.item:Remove( )
                end
                if IsValid( MCraftsPanel.Inventory.JobsSelectingPanel.Description ) then
                    MCraftsPanel.Inventory.JobsSelectingPanel.Description:Remove( )
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.item = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel )
                MCraftsPanel.Inventory.JobsSelectingPanel.item:Dock( LEFT )
                MCraftsPanel.Inventory.JobsSelectingPanel.item:SetWide( 418 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item:DockMargin( 20, 0, 0, 0 )

                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel.item )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel:Dock( TOP )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel:SetSize( 418, 272 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                end

                local x, y = listItem.icon:Width( ), listItem.icon:Height( )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.icon = vgui.Create( "DImage", MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.icon:SetSize( x, y )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.icon:SetPos( (MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel:GetWide( ) - x) / 2,
                                                                            (MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel:GetTall( ) - y) / 2 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.icon:SetMaterial( listItem.icon )

                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel.name = vgui.Create( "EditablePanel", MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel.name:SetSize( MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel:GetWide( ), 50 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel.name:SetPos( 0, 20 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel.name.Paint = function( self, w, h )
                    SimpleText( listItem.name, "mcrafts.text3", MCraftsPanel.Inventory.JobsSelectingPanel.item.IconPanel:GetWide( ) / 2, h / 2, mcols.orange )
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.item.usebutton = vgui.Create( "DButton", MCraftsPanel.Inventory.JobsSelectingPanel.item )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.usebutton:Dock( TOP )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.usebutton:SetTall( 75 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.usebutton:SetText( "" )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.usebutton:DockMargin( 0, 10, 0, 0 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.usebutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.button.hovered or mcols.button )
                    SimpleText( "ДОСТУП ПОЛУЧЕН", "mcrafts.header", w / 2, h / 2, mcols.orange, 1, 1 )
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.item.repairbutton = vgui.Create( "DButton", MCraftsPanel.Inventory.JobsSelectingPanel.item )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.repairbutton:Dock( TOP )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.repairbutton:SetTall( 75 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.repairbutton:SetText( "" )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.repairbutton:DockMargin( 0, 5, 0, 0 )
                MCraftsPanel.Inventory.JobsSelectingPanel.item.repairbutton.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self:IsHovered( ) and mcols.orange.hovered or mcols.orange )
                    SimpleText( "НАХОДИТСЯ В F4", "mcrafts.header", w / 2, h / 2, mcols.button, 1, 1 )
                end

                drawdesc( listItem )
            end

            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.JobsSelectingPanel.Selecting )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll:Dock( LEFT )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll:SetWide( 375 )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll:DockMargin( 0, 0, 0, 0 )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll:GetVBar( ):SetWide( 0 )

            local function Unselecta( )
                for k, v in pairs( MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels:GetParent( ):GetChildren( ) ) do
                    v.selected = false
                end
            end

            for _, item in pairs( ply:GetMCraftsInventoryByValue( "type", MCRAFTS_TYPES_JOB ) || {} ) do
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels = vgui.Create( "DButton", MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels:Dock( TOP )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels:SetTall( 64 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels:SetText( "" )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels:DockMargin( 0, 0, 0, 10 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.selected = false
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.Paint = function( self, w, h )
                    draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
                end

                function MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels:DoClick( )
                    if IsValid( MCraftsPanel.Inventory.JobsSelectingPanel.item ) then
                        MCraftsPanel.Inventory.JobsSelectingPanel.item:Remove( )
                    end
                    DrawItemWeapon( item )
                    Unselecta( )
                    self.selected = true
                end

                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.label = vgui.Create( "DLabel", MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.label:SetSize( 200, 50 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.label:SetPos( 20, 10 )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.label:SetTextColor( color_white )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.label:SetFont( "mcrafts.text" )
                MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.Scroll.Panels.label:SetText( item.name )
            end

            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.InventoryPanel = vgui.Create( "DScrollPanel", MCraftsPanel.Inventory.JobsSelectingPanel.Selecting )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.InventoryPanel:Dock( TOP )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.InventoryPanel:GetVBar( ):SetWide( 0 )
            MCraftsPanel.Inventory.JobsSelectingPanel.Selecting.InventoryPanel:DockMargin( 0, 20, 0, 0 )

        end

        local subcategories = {
            {
                name = "Аксессуары",
                callback = function( )
                    SetAccesoryContent( )
                end
            }, {
                name = "Оружие",
                callback = function( )
                    SetWeaponryContent( )
                end
            }, {
                name = "Питомцы и остальное",
                callback = function( )
                    SetSkinsContent( )
                end
            }, {
                name = "Личные профессии",
                callback = function( )
                    SetJobContent( )
                end
            }
        }

        local function UnselectSubs( )
            for _, v in pairs( MCraftsPanel.Inventory.categories:GetChildren( ) ) do
                v.selected = false
            end
        end

        for i = 1, #subcategories do
            MCraftsPanel.Inventory.categories.buttons = vgui.Create( "DButton", MCraftsPanel.Inventory.categories )
            MCraftsPanel.Inventory.categories.buttons:Dock( LEFT )
            MCraftsPanel.Inventory.categories.buttons:SetWide( 300 )
            MCraftsPanel.Inventory.categories.buttons:SetText( "" )
            MCraftsPanel.Inventory.categories.buttons.Paint = function( self, w, h )
                draw.RoundedBox( 0, 0, 0, w, h, mcols.button )
                SimpleText( subcategories[i].name, "mcrafts.text", w / 2, h / 2, self.selected and mcols.orange or color_white )
                if self.selected then
                    surface.SetDrawColor( mcols.orange )
                    surface.DrawOutlinedRect( 0, 0, MCraftsPanel.Inventory.categories.buttons:GetWide( ), MCraftsPanel.Inventory.categories.buttons:GetTall( ), 3 )
                end
            end

            function MCraftsPanel.Inventory.categories.buttons:DoClick( )
                UnselectSubs( )
                unselectall( )
                self.selected = true

                subcategories[i].callback( )
            end
        end
    end

    MCraftsPanel.CraftsButton = vgui.Create( "DButton", MCraftsPanel.ButtonLists )
    MCraftsPanel.CraftsButton:Dock( LEFT )
    MCraftsPanel.CraftsButton:SetTall( 75 )
    MCraftsPanel.CraftsButton:SetWide( 400 )
    MCraftsPanel.CraftsButton:SetText( "" )
    MCraftsPanel.CraftsButton.selected = false
    MCraftsPanel.CraftsButton.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
        draw.SimpleText( "Крафтинг", "mcrafts.header", w / 2, h / 2, self.selected and mcols.button or color_white, 1, 1 )
    end
    MCraftsPanel.CraftsButton.DoClick = function( )
        UpdatePanels( )
        clearSelecting( )
        MCraftsPanel.CraftsButton.selected = true
        SetCraftContent( )
    end

    MCraftsPanel.UpgradeButton = vgui.Create( "DButton", MCraftsPanel.ButtonLists )
    MCraftsPanel.UpgradeButton:Dock( LEFT )
    MCraftsPanel.UpgradeButton:SetTall( 75 )
    MCraftsPanel.UpgradeButton:SetWide( 400 )
    MCraftsPanel.UpgradeButton:SetText( "" )
    MCraftsPanel.UpgradeButton.selected = false
    MCraftsPanel.UpgradeButton.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
        draw.SimpleText( "Улучшения", "mcrafts.header", w / 2, h / 2, self.selected and mcols.button or color_white, 1, 1 )
    end
    MCraftsPanel.UpgradeButton.DoClick = function( )
        UpdatePanels( )
        clearSelecting( )
        SetUpdateContent( )
        MCraftsPanel.UpgradeButton.selected = true
    end

    MCraftsPanel.Inventory = vgui.Create( "DButton", MCraftsPanel.ButtonLists )
    MCraftsPanel.Inventory:Dock( LEFT )
    MCraftsPanel.Inventory:SetTall( 75 )
    MCraftsPanel.Inventory:SetWide( 400 )
    MCraftsPanel.Inventory:SetText( "" )
    MCraftsPanel.Inventory.selected = false
    MCraftsPanel.Inventory.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, self.selected and mcols.orange or mcols.button )
        draw.SimpleText( "Инвентарь", "mcrafts.header", w / 2, h / 2, self.selected and mcols.button or mcols.orange, 1, 1 )
    end
    MCraftsPanel.Inventory.DoClick = function( )
        UpdatePanels( )
        clearSelecting( )
        SetInventoryContent( )
        MCraftsPanel.Inventory.selected = true
    end

    MCraftsPanel.ContentPanel = vgui.Create( "EditablePanel", MCraftsPanel )
    MCraftsPanel.ContentPanel:SetTall( 520 )
    MCraftsPanel.ContentPanel:SetWide( 1200 )
    MCraftsPanel.ContentPanel:Center( )
    MCraftsPanel.ContentPanel:SetY( MCraftsPanel.ContentPanel:GetTall( ) / 3 )
    MCraftsPanel.ContentPanel:SetX( MCraftsPanel.ContentPanel:GetX( ) )
    MCraftsPanel.ContentPanel.Paint = function( self, w, h )
        draw.RoundedBox( 0, 0, 0, w, h, mcols.bg )
    end

end

