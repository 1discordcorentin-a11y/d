-- oink.industries
-- lua source: lua/postinit/yscale_cl.lua
function yscale(y)
	return math.Round(y * math.min(ScrW(), ScrH())/1080)
end

function nearestPowerOfTwo(x)
	return math.pow(2, math.Round(math.log(x)/math.log(2)))
end

local mt = {
	__call = function(metatable, parent) -- this is a copy of gmod's vgui.CreateFromTable with edits
		local panel = istable(metatable.Base) and metatable.Base(parent) or vgui.Create(metatable.Base, parent)

		table.Merge(panel:GetTable(), metatable)
		panel.BaseClass = istable(metatable.Base) and metatable.Base or vgui.GetControlTable(metatable.Base)

		if panel.Init then
			panel:Init()
		end

		panel:Prepare()

		return panel
	end
}
function vgui.Class(base, tbl)
	tbl = vgui.RegisterTable(tbl or {}, base)
	setmetatable(tbl, mt)
	return tbl
end
