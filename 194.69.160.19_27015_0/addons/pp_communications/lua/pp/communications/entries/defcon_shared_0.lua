-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/entries/defcon_shared.lua
RDV = RDV or {}
RDV.DEFCON = RDV.DEFCON or {}
RDV.DEFCON.CFG = RDV.DEFCON.CFG or {}
RDV.DEFCON.LIST = RDV.DEFCON.LIST or {}
RDV.DEFCON.LANG = RDV.DEFCON.LANG or {LIST = {}}
RDV.DEFCON.LANG.LIST = RDV.DEFCON.LANG.LIST or {}

local rootDir = "pp/communications/modules/defcon"

local function addFile(fileName, directory)
    local realm = string.lower(string.sub(fileName, 1, 3))
    local path = directory .. fileName

    if realm == "sv_" then
        if SERVER then include(path) end
        return
    end

    if realm == "cl_" then
        if SERVER then AddCSLuaFile(path) else include(path) end
        return
    end

    if SERVER then AddCSLuaFile(path) end
    include(path)
end

local function includeDirectory(directory)
    directory = directory .. "/"
    local files, directories = file.Find(directory .. "*", "LUA")

    for _, fileName in ipairs(files or {}) do
        if string.EndsWith(fileName, ".lua") then addFile(fileName, directory) end
    end

    for _, child in ipairs(directories or {}) do
        includeDirectory(directory .. child)
    end
end

includeDirectory(rootDir)

MsgC(Color(0, 210, 230), "[PP Statuts] ", color_white, "Système chargé (niveau initial : " .. tostring(RDV.DEFCON.GetMaxDefcon and RDV.DEFCON.GetMaxDefcon() or "N/A") .. ").\n")
return true

