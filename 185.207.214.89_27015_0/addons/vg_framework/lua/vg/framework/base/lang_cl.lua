-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/base/lang_cl.lua
local languages = {}
local texts = {}

local defaultLanguage = 'english'
local currentLanguage = 'english'

local languagesList = {
    ['ru'] = 'russian',
    ['en'] = 'english',
    ['tr'] = 'turkish',
    ['de'] = 'german',
    ['es-es'] = 'spanish',
    ['fr'] = 'french',
}

function languages.load(languageID, filePath)
    texts[languageID] = texts[languageID] or {}

    local data = include(filePath)
    for id, text in pairs(data) do
        texts[languageID][id] = text
    end
end

local format = string.format

local function detectLanguage()
    local currentConVar = GetConVar('gmod_language')
    local key = currentConVar:GetString()

    return languagesList[key] or defaultLanguage
end

currentLanguage = detectLanguage()

function languages.get(currentID, ...)
    local default = texts[defaultLanguage]
    local current = texts[currentLanguage]

    local text = current and current[currentID] or default[currentID]

    local args = { ... }
    if args and #args > 0 then
        return format(text, unpack(args))
    end

    return text
end

local function switchLanguage(newLanguage, isCurrent)
    currentLanguage = isCurrent and newLanguage or languagesList[newLanguage] or defaultLanguage
end

function languages.getDefault()
    return currentLanguage
end

cvars.AddChangeCallback('gmod_language', function(_, _, newValue)
    switchLanguage(newValue)
end)

languages.switchLanguage = switchLanguage
vg.languages = languages

