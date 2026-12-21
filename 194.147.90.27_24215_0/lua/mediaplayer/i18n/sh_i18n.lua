-- oink.industries
-- lua source: lua/mediaplayer/i18n/sh_i18n.lua


























MediaPlayer.i18n=MediaPlayer.i18n||{}
MediaPlayer.i18n._languages={}
MediaPlayer.i18n._fallback="en"







function MediaPlayer.i18n.RegisterLanguage(langCode,translations)
local existing=MediaPlayer.i18n._languages[langCode]

if existing then
 table.Merge(existing,translations)
else
 MediaPlayer.i18n._languages[langCode]=translations
 end

 if MediaPlayer.DEBUG then
 local count=table.Count(MediaPlayer.i18n._languages[langCode])
print("MediaPlayer.i18n: Registered language '".. langCode .. "' (".. count .. " keys)")
end
end








function MediaPlayer.i18n.GetLanguage()
do
 local cvar=GetConVar("gmod_language")
local lang=cvar&&cvar:GetString()||MediaPlayer.i18n._fallback
 return string.lower(lang)
end


end







function MediaPlayer.i18n.HasLanguage(langCode)
return MediaPlayer.i18n._languages[langCode]~=nil
end






function MediaPlayer.i18n.GetAvailableLanguages()
local langs={}

for code in pairs(MediaPlayer.i18n._languages)do
 table.insert(langs,code)
end

 table.sort(langs)
return langs
end











function MediaPlayer.L(key,...)
local lang=MediaPlayer.i18n.GetLanguage()
local dict=MediaPlayer.i18n._languages[lang]
local str=dict&&dict[key]


if!str&&lang~=MediaPlayer.i18n._fallback then
 local fallbackDict=MediaPlayer.i18n._languages[MediaPlayer.i18n._fallback]
str=fallbackDict&&fallbackDict[key]
end


 if!str then
 if MediaPlayer.DEBUG then
 print("MediaPlayer.i18n: Missing translation for key '".. key .. "' in language '".. lang .. "'")
end
 str=key
 end


 local args={...}
if#args>0 then
 local ok,formatted=pcall(string.format,str,unpack(args))
if ok then
 return formatted
 else
 ErrorNoHalt("MediaPlayer.i18n: Format error for key '".. key .. "': ".. formatted .. "\n")
return str
 end
 end

 return str
end





local langPath="mediaplayer/i18n/lang/"
local files=file.Find(langPath .. "*.lua","LUA")

if files then
 table.sort(files)

for _,f in ipairs(files)do




 include(langPath .. f)
end

 if MediaPlayer.DEBUG then
 print("MediaPlayer.i18n: Loaded "..#files .. " language file(s)")
end
else
 ErrorNoHalt("MediaPlayer.i18n: No language files found in ".. langPath .. "\n")
end
