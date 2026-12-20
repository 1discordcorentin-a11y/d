-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/advanced_weapon_license/shared/sh_function.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

-- Like the string.explode but with a different table structure 
function AWLicense.Split(str, separator)
    local result = {}
    local tbl = string.Explode(separator, str)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92f345c3b4728531517fbf8e1718d13d5ea191821e27d5e5c74797e367c212bd
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25
    
    for k,v in ipairs(tbl) do 
        result[v] = true
    end 
    return result
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d432b1b59ec095486fc9652104f727d9eaf6412226d18f96dc4abe2260c4844

--[[ Make sure sentence exist and also langage exist]]
function AWLicense.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(AWLicense.Language[AWLicense.Lang]) and AWLicense.Language[AWLicense.Lang][string] or "Lang Problem"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

    if istable(AWLicense.Language[AWLicense.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(AWLicense.Language["en"]) and isstring(AWLicense.Language["en"][sentence]) then
        result = AWLicense.Language["en"][sentence]
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

    return result
end

