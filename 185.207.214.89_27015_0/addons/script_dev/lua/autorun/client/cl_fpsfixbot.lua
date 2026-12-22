-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/cl_fpsfixbot.lua

--RunConsoleCommand( "r_dynamic", 0 ) -- svet rermove
-- RunConsoleCommand("net_graph", 0)
--RunConsoleCommand("sfxd") -- gm_lib
--RunConsoleCommand("mat_antialias", 0)
--RunConsoleCommand("net_maxfilesize", 64)
--RunConsoleCommand( "cl_smooth", 0 )
--RunConsoleCommand('cl_wpn_sway_interp', 0)
hook.Add('InitPostEntity', 'azd',function()
	LocalPlayer():ConCommand('cl_drawmonitors 0; cl_tree_sway_dir .5 .5;')
    hook.Remove("StartChat", "StartChatIndicator")
    hook.Remove("FinishChat", "EndChatIndicator")
end)

hook.Add( "ChatText", "hideshit", function( index, name, text, typ )
    if ( typ == "joinleave" or typ == "namechange" ) then return true end
end )

local opt = {
	["gmod_mcore_test"] = {"1"},
--	["datacachesize"] = {"512"},
	["r_fastzreject"] = {"-1"},
	["cl_ejectbrass"] = {"1"},
	["cl_wpn_sway_interp"] = {"0"},
	["in_usekeyboardsampletime"] = {"0"},
	["rope_wind_dist"] = {"0"},
	["mat_disable_fancy_blending"] = {"0"},
	["r_decals"] = {"70"},
	["rope_shake"] = {"0"},
	["r_dynamic"] = {"1"},
	["cl_smooth"] = {"0"},
	["studio_queue_mode"] = {"1"},
	["cl_show_splashes"] = {"0"},
	["r_shadows"] = {"0"},
	["cl_phys_props_enable"] = {"0"},
	["mat_disable_bloom"] = {"1"},
	["props_break_max_pieces"] = {"0"},
	["violence_agibs"] = {"0"},
	["violence_hgibs"] = {"0"},
	["r_WaterDrawReflection"] = {"0"},
	["r_threaded_particles"] = {"1"},
	["r_queued_ropes"] = {"1"},
	["joystick"] = {"0"},
	["violence_ablood"] = {"1"},
	["violence_hblood"] = {"1"},
	["r_cheapwaterstart"] = {"1"},
	["r_cheapwaterend"] = {"1"},
	["r_WaterDrawRefraction"] = {"0"},
	["mat_wateroverlaysize"] = {"4"},
	["r_lod"] = {"-1"},
	["cl_threaded_bone_setup"] = {"1"},
	["rope_smooth"] = {"0"},
	["cl_detaildist"] = {"400"},
	["r_3dsky"] = {"0"},
	["mat_hdr_enabled"] = {"0"},
	["mat_disable_lightwarp"] = {"1"},
	["r_drawmodeldecals"] = {"1"},
	["mat_queue_mode"] = {"2"},
	-- ["voice_recordtofile"] = {"0"},
	["cl_detail_avoid_radius"] = {"30"},
	["net_compressvoice"] = {"1"},
	["r_maxmodeldecal"] = {"50"},
	["r_eyemove"] = {"0"},
	["r_drawflecks"] = {"0"},
	["demo_avellimit"] = {"0"},
}

concommand.Add('FPS_BOOST',function()
	for k, v in pairs(opt) do
		RunConsoleCommand(k, k == 'r_shadows' and (GetConVar('gmodrp_shadows'):GetBool() and '1' or '0') or v[1])
    end
end)

concommand.Add("fustbuy", function(pl, _, args)
    local item_uid = args[1]
    if not item_uid then pl:ChatPrint("Не указан UID") return end

    local ITEM = IGS.GetItemByUID(item_uid)

    local price_int = ITEM.price

    local price_str = PL_MONEY(price_int)

    Derma_Query(
    "Хочешь купить " .. ITEM:Name() .. " за " .. price_str .. "?",
    "Подтверждение:",
    "Да", function() IGS.Purchase(item_uid, function(_err, _inv_id)
        if _err then
            pl:ChatPrint("Ошибка покупки: " .. _err)
        elseif _inv_id then
            pl:ChatPrint("Купили. Активируем! Если не активируется, то напиши /donate и активируй с инвентаря")
            IGS.Activate(_inv_id, function() pl:ChatPrint("Все, активировали") end)
        else
            pl:ChatPrint("Куплено и активировано!") -- инвентарь отключен в настройках. Ошибки нет, но и inv_id отсутствует
        end
    end) end,
    "Нет", function() pl:ChatPrint("Надеюсь, что ты купишь это в следующий раз :(") end
    )
end)

