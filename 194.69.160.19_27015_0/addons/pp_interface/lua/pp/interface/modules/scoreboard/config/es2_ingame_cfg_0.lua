-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/scoreboard/config/es2_ingame_cfg.lua
local presentation = PPGM.Library.Presentation
local cfg = escore2.config
local default_columns = {}

local function AddColumn(default_value)
    table.insert(default_columns, default_value)
end

local columns = {}
local forbid_columns = {
    ["col_buttons"] = true,
}
for _,tbl in ipairs(table.GetKeys(escore2.columns.list)) do
    if not forbid_columns[tbl] then
        table.insert(columns, tbl)
    end
end

AddColumn("col_nickname")
local default_sort = "col_nickname"

if DarkRP ~= nil then
    AddColumn("col_job")
    AddColumn("col_rank")
    AddColumn("col_darkrpmoney")
    AddColumn("col_frags")
    AddColumn("col_deaths")

    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")

    default_sort = "col_job"
elseif presentation:IsTTT() then
    AddColumn("col_job")
    AddColumn("col_rank")
    AddColumn("col_ttt_karma")
    AddColumn("col_frags")
    AddColumn("col_deaths")

    AddColumn("col_none")
    AddColumn("col_none")
    AddColumn("col_none")

    default_sort = "col_job"

else
    AddColumn("col_pp_branch")
    AddColumn("col_pp_grade")
    AddColumn("col_pp_specialization")
    AddColumn("col_rank")
    AddColumn("col_frags")
    AddColumn("col_deaths")

    AddColumn("col_none")
    AddColumn("col_none")

    default_sort = "col_pp_branch"
end

escore2.column_count = #default_columns

local client_settings = presentation:InitSettings("escore2", "client")

local cl_tab = client_settings:AddTab("general")
cl_tab:SetNameTranslateKey("s_tab_general")
cl_tab:SetPosition(1)

cl_tab:AddVar("timeformat", "choicelist")
:SetNameTranslateKey("s_timeformat_name")
:SetValues({"s_24h_format", "s_12h_format"})
:SetValue({"s_24h_format"})
:SetSelectableCount(1)
:SetTranslateValues(true)
:SetSearchEnabled(false)
:SetPosition(1)

cl_tab:AddVar("default_sort_direction", "choicelist")
:SetNameTranslateKey("s_sort_direction_name")
:SetValues({"sort_ascending", "sort_descending"})
:SetValue({"sort_descending"})
:SetSelectableCount(1)
:SetTranslateValues(true)
:SetSearchEnabled(false)
:SetPosition(2)

cl_tab:AddVar("rounding", "numslider")
:SetNameTranslateKey("s_rounding_name")
:SetValue(cfg.rounding)
:SetMin(0)
:SetMax(16)
:SetDecimals(0)
:SetStep(2)
:SetPosition(4)

cl_tab:AddVar("size_w", "numslider")
:SetNameTranslateKey("s_sizew_name")
:SetValue(cfg.size_width)
:SetMin(0.5)
:SetMax(1)
:SetDecimals(2)
:SetPosition(5)

cl_tab:AddVar("interval", "float")
:SetNameTranslateKey("s_interval_name")
:SetValue(cfg.interval)
:SetMin(0)
:SetMax(100)
:SetPosition(6)

cl_tab:AddVar("enable_effect", "bool")
:SetNameTranslateKey("s_effect_name")
:SetValue(cfg.enable_effect)
:SetPosition(7)

cl_tab:AddVar("multi_open", "bool")
:SetNameTranslateKey("s_multiopen_name")
:SetDescTranslateKey("s_multiopen_desc")
:SetValue(cfg.multiopen)
:SetPosition(8)

cl_tab:AddVar("mouse_interaction", "bool")
:SetNameTranslateKey("s_mouseinteraction_name")
:SetDescTranslateKey("s_mouseinteraction_desc")
:SetValue(cfg.mouse_interaction)
:SetPosition(9)

cl_tab:AddVar("merge_jobs", "bool")
:SetNameTranslateKey("s_merge_jobs_name")
:SetDescTranslateKey("s_merge_jobs_desc")
:SetValue(cfg.merge_jobs)
:SetPosition(10)

cl_tab:AddVar("toggle_mode", "bool")
:SetNameTranslateKey("s_togglemode_name")
:SetDescTranslateKey("s_togglemode_desc")
:SetValue(cfg.toggle_mode)
:SetPosition(11)

cl_tab:AddVar("animate", "bool")
:SetNameTranslateKey("s_animate_name")
:SetValue(cfg.animate)
:SetPosition(12)

cl_tab:AddVar("blur", "bool")
:SetNameTranslateKey("s_draw_blur_name")
:SetValue(cfg.blur)
:SetPosition(13)

local all_columns = table.Copy(columns)
table.RemoveByValue(all_columns, "col_none")
cl_tab:AddVar("default_sort", "choicelist")
:SetNameTranslateKey("s_default_sort_name")
:SetValues(all_columns)
:SetValue({default_sort})
:SetSelectableCount(1)
:SetTranslateValues(true)
:SetSearchEnabled(false)
:SetPosition(3)

client_settings:End()

local server_settings = presentation:InitSettings("escore2", "server")

local sv_tab = server_settings:AddTab("general")
sv_tab:SetNameTranslateKey("s_tab_general")
sv_tab:SetPosition(1)

sv_tab:AddVar("logo_url", "str")
:SetNameTranslateKey("s_logo_url_name")
:SetHintTranslateKey("s_logo_url_hint")
:SetValue(cfg.default_logo_url)
:SetMinimumCharCount(1)
:SetMaximumCharCount(1024)
:SetPosition(1)
:SetShared(true)

sv_tab:AddVar("logo_w", "float")
:SetNameTranslateKey("s_logo_w_name")
:SetValue(cfg.logo_w)
:SetPosition(2)
:SetShared(true)

sv_tab:AddVar("logo_h", "float")
:SetNameTranslateKey("s_logo_h_name")
:SetValue(cfg.logo_h)
:SetPosition(3)
:SetShared(true)

sv_tab:AddVar("subtitle", "str")
:SetNameTranslateKey("s_subtitle_name")
:SetValue(cfg.default_subtitle)
:SetMinimumCharCount(1)
:SetMaximumCharCount(255)
:SetHintTranslateKey("s_subtitle_hint")
:SetShared(true)

local allowed_mods = {
    ["fadmin"] = true,
    ["ulx"] = true,
    ["sam"] = true,
    ["sadmin"] = true,
    ["lyn"] = true,
}
local admin_mod = isstring(cfg.admin_mod) and string.lower(cfg.admin_mod) or ""
if not allowed_mods[admin_mod] then
    ErrorNoHalt("[EScore2] Système d'administration non pris en charge (" .. tostring(admin_mod) .. ") ; utilisation de SAM.\n")
	admin_mod = "sam"
end
sv_tab:AddVar("admin_mod", "choicelist")
:SetNameTranslateKey("s_admin_mod_name")
:SetDescTranslateKey("s_admin_mod_desc")
:SetValues(table.GetKeys(allowed_mods))
:SetValue({admin_mod})
:SetSelectableCount(1)
:SetSearchEnabled(false)
:SetShared(true)

local allowed_effects = {
    ["snow"] = true,
    ["dots"] = true,
    ["none"] = true,
}
local effect = isstring(cfg.effect) and string.lower(cfg.effect) or ""
if not allowed_effects[effect] then
    ErrorNoHalt("[EScore2] Effet de fond non pris en charge (" .. tostring(effect) .. ") ; utilisation de l'effet points.\n")
	effect = "dots"
end
sv_tab:AddVar("effect", "choicelist")
:SetNameTranslateKey("s_effect_name")
:SetTranslateValues(true)
:SetValues(table.GetKeys(allowed_effects))
:SetValue({effect})
:SetSelectableCount(1)
:SetSearchEnabled(false)
:SetShared(true)

sv_tab = server_settings:AddTab("ranks")
sv_tab:SetNameTranslateKey("s_tab_ranks")
sv_tab:SetPosition(2)

sv_tab:AddVar("rank_form", "form")
:SetNameTranslateKey("s_rank_name")
:SetDescTranslateKey("s_rank_desc")
:SetHintTranslateKey("s_rank_hint")
:SetShared(true)
:SetValue({
    ["superadmin"] = {
        ["rank_draw"] = true,
        ["rank_name"] = "superadmin",
        ["rank_color1"] = Color(220,27,255),
        ["rank_color2"] = Color(255,0,150),
        ["rank_glow"] = true,
        ["rank_admin_cmds"] = true,
    },
    ["user"] = {
        ["rank_draw"] = false,
        ["rank_name"] = "user",
        ["rank_color1"] = Color(255,255,255),
        ["rank_color2"] = Color(255,255,255),
        ["rank_glow"] = false,
        ["rank_admin_cmds"] = false,
    },
})
:SetFormFields({
    {
        ["uid"] = "rank_draw",
        ["type"] = "bool",
        ["name_tr"] = "form_rank_draw",
        ["value"] = true,
        ["form_display"] = true,
    },
    {
        ["uid"] = "rank_name",
        ["type"] = "str",
        ["name_tr"] = "form_rank_name",
        ["MinimumCharCount"] = 1,
        ["MaximumCharCount"] = 255,
        ["value"] = "change_me",
        ["form_display"] = true,
    },
    {
        ["uid"] = "rank_color1",
        ["type"] = "clr",
        ["name_tr"] = "form_rank_color1",
        ["value"] = Color(255,255,255),
    },
    {
        ["uid"] = "rank_color2",
        ["type"] = "clr",
        ["name_tr"] = "form_rank_color2",
        ["value"] = Color(255,255,255),
    },
    {
        ["uid"] = "rank_glow",
        ["type"] = "bool",
        ["name_tr"] = "form_rank_glow",
        ["value"] = false,
    },
    {
        ["uid"] = "rank_admin_cmds",
        ["type"] = "bool",
        ["name_tr"] = "form_rank_admin_cmds",
        ["value"] = false,
    },
})

sv_tab = server_settings:AddTab("columns")
sv_tab:SetNameTranslateKey("s_tab_columns")
sv_tab:SetPosition(3)

local col_copy = table.Copy(columns)
table.insert(col_copy, "col_none")
for col_num, default_value in ipairs(default_columns) do
    sv_tab:AddVar("col"..col_num, "choicelist")
        :SetName("№"..col_num)
        :SetDescTranslateKey("s_columns_desc")
        :SetValues(col_copy)
        :SetValue({default_value})
        :SetSelectableCount(1)
        :SetTranslateValues(true)
        :SetSearchEnabled(false)
        :SetShared(true)
        :SetPosition(col_num)
end

server_settings:End()

