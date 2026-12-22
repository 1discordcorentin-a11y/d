-- oink.industries
-- lua source: addons/pp_arsenal/lua/arc9/shared/sh_atts.lua
-- V5: retired definitions cannot return through presets or hot reload.
local retiredAttachments = {
    ["charm_gs_sticker"] = true,
    ["cod2019_357_mag_snakeshot"] = true,
    ["cod2019_ammo_crossbow_hl2"] = true,
    ["cod2019_ammo_crossbow_rock"] = true,
    ["cod2019_ammo_gl_buck"] = true,
    ["cod2019_ammo_gl_rock"] = true,
    ["cod2019_ammo_gl_slug"] = true,
    ["cod2019_ammo_rpg_harpoon"] = true,
    ["cod2019_ammo_rpg_rock"] = true,
    ["cod2019_ammo_sg_col"] = true,
    ["cod2019_ammo_sg_frag"] = true,
    ["cod2019_ammo_sg_frag_x4"] = true,
    ["cod2019_ammo_tracer_col"] = true,
    ["cod2019_ammo_tracer_random"] = true,
    ["cod2019_ammo_ubgl_rock"] = true,
    ["cod2019_ammo_ubgl_buck"] = true,
    ["cod2019_ammo_ubgl_slug"] = true,
    ["cod2019_ammo_ubgl_sg_col"] = true,
    ["cod2019_ammo_ubgl_sg_frag"] = true,
    ["cod2019_ammo_ubgl_sg_frag_x4"] = true,
    ["cod2019_attach_support_gsr_grips"] = true,
    ["cod2019_attach_support_gsr_laser_pstl"] = true,
    ["cod2019_attach_support_gsr_muzzles"] = true,
    ["cod2019_attach_support_gsr_muzzles_alt"] = true,
    ["cod2019_attach_support_gsr_muzzles_pistols"] = true,
    ["cod2019_attach_support_gsr_optics"] = true,
    ["cod2019_attach_support_gsr_optics_pistols"] = true,
    ["cod2019_cosmetic_sticker"] = true,
    ["cod2019_eft_grips"] = true,
    ["cod2019_eft_muzzle"] = true,
    ["cod2019_eft_scopes"] = true,
    ["cod2019_eft_scopes_pistol"] = true,
    ["cod2019_eft_stocks"] = true,
    ["cod2019_eft_tactical"] = true,
    ["cod2019_eft_tactical_pistl"] = true,
    ["sticker_spray"] = true,
}

function ARC9.IsAttachmentRetired(name)
    return retiredAttachments[name] == true
end

ARC9.Attachments = {}
ARC9.Attachments_Index = {}

ARC9.Attachments_Count = 0

ARC9.Attachments_Bits = 16

ARC9.ModelToPrecacheList = {}

local fullreload

local defaulticon = Material("arc9/logo/logo_lowvis.png", "mips smooth")
local maxcamos = GetConVar("arc9_atts_maxcamos")

local function FixVertexLitMaterial(mat) -- from DImage code
	if string.find(mat:GetShader(), "VertexLitGeneric") then
		local t = mat:GetString( "$basetexture" )
		if t then
			local params = {}
			params[ "$basetexture" ] = t
			params[ "$vertexcolor" ] = 1
			params[ "$vertexalpha" ] = 1

			mat = CreateMaterial( mat:GetName() .. "_Icon", "UnlitGeneric", params )
		end
	end

	return mat
end

ARC9.AttachmentPatches = {
    ["doi_optic_"] = {
        RTScopeNew_ShadowScale = 45,
        RTScopeNew_ReticleBlackBox = true
    },
    ["csgo_optic_"] = {
        RTScopeReticleScale = 1.35,
        RTScopeNew_ReticleBlackBox = true
    },
    ["csgo_optic_acog"] = {
        RTScopeReticleScale = 2.25,
    },
    ["gekolt_css_optic_"] = {
        RTScopeNew_ReticleBlackBox = true
    },
    ["scpsl_disruptor_nv"] = {
        RTScopeNew_DisableShader = true,
        RTScopeReticleScale = 3,
        RTScopeNew_FixAngle = Angle(0.8, 0.45, 0),
    },
}

function ARC9.AddAttachmentPatch(tabl)
    table.insert(ARC9.AttachmentPatches, tabl)
end

function ARC9.ApplyAttachmentPatches(attname, atttbl)
	for prefix, stats in pairs(ARC9.AttachmentPatches) do
        if string.StartsWith(attname, prefix) then
			for stat, value in pairs(stats) do
				atttbl[stat] = value
			end
		end
	end

	if ARC9.AttachmentPatches[attname] then
		for stat, value in pairs(ARC9.AttachmentPatches[attname]) do
			atttbl[stat] = value
		end
	end
end

function ARC9.LoadAttachment(atttbl, shortname, id)
    if ARC9.IsAttachmentRetired(shortname) then return end
    if hook.Run("ARC9_LoadAttachment", atttbl, shortname, id) then return end
    if atttbl.Ignore then return end
    shortname = shortname or "default"

    if !id then
        ARC9.Attachments_Count = ARC9.Attachments_Count + 1
    end

    atttbl.ShortName = shortname
    atttbl.ID = id or ARC9.Attachments_Count
    atttbl.Icon = atttbl.Icon or defaulticon

    -- only checking stickers and camos cuz rest of icons are usually normal and use png
    -- parsing all thousands of icons of atts might technically take more time otherwise
    if CLIENT and (atttbl.StickerMaterial or atttbl.CustomCamoTexture) then atttbl.Icon = FixVertexLitMaterial(atttbl.Icon) end

    -- for stat, val in ipairs(atttbl) do
    --     local stat2 = string.Replace(stat, "Override", "")
    --     atttbl[stat2] = val
    -- end

    if atttbl.Model then
        table.insert(ARC9.ModelToPrecacheList, atttbl.Model)
    end

    if atttbl.AdvancedCamoSupport then
        local camotoggles = {}
        local maxcamos = maxcamos:GetInt() + 1

        for i = 1, maxcamos do
            local printtnamee = i == maxcamos and ARC9:GetPhrase("customize.camoslot.none") or string.format( ARC9:GetPhrase("customize.camoslot"), i)
            table.insert(camotoggles, {
				PrintName = printtnamee,
				[(isstring(atttbl.AdvancedCamoSupport) and atttbl.AdvancedCamoSupport or shortname) .. "_camoslot"] = i
            })
        end

        atttbl.ToggleStats = camotoggles
    end

    ARC9.ApplyAttachmentPatches(shortname, atttbl)

    ARC9.Attachments[shortname] = atttbl
    ARC9.Attachments_Revision = (ARC9.Attachments_Revision or 0) + 1
    ARC9.Attachments_Index[atttbl.ID] = shortname

    if !fullreload then -- not full loading means individual att file was updated. thats a dev! recaching gun for him so he dont have to reattach attahment!
        if game.SinglePlayer() then
            if IsValid(Entity(1)) then
                local wep = Entity(1):GetActiveWeapon()

                if IsValid(wep) and wep.ARC9 then
                    timer.Simple(0, function() wep:PostModify(true) end)
                end
            end
        end
    end
end

function ARC9.LoadAtts()
    fullreload = true
    ARC9.Attachments_Count = 0
    local Attachments_BulkCount = 0
    local Attachments_RegularCount = 0
    local Attachments_LuaCount = 0
    ARC9.Attachments = {}
    ARC9.Attachments_Index = {}

    local searchdir = "arc9/common/attachments/"
    local searchdir_bulk = "arc9/common/attachments_bulk/"

    local files = file.Find(searchdir .. "*.lua", "LUA")

    for _, filename in pairs(files) do
        if filename == "default.lua" then continue end
        
        AddCSLuaFile(searchdir .. filename)

        local shortname = string.lower(string.sub(filename, 1, -5))
        if string.match(shortname, "[^%w_]") then
            ErrorNoHalt("ARC9: Refusing to load attachment with invalid name \"" .. tostring(shortname) .. "\"!\n")
            continue
        end

        Attachments_LuaCount = Attachments_LuaCount + 1
        ARC9.Attachments_Count = ARC9.Attachments_Count + 1
        local attid = ARC9.Attachments_Count

        ATT = {}

        include(searchdir .. filename)

        ARC9.LoadAttachment(ATT, shortname, attid)
    end

    Attachments_RegularCount = Attachments_LuaCount

    local bulkfiles = file.Find(searchdir_bulk .. "/*.lua", "LUA")

    for _, filename in pairs(bulkfiles) do
        if filename == "default.lua" then continue end
        local fn = string.Replace(filename, " ", "")

        AddCSLuaFile(searchdir_bulk .. fn)

        Attachments_LuaCount = Attachments_LuaCount + 1
        Attachments_BulkCount = Attachments_BulkCount + 1
        
        include(searchdir_bulk .. fn)
    end

    print("ARC9 Registered " .. tostring(ARC9.Attachments_Count) .. " attachments. (" .. Attachments_LuaCount .. " lua files total, " .. Attachments_BulkCount .. " bulk/" .. Attachments_RegularCount .. " regular)")

    ARC9.Attachments_Bits = math.min(math.ceil(math.log(ARC9.Attachments_Count + 1, 2)), 32)

    if game.SinglePlayer() then
        if IsValid(Entity(1)) then
            local wep = Entity(1):GetActiveWeapon()

            if IsValid(wep) and wep.ARC9 then
                timer.Simple(0, function() wep:PostModify(true) end)
            end
        end
    end

    fullreload = nil
    
    if SERVER and player.GetCount() > 0 then
        net.Start("arc9_svattcount")
        net.WriteUInt(#ARC9.Attachments_Index, 16)
        net.Broadcast()
    end
end

function ARC9.GetAttTable(name)
    local shortname = name
    if isnumber(shortname) then
        shortname = ARC9.Attachments_Index[name]
    end

    if ARC9.IsAttachmentRetired(shortname) then return nil end
    if ARC9.Attachments[shortname] then
        return ARC9.Attachments[shortname]
    else
        return nil
    end
end

local arc9_atts_anarchy = GetConVar("arc9_atts_anarchy")

function ARC9.GetAttsForCats(cats)
    if !istable(cats) then
        cats = {cats}
    end

    local atts = {}

    for i, k in pairs(ARC9.Attachments) do
        if ARC9.IsAttachmentRetired(i) then continue end
        local attcats = k.Category

        if attcats == "*" then
            table.insert(atts, k.ShortName)
            continue
        end

        if !istable(attcats) then
            attcats = {attcats}
        end

        for _, cat in pairs(cats) do
            if arc9_atts_anarchy:GetBool() then
                table.insert(atts, k.ShortName)
                break
            else
                if table.HasValue(attcats, cat) then
                    table.insert(atts, k.ShortName)
                    break
                end
            end
        end
    end

    return atts
end

function ARC9.GetFoldersForAtts(atts)

    local folders = {}
    for i, k in pairs(atts) do
        local atttbl = ARC9.Attachments[k]
        if !atttbl then continue end
        if !atttbl.Folder then
            folders[atttbl.ShortName] = true
        else
            local names = string.Explode("/", atttbl.Folder)
            local cur = folders
            for _, v in ipairs(names) do
                cur[v] = cur[v] or {}
                cur = cur[v]
            end
            cur[atttbl.ShortName] = true
        end
    end

    return folders
end

hook.Add("OnReloaded", "ARC9_ReloadAtts", ARC9.LoadAtts)

if CLIENT then

concommand.Add("arc9_reloadatts", function()
    if !LocalPlayer():IsSuperAdmin() then return end

	ARC9.ATTsHaveBeenReloaded = true
    net.Start("arc9_reloadatts")
    net.SendToServer()
end)

net.Receive("arc9_reloadatts", function(len, ply)
    ARC9.LoadAtts()
end)

elseif SERVER then

net.Receive("arc9_reloadatts", function(len, ply)
    if !ply:IsSuperAdmin() then return end

    ARC9.LoadAtts()

    net.Start("arc9_reloadatts")
    net.Broadcast()

    ARC9.InvalidateAll()
    net.Start("ARC9_InvalidateAll_ToClients")
    net.Broadcast()
end)

end

-- local CT = 0

-- hook.Add("OnReloaded", "ARC9_OnReloaded", function()
--     if CT == CurTime() then return end

--     ARC9.LoadAtts()

--     CT = CurTime()
-- end)

ARC9.LoadAtts()
