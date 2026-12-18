-- oink.industries
-- lua source: addons/rp_media/lua/media/sh_lang.lua
MEDIA.Lang = MEDIA.Lang or {}

local language = CLIENT and GetConVar("gmod_language")
local chosen = CLIENT and CreateClientConVar("media_language", "", true, false,
  "Language of the media addon: empty follows the game, or en, ru")


local plurals = {
  en = function(n) return n == 1 and 1 or 2 end,
  ru = function(n)
    local tens, ones = n % 100, n % 10
    if tens >= 11 and tens <= 14 then return 3 end
    if ones == 1 then return 1 end
    if ones >= 2 and ones <= 4 then return 2 end
    return 3
  end,
}


local function dictionary()
  if not language then return end
  local code = string.lower(chosen:GetString())
  if code == "" then code = string.lower(language:GetString()) end
  local base = string.match(code, "^(%a+)") or code
  if MEDIA.Lang[code] then return MEDIA.Lang[code], base end
  if MEDIA.Lang[base] then return MEDIA.Lang[base], base end
  return MEDIA.Lang.en, "en"
end

local function form(value, code, ...)
  if type(value) ~= "table" then return value end
  for i = 1, select("#", ...) do
    local n = tonumber((select(i, ...)))
    if n then
      local pick = (plurals[code] or plurals.en)(math.floor(math.abs(n)))
      return value[math.min(pick, #value)]
    end
  end
  return value[#value]
end

function MEDIA.T(text, ...)
  local words, code = dictionary()
  local out = form(words and words[text] or text, code, ...)
  if select("#", ...) > 0 then return string.format(out, ...) end
  return out
end

local patterns = setmetatable({}, { __mode = "k" })

local function patternsOf(words)
  local list = patterns[words]
  if list then return list end
  list = {}
  for english, translated in pairs(words) do
    if string.find(english, "%%[sd]") then
      local escaped = string.gsub(english, "[%^%$%(%)%.%[%]%*%+%-%?]", "%%%0")
      escaped = string.gsub(escaped, "%%%%", "%%")
      local pattern = "^" .. string.gsub(escaped, "%%[sd]", "(.-)") .. "$"
      list[#list + 1] = { pattern, translated }
    end
  end
  table.sort(list, function(a, b) return #a[1] > #b[1] end)
  patterns[words] = list
  return list
end


function MEDIA.Translate(text)
  local words, code = dictionary()
  if not words or not text then return text end
  if type(words[text]) == "string" then return words[text] end
  for _, entry in ipairs(patternsOf(words)) do
    local found = { string.match(text, entry[1]) }
    if found[1] then
      local translated = {}
      for i, part in ipairs(found) do
        translated[i] = type(words[part]) == "string" and words[part] or part
      end
      local out = form(entry[2], code, unpack(found))
      return string.format(string.gsub(out, "%%d", "%%s"), unpack(translated))
    end
  end
  return text
end

