-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/sh_helpers.lua
local PF=PPGM.TargetClassification
local function StartsWith(str, prefix)
    str = tostring(str or "")
    prefix = tostring(prefix or "")
    if string.StartWith then return string.StartWith(str, prefix) end
    return string.sub(str, 1, #prefix) == prefix
end

local function SafeCall(fn, ...)
    if not isfunction(fn) then return nil end
    local ok, ret = pcall(fn, ...)
    if not ok then return nil end
    return ret
end

local function SafeTrim(str)
    str = tostring(str or "")
    if string.Trim then return string.Trim(str) end
    return string.match(str, "^%s*(.-)%s*$") or str
end

local function SanitizeWaypointName(str)
    str = SafeTrim(str)
    str = string.gsub(str, "[\r\n\t]", " ")
    str = string.gsub(str, "%s+", " ")
    if str == "" then str = "Balise" end
    if utf8 and utf8.len and utf8.sub then
        local len = utf8.len(str)
        if len and len > 40 then str = utf8.sub(str, 1, 40) end
    elseif #str > 80 then
        str = string.sub(str, 1, 80)
    end
    return str
end

return {PF=PF,StartsWith=StartsWith,SafeCall=SafeCall,SafeTrim=SafeTrim,SanitizeWaypointName=SanitizeWaypointName,GetCharacterInfo=PF.GetCharacterInfo}

