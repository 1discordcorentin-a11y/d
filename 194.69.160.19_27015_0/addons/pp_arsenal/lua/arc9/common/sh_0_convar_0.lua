-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/common/sh_0_convar.lua
local conVars = {
    { name = "shot_range", default = "100", replicated = true, min = 1, max = 1000,
        helptext = "Portée maximale des tirs ARC9 en mètres (1 à 1000, 100 par défaut)." },
    { name = "wm_attachments", default = "0", client = true },
    -- Shared customization margin; retained without the removed weapon HUD.
    { name = "hud_deadzonex", default = "0", client = true },
    {
        name = "cruelty_reload",
        default = "0",
        client = true
    },
    {
        name = "cruelty_reload_april_fools",
        default = "0",
        client = true
    },
    {
        name = "allflash",
        default = "0",
        client = true
    },
    {
        name = "lod_distance",
        default = "0.65",
        client = true
    },
    {
        name = "reflex_r",
        default = "255",
        client = true
    },
    {
        name = "reflex_g",
        default = "0",
        client = true
    },
    {
        name = "reflex_b",
        default = "0",
        client = true
    },
    {
        name = "scope_r",
        default = "255",
        client = true
    },
    {
        name = "scope_g",
        default = "0",
        client = true
    },
    {
        name = "scope_b",
        default = "0",
        client = true
    },
    {
        name = "holiday_month",
        default = "0",
        replicated = true
    },
    {
        name = "holiday_day",
        default = "0",
        replicated = true
    },
    {
        name = "hud_color_r",
        default = "255",
        client = true
    },
    {
        name = "hud_color_g",
        default = "123",
        client = true
    },
    {
        name = "hud_color_b",
        default = "0",
        client = true
    },
    {
        --     name = "hud_darkmode",
        name = "hud_lightmode",
        default = "0",
        client = true
    },
    {
        name = "hud_holiday",
        default = "0",
        client = true
    },
    {
        name = "language",
        default = "fr",
        client = true,
    },
    {
        name = "language_id",
        default = -1,
        client = true,
    },
    {
        name = "font_addsize",
        default = "0",
        client = true,
    },
    {
        name = "hud_scale",
        default = "1",
        client = true,
    },
    {
        name = "hud_scalefake", -- FAKE
        default = "1",
        client = true,
    },
    {
        name = "autosave",
        default = "1",
        client = true
    },
    {
        name = "fov",
        default = "0",
        client = true
    },
    {
        name = "controller",
        default = "0",
        client = true
    },
    -- {
        -- name = "controller_rumble",
        -- default = "1",
        -- client = true
    -- },
    {
        name = "controller_glyphset",
        default = "",
        client = true
    },
    {
        name = "mod_bodydamagecancel",
        default = "1",
        replicated = true
    },
    {
        name = "atts_nocustomize",
        default = "0",
        replicated = true
    },
    {
        name = "atts_anarchy",
        default = "0",
        replicated = true
    },
    {
        name = "mod_penetration",
        default = "1",
        replicated = true
    },
    {
        name = "mod_sway",
        default = "1",
        replicated = true
    },
    {
        name = "mod_nearwall",
        default = "1",
        replicated = true
    },
    {
        name = "mod_peek",
        default = "1",
        replicated = true
    },
    {
        name = "never_ready",
        default = "0",
    },
    {
        name = "dev_always_ready",
        default = "0",
    },
    {
        name = "dev_benchgun",
        default = "0",
    },
    {
        name = "dev_greenscreen",
        default = "0",
    },
    {
        name = "dev_benchgun_custom",
        default = "",
    },
    {
        name = "center_bipod",
        default = "1",
        client = true,
    },
    {
        name = "breath_pp",
        default = "1",
        client = true,
    },
    {
        name = "breath_sfx",
        default = "1",
        client = true,
    },
    {
        name = "breath_infinite",
        default = "0",
        replicated = true
    },
    {
        name = "ricochet",
        default = "1",
        replicated = true
    },
    {
        name = "vm_bobstyle",
        default = "0",
        client = true,
    },
    {
        name = "vm_cambob",
        default = "1",
        client = true,
    },
    {
        name = "vm_cambobwalk",
        default = "0",
        client = true,
    },
    {
        name = "vm_cambobintensity",
        default = "0.75",
        client = true,
    },
    {
        name = "vm_addx",
        default = "0",
        client = true,
    },
    {
        name = "vm_addy",
        default = "0",
        client = true,
    },
    {
        name = "vm_addz",
        default = "0",
        client = true,
    },
    {
        name = "cheapscopes",
        default = "1"
    },
    {
        name = "compensate_sens",
        default = "1"
    },
    {
        name = "cust_blur",
        default = "0",
        client = true
    },
    {
        name = "cust_light",
        default = "0",
        client = true
    },
    {
        name = "cust_light_brightness",
        default = "1",
        client = true
    },
    {
        name = "cust_hints",
        default = "1",
        client = true
    },
    {
        name = "cust_exit_reset_sel",
        default = "0",
        client = true
    },
    {
        name = "cust_roll_unlock",
        default = "0",
        client = true
    },
    {
        name = "killfeed_colour",
        default = "1",
        client = true
    },
    {
        name = "autoreload",
        default = "0",
        client = true
    },
    {
        name = "toggleads",
        default = "0",
        client = true,
        userinfo = true
    },
    {
        name = "thirdperson",
        default = "0",
        client = true
    },
    {
        name = "thirdperson_force",
        default = "0",
        replicated = true
    },
    {
        name = "cam_shoulder",
        default = "1",
        client = true
    },
    {
        name = "dev_irons_x",
        default = "0",
        client = true
    },
    {
        name = "dev_irons_y",
        default = "0",
        client = true
    },
    {
        name = "dev_irons_z",
        default = "0",
        client = true
    },
    {
        name = "dev_irons_pitch",
        default = "0",
        client = true
    },
    {
        name = "dev_irons_yaw",
        default = "0",
        client = true
    },
    {
        name = "dev_irons_roll",
        default = "0",
        client = true
    },
    {
        name = "fx_rtblur",
        default = "0",
        client = true
    },
    -- {
    --     name = "fx_adsblur",
    --     default = "1",
    --     client = true
    -- },
    {
        name = "fx_reloadblur",
        default = "0",
        client = true
    },
    {
        name = "fx_animblur",
        default = "0",
        client = true
    },
    {
        name = "realrecoil",
        default = "1",
    },
    {
        name = "manualbolt",
        default = "0",
        client = true,
        userinfo = true
    },
    {
        name = "togglepeek",
        default = "0",
        client = true,
    },
    {
        name = "togglebreath",
        default = "0",
        client = true,
    },
    {
        name = "never_ready",
        default = "0",
        replicated = true
    },
    {
        name = "muzzle_others",
        default = "0",
        client = true
    },
    {
        name = "cust_tips",
        default = "1",
        client = true
    },
    {
        name = "precache_sounds_onfirsttake",
        default = "1",
        replicated = true
    },
    {
        name = "precache_allsounds_onstartup",
        default = "0",
        replicated = true
    },
    {
        name = "precache_attsmodels_onfirsttake",
        default = "0",
        replicated = true
    },
    {
        name = "precache_attsmodels_onstartup",
        default = "0",
        replicated = true
    },
    {
        name = "precache_wepmodels_onfirsttake",
        default = "0",
        replicated = true
    },
    {
        name = "precache_wepmodels_onstartup",
        default = "0",
        replicated = true
    },
    {
        name = "togglepeek_reset",
        default = "0",
        client = true,
    },
    {
        name = "recoilshake",
        default = "1",
    },
    {
        name = "recoilcamshake",
        default = "1",
    },
    {
        name = "equipment_generate_ammo",
        default = "1",
        replicated = true
    },
    {
        name = "mult_sens",
        default = "1",
        client = true
    },
    {
        name = "glyph_family_hud",
        default = "light",
        client = true,
    },
    {
        name = "glyph_family_cust",
        default = "light",
        client = true,
    },
    -- {
        -- name = "glyph_type",
        -- default = "xbox",
        -- client = true,
    -- },
    {
        name = "fx_rtvm",
        default = "0",
        client = true,
    },
    {
        name = "dev_show_affectors",
        default = "0",
    },
    {
        name = "dtap_sights",
        default = "0",
        client = true,
        userinfo = true,
    },
    {
        name = "center_jam",
        default = "1",
        client = true,
    },
    {
        name = "center_firemode",
        default = "1",
        client = true,
    },
    {
        name = "center_firemode_time",
        default = "0.75",
        client = true,
    },
    {
        name = "center_overheat",
        default = "1",
        client = true,
    },
    {
        name = "vm_camstrength",
        default = "1",
        client = true,
    },
    {
        name = "vm_camrollstrength",
        default = "1",
        client = true,
    },
    {
        name = "fx_inspectblur",
        default = "0",
        client = true
    },
    {
        name = "ignore_dx",
        default = "0",
        client = true
    },
    {
        name = "fancy_spawnmenu",
        default = "0",
        client = true
    },
    {
        name = "gradual_sens",
        default = "0",
        client = true
    },
    {
        name = "phystweak",
        default = "1",
    },
    {
        name = "atts_maxcamos",
        default = "3",
    },
    {
        name = "indoorsound",
        default = "1",
        replicated = true
    },
    {
        name = "drawprojectedlights",
        default = "0",
        client = true
    },
    {
        name = "fx_rt_shader",
        default = "0",
        client = true
    },
    {
        name = "fx_rt_alwaysdraw",
        default = "0",
        client = true
    },
    {
        name = "fx_rt_fxaa",
        default = "0",
        client = true
    },
    {
        name = "fx_adsblur_new",
        default = "0",
        client = true
    },
    {
        name = "fx_adsblur_always",
        default = "0",
        client = true
    },
    {
        name = "fx_adsblur_bleeding",
        default = "0",
        client = true
    },
    {
        name = "fx_adsblur_bleeding_amount",
        default = "7",
        client = true
    },
}

ARC9.ConVarData = {}

local prefix = "arc9_"

local torevertlist_cl = {}
local torevertlist_sv = {}

for _, var in pairs(conVars) do
    local convar_name = prefix .. var.name

    if var.client and CLIENT then
        table.insert(torevertlist_cl, convar_name)
        CreateClientConVar(convar_name, var.default, true, var.userinfo)
    else
        local flags = FCVAR_ARCHIVE
        if var.replicated then
            flags = flags + FCVAR_REPLICATED
        end
        if var.userinfo then
            flags = flags + FCVAR_USERINFO
        end
        table.insert(torevertlist_sv, convar_name)
        CreateConVar(convar_name, var.default, flags, var.helptext, var.min, var.max)
    end

    ARC9.ConVarData[convar_name] = var
end

if CLIENT then
    concommand.Add("arc9_settings_reset_client", function()
        for _, var in pairs(torevertlist_cl) do
            RunConsoleCommand(var, GetConVar(var):GetDefault()) -- :Revert() wont work!!!!!!!!! ghhh
        end
    end, nil, "Reset all client ARC9 settings.")
end

concommand.Add("arc9_settings_reset_server", function(ply)
    if SERVER and IsValid(ply) and not ply:IsAdmin() then return end
    for _, var in pairs(torevertlist_sv) do
        GetConVar(var):Revert()
    end
end, nil, "Reset all server ARC9 settings.")

function ARC9.ShouldNetworkConVar(ply, cvar)
    if !ARC9.ConVarData[cvar] then return end
    if game.SinglePlayer() or ply:IsListenServerHost() then return false end

    if ARC9.ConVarData[cvar].client then return false end

    return true
end

if SERVER then
    util.AddNetworkString("ARC9_InvalidateAll_ToClients")
    util.AddNetworkString("arc9_setconvar")
    util.AddNetworkString("arc9_svattcount")

    net.Receive("arc9_setconvar", function(len, ply)
        if !ply:IsAdmin() then return end
        local cvar = net.ReadString()
        if !ARC9.ShouldNetworkConVar(ply, cvar) then return end
        local val = net.ReadString()
        GetConVar(cvar):SetString(val)
        print(ply:GetName() .. " set '" .. cvar .. "' to '" .. val .. "'.")
    end)

else
    net.Receive("ARC9_InvalidateAll_ToClients", function(len, ply)
        ARC9.InvalidateAll()
    end)
end

function ARC9.InvalidateAll()
    for _, ent in ipairs(ents.GetAll()) do
        if IsValid(ent) and ent:IsWeapon() and ent.ARC9 then
            ent:PostModify(true)
        end
    end
end

if CLIENT then

    local debounce = {}
    function ARC9.NetworkConVar(cvar, value)
        if !ARC9.ShouldNetworkConVar(LocalPlayer(), cvar) then return end
        if !LocalPlayer():IsAdmin() then return end
        if (debounce[cvar] or 0) > CurTime() then return end

        net.Start("arc9_setconvar")
            net.WriteString(cvar)
            net.WriteString(value)
        net.SendToServer()
        debounce[cvar] = CurTime() + 0.1
    end

local function menu_arc9_settings(panel)
    local butt = panel:Button("Open settings panel!", "arc9_settings_open")
    butt:SetText("Open ARC9 Settings")
    butt:SetPos(20, 50)
    butt:SetSize(300, 50)
    -- panel:ControlHelp( "\nAccess the ARC9 settings by pressing this button without having to equip a weapon!" )
end

local function menu_client_controller(panel)
    -- panel:AddControl( "header", { description = "Replace key names with controller glyphs." } )
    -- panel:CheckBox("Activate Controller Mode", "arc9_controller")
    -- panel:ControlHelp( "Activate controller-focused features in ARC9.\n- Keys are replaced with their bindnames.\n- JUMP and USE are used as Select and Deselect, respectively." )
    -- panel:ControlHelp( "Activate a controller-friendly mode for ARC9.\n- JUMP, RELOAD and USE can be used to Select, Deselect and\nRandomly Select attachments.\n\nController glyphs can be customized down below!" )
    -- panel:CheckBox("Controller Rumble w/ SInput", "arc9_controller_rumble")
    -- panel:ControlHelp( "Use Fesiug's SInput to interact with ARC9.\nFound at github.com/Fesiug/gmod-sinput" )

    local presetss = panel:ToolPresets( "arc9controller", { arc9_controller_glyphset = "" } )

    local listview = vgui.Create("DListView", panel)
    listview:SetSize( 99, 200 )
    panel:AddItem( listview )
    listview:SetMultiSelect( true )
    listview:AddColumn( ARC9:GetPhrase("spawnmenu.controller.input") )
    listview:AddColumn( ARC9:GetPhrase("spawnmenu.controller.output") )

    local tex_inp = vgui.Create( "DTextEntry", panel )
    local tex_out = vgui.Create( "DTextEntry", panel )
    -- panel:ControlHelp( "Glyph to show." )
    -- panel:ControlHelp( "Double-click to copy into text fields" )
    panel:AddItem( tex_inp )
    -- panel:ControlHelp( "Glyph or keyboard icon to be replaced.\nInputs are case-sensitive!" )
    panel:AddItem( tex_out )
    tex_inp:SetPlaceholderText( ARC9:GetPhrase("spawnmenu.controller.glyphreplace") )
    tex_out:SetPlaceholderText( ARC9:GetPhrase("spawnmenu.controller.glyphappear") )

    local but_add = vgui.Create( "DButton", panel )
    local but_rem = vgui.Create( "DButton", panel )
    local but_upd = vgui.Create( "DButton", panel )
    but_upd:Hide()
    local but_app = vgui.Create( "DButton", panel )
    but_app:Hide()
    panel:AddItem( but_add )
    panel:AddItem( but_rem )
    panel:AddItem( but_upd )
    panel:AddItem( but_app )
    but_add:SetText( ARC9:GetPhrase("spawnmenu.controller.addapply") )
    but_rem:SetText( ARC9:GetPhrase("spawnmenu.controller.remove") )
    but_upd:SetText("Restore From Memory")
    but_app:SetText("Apply")

    function listview:DoDoubleClick( lineID, line )
        tex_inp:SetValue( line:GetColumnText( 1 ) )
        tex_out:SetValue( line:GetColumnText( 2 ) )
    end

    function listview:OnRowRightClick( lineID, line )
        local menu = DermaMenu()
        PP.UI.SetControlIcon(menu:AddOption( "Copy", function() tex_inp:SetValue( line:GetColumnText( 1 ) ) tex_out:SetValue( line:GetColumnText( 2 ) ) end ),"duplicate","icon16/page_copy.png")
        PP.UI.SetControlIcon(menu:AddOption( "Remove", function() listview:RemoveLine( lineID ) but_app:DoClick() end ),"trash","icon16/cross.png")
        menu:Open()
    end

    function but_add:DoClick()
        local inp, out = string.Trim(tex_inp:GetValue()), string.Trim(tex_out:GetValue())
        if inp == "" then return end
        if out == "" then return end
        local worked = false
        for index, line in ipairs( listview:GetLines() ) do
            if line:GetColumnText( 1 ) == inp then
                line:SetColumnText( 2, out )
                worked = true
                break
            end
        end
        if !worked then
            listview:AddLine( inp, out )
        end
        but_app:DoClick()
    end

    function but_rem:DoClick()
        for i, v in pairs(listview:GetSelected()) do
            listview:RemoveLine( v:GetID() )
        end
        but_app:DoClick()
    end

    function but_upd:DoClick()
        listview:Clear()

        local config = GetConVar("arc9_controller_glyphset"):GetString()
        config = string.Split( config, "\\n" )
        for i, v in ipairs(config) do
            local swig = string.Split( v, "\\t" )
            if swig[1] == "" then continue end
            listview:AddLine( swig[1], swig[2] )
        end
    end

    function but_app:DoClick()
        local toapply = ""
        local order = 1
        for k, line in pairs( listview:GetLines() ) do
            if order != 1 then toapply = toapply .. "\\n" end
            toapply = toapply .. line:GetValue( 1 ) .. "\\t" .. line:GetValue( 2 )
            order = order + 1
        end
        RunConsoleCommand("arc9_controller_glyphset", toapply)
    end


    local matselect_filter = vgui.Create( "DComboBox", panel )
    panel:AddItem( matselect_filter )
    matselect_filter:AddChoice( ARC9:GetPhrase("spawnmenu.controller.displayall"), "" )
    matselect_filter:AddChoice( "\"Shared\"", "shared_" )
    matselect_filter:AddChoice( "PlayStation", "ps" )
    matselect_filter:AddChoice( "Xbox", "xbox" )
    matselect_filter:AddChoice( "Steam Controller", "sc_" )
    matselect_filter:AddChoice( "Steam Deck", "sd_" )
    matselect_filter:AddChoice( "Nintendo Switch", "switchpro_" )

    -- matselect_filter:AddChoice( "Refresh", "" )
    -- matselect_filter:AddChoice( "! Mouse !", "mouse" )
    -- matselect_filter:AddChoice( "Amazon Luna", "AmazonLuna/" )
    -- matselect_filter:AddChoice( "Ouya", "Ouya/" )
    -- matselect_filter:AddChoice( "PlayStation 3", "PS3/" )
    -- matselect_filter:AddChoice( "PlayStation 4", "PS4/" )
    -- matselect_filter:AddChoice( "PlayStation 5", "PS5/" )
    -- matselect_filter:AddChoice( "PlayStation Vita", "PSVita/" )
    -- matselect_filter:AddChoice( "Google Stadia", "GoogleStadia/" )
    -- matselect_filter:AddChoice( "Steam Controller", "Steam/" )
    -- matselect_filter:AddChoice( "Steam Deck", "SteamDeck/" )
    -- matselect_filter:AddChoice( "Nintendo Switch", "Switch/" )
    -- matselect_filter:AddChoice( "Nintendo Wii U", "WiiU/" )
    -- matselect_filter:AddChoice( "Xbox 360", "Xbox360/" )
    -- matselect_filter:AddChoice( "Xbox One", "XboxOne/" )
    -- matselect_filter:AddChoice( "Xbox Series X|S", "XboxSeries/" )
    matselect_filter:SetValue( ARC9:GetPhrase("spawnmenu.controller.filter") )

    local matselect = ""
    local function GenerateMatSelect()
        matselect = vgui.Create( "MatSelect", panel )
        Derma_Hook( matselect.List, "Paint", "Paint", "Panel" )
            function matselect:AddMaterial( label, value )
                local Mat = vgui.Create( "DImageButton", self )
                Mat:SetOnViewMaterial( value, "models/wireframe" )
                Mat.AutoSize = false
                Mat.Value = value
                Mat:SetSize( self.ItemWidth, self.ItemHeight )
                Mat:SetTooltip( label )

                -- Run a console command when the Icon is clicked
                Mat.DoClick = function( button )
                    self.OutputPanel:SetValue( label )
                end

                -- Add the Icon us
                self.List:AddItem( Mat )
                table.insert( self.Controls, Mat )

                self:InvalidateLayout()

            end
        panel:AddItem( matselect )

        for k, v in SortedPairs( ARC9.CTRL_Exists ) do
            local sel, seldata = matselect_filter:GetSelected()
            if string.find( k, seldata or "" ) then
                matselect:AddMaterial( k, "arc9/" .. ARC9.GlyphFamilyHUD() .. k .. ".png" )
            end
        end

        matselect:SetAutoHeight( true )
        matselect:SetItemWidth( 0.1875 * 0.66 )
        matselect:SetItemHeight( 0.1875 * 0.66 )

        matselect.InputPanel = tex_inp
        matselect.OutputPanel = tex_out
    end
    GenerateMatSelect()
    but_upd:DoClick()

    function matselect_filter:OnSelect()
        matselect:Remove()
        GenerateMatSelect()
    end

    presetss.OnSelect = function( self, index, value, data )
        if !data then return end
        for k, v in pairs( data ) do
            RunConsoleCommand( k, v )
        end

        timer.Simple(0.1, function()
            but_upd:DoClick()
        end)
	end
end

local clientmenus_ti = {
    {
        text = "ARC9 Settings", func = menu_arc9_settings
    },
    -- {
    --     text = "Client", func = menu_client_ti
    -- },
    -- {
    --     text = "Client - Customization", func = menu_client_customization
    -- },
    -- {
        -- text = "Controller Mode", func = menu_client_controller
    -- },
    -- {
    --     text = "Client - Crosshair", func = menu_client_crosshair
    -- },
    -- {
    --     text = "Client - Optics", func = menu_client_optics
    -- },
    -- {
    --     text = "Server", func = menu_server_ti
    -- },
    -- {
    --     text = "Server - Attachments", func = menu_server_attachments
    -- },
    -- {
    --     text = "Server - Ballistics", func = menu_server_ballistics
    -- },
}

hook.Add("PopulateToolMenu", "ARC9_MenuOptions", function()
    for smenu, data in pairs(clientmenus_ti) do
        spawnmenu.AddToolMenuOption("Options", "ARC9", "ARC9_" .. tostring(smenu), data.text, "", "", data.func)
    end
end)

local function opencontroller()
    local frame = vgui.Create( "DFrame" )
    frame:SetPos( 10, 30 )
    frame:SetSize( 0.2 * ScrW(), ScrH() * 0.9 )
    frame:SetTitle( ARC9:GetPhrase("spawnmenu.settings") )
    frame:MakePopup()
    frame:Center()

    local scroller = vgui.Create( "DScrollPanel", frame )
    scroller:Dock( FILL )

    local cpanle = vgui.Create( "ControlPanel", scroller )
    cpanle:SetName( ARC9:GetPhrase("settings.gameplay.controllerglyphs.title") )
    cpanle:Dock( FILL )
    menu_client_controller(cpanle)
end

concommand.Add("arc9_settings_controller", opencontroller)

end

