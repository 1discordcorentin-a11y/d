-- oink.industries
-- lua source: lua/includes/modules/presets.lua

module("presets",package.seeall)



local Presets=LoadPresets()

function GetTable(presetname)

if!presetname then return end
 presetname=presetname:Trim()
if presetname==""then return end

 Presets[ presetname]=Presets[ presetname]||{}

return Presets[ presetname]

end

function Exists(presetname,strName)

if!presetname||!strName then return false end
 presetname=presetname:Trim()
strName=strName:Trim()
if presetname==""||strName==""then return false end

 if!Presets[ presetname]||!Presets[ presetname][ strName]then return false end

 return true

end

function Add(presetname,strName,pTable)

if!presetname||!strName then return end
 presetname=presetname:Trim()
strName=strName:Trim()
if presetname==""||strName==""then return end

 Presets[ presetname]=Presets[ presetname]||{}
Presets[ presetname][ strName]=pTable


 SavePresets({[ presetname]=Presets[ presetname]})

end

function Rename(presetname,strName,strToName)

if!presetname||!strName||!strToName||strName==strToName then return end
 presetname=presetname:Trim()
strName=strName:Trim()
strToName=strToName:Trim()
if presetname==""||strName==""||strToName==""||strName==strToName then return end

 Presets[ presetname]=Presets[ presetname]||{}
Presets[ presetname][ strToName]=Presets[ presetname][ strName]
Presets[ presetname][ strName]=nil


 SavePresets({[ presetname]=Presets[ presetname]})

end

function Remove(presetname,strName)

if!presetname||!strName then return end
 presetname=presetname:Trim()
strName=strName:Trim()
if presetname==""||strName==""then return end

 Presets[ presetname]=Presets[ presetname]||{}
Presets[ presetname][ strName]=nil


 SavePresets({[ presetname]=Presets[ presetname]})

end


function BadNameAlert()

Derma_Message("#preset.badname_desc","#preset.badname_title","#preset.okay")

end

function OverwritePresetPrompt(func)

Derma_Query("#preset.exists_desc","#preset.exists_title","#preset.overwrite",func,"#preset.cancel")

end
