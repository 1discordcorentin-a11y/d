-- oink.industries
-- lua source: addons/igs/lua/igs/interface/vgui/igs_sidebar.lua
local PANEL={}

function PANEL:Init()


self.sidebar=uigs.Create("Panel",function(sbar)
sbar:Dock(FILL)
end,self)


self.header=uigs.Create("Panel",function(header)
header:SetTall(40)
header:Dock(TOP)
end,self.sidebar)
end


function PANEL:SetTitle(sTitle)
self.title=self.title||uigs.Create("DLabel",function(title)
title:Dock(BOTTOM)
title:SetTall(24)
title:SetFont("igs.19")
title:SetTextColor(IGS.col.TEXT_HARD)
title:SetContentAlignment(8)
end,self.header)

self.title:SetText(sTitle)

return self.title
end

vgui.Register("igs_sidebar",PANEL,"Panel")
