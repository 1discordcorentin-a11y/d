-- oink.industries
-- lua source: lua/vgui/prop_int.lua







local PANEL={}

function PANEL:Init()
end

function PANEL:GetDecimals()
return 0
end

derma.DefineControl("DProperty_Int","",PANEL,"DProperty_Float")
