-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_sh/string.lua

local checkluatype=SF.CheckLuaType





SF.RegisterLibrary("string")

return function(instance)

local col_meta,cwrap,cunwrap=instance.Types.Color,instance.Types.Color.Wrap,instance.Types.Color.Unwrap

local string_library=instance.Libraries.string
local sfstring=SF.SafeStringLib





function string_library.fromColor(color)
return string.FromColor(cunwrap(color))
end





function string_library.toColor(str)
SF.CheckPattern(str,".+.+.+.+")
return cwrap(string.ToColor(str))
end







string_library.byte=sfstring.byte





string_library.char=sfstring.char





string_library.comma=sfstring.Comma






string_library.dump=sfstring.dump






string_library.endsWith=sfstring.EndsWith







string_library.explode=sfstring.Explode










string_library.find=sfstring.find






string_library.format=sfstring.format







string_library.formattedTime=sfstring.FormattedTime





string_library.getExtensionFromFilename=sfstring.GetExtensionFromFilename





string_library.getFileFromFilename=sfstring.GetFileFromFilename





string_library.getPathFromFilename=sfstring.GetPathFromFilename






string_library.gmatch=sfstring.gmatch









string_library.gsub=sfstring.gsub





string_library.javascriptSafe=sfstring.javascriptSafe






string_library.left=sfstring.Left





string_library.len=sfstring.len





string_library.lower=sfstring.lower







string_library.match=sfstring.match





string_library.niceSize=sfstring.NiceSize





string_library.niceTime=sfstring.NiceTime





string_library.patternSafe=sfstring.patternSafe




function string_library.escapeMarkup(str)
checkluatype(str,TYPE_STRING)
return(string.gsub(str,"[&<>]",{["&"]="&amp;",["<"]="&lt;",[">"]="&gt;"}))
end







string_library.rep=sfstring.rep







string_library.replace=sfstring.Replace





string_library.reverse=sfstring.reverse






string_library.right=sfstring.Right







string_library.setChar=sfstring.SetChar






string_library.split=sfstring.Split






string_library.startsWith=sfstring.StartsWith

string_library.startWith=sfstring.StartWith





string_library.stripExtension=sfstring.StripExtension









string_library.sub=sfstring.sub





string_library.toMinutesSeconds=sfstring.ToMinutesSeconds





string_library.toMinutesSecondsMilliseconds=sfstring.ToMinutesSecondsMilliseconds





function string_library.toHoursMinutesSeconds(seconds)
local formattedTime=sfstring.FormattedTime(seconds)
return sfstring.format("%02i:%02i:%02i",formattedTime.h,formattedTime.m,formattedTime.s)
end





function string_library.toHoursMinutesSecondsMilliseconds(seconds)
local formattedTime=sfstring.FormattedTime(seconds)
return sfstring.format("%02i:%02i:%02i.%03i",formattedTime.h,formattedTime.m,formattedTime.s,formattedTime.ms)
end







string_library.toTable=sfstring.ToTable






string_library.trim=sfstring.Trim






string_library.trimLeft=sfstring.TrimLeft






string_library.trimRight=sfstring.TrimRight





string_library.upper=sfstring.upper





string_library.normalizePath=SF.NormalizePath








string_library.utf8char=utf8.char








string_library.utf8codepoint=utf8.codepoint






string_library.utf8codes=utf8.codes





string_library.utf8force=utf8.force









string_library.utf8len=utf8.len









string_library.utf8offset=utf8.offset


end
