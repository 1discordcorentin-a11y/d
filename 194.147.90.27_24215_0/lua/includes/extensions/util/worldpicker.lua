-- oink.industries
-- lua source: lua/includes/extensions/util/worldpicker.lua










local bDoing=false
local fnAction=nil

util.worldpicker={



Start=function(func)

bDoing=true
 fnAction=func
 gui.EnableScreenClicker(true)

end,




Finish=function(tr)

bDoing=false
 fnAction(tr)
gui.EnableScreenClicker(false)

end,

Active=function()return bDoing end
}

hook.Add("VGUIMousePressAllowed","WorldPickerMouseDisable",function(code)

if!bDoing then return end

 local dir=gui.ScreenToVector(input.GetCursorPos())
local tr=util.TraceLine({
start=LocalPlayer():GetShootPos(),
endpos=LocalPlayer():GetShootPos()+dir*32768,
filter=LocalPlayer()
})

util.worldpicker.Finish(tr)


return true

end)
