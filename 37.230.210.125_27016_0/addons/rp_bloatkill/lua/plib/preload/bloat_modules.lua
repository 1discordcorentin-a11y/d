-- oink.industries
-- lua source: addons/rp_bloatkill/lua/plib/preload/bloat_modules.lua
for k, v in pairs{
	ai_schedule = true,
	ai_task 	= true,
	widget 		= true,
	construct 	= true,
	saverestore	= true,
	menubar		= true,
	halo 		= true,
	notification = true,
	properties = true
} do

	plib.BadModules[k] = v
end

local function noop() end

properties = {
	Add = noop,
	List = {}
}

saverestore = {
	AddSaveHook 	= noop,
	AddRestoreHook 	= noop,
}

halo = {
	Add = noop,
	-- [fastrp] базовый prop_effect (ENT:Draw) зовёт halo.RenderedEntity() каждый кадр;
	-- ореолов нет, значит и отрисовываемой в ореоле энтити нет
	RenderedEntity = noop,
}
