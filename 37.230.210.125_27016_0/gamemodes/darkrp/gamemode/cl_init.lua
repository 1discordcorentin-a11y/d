-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cl_init.lua
include 'sh_init.lua'

surface.CreateFont('3d2d',{font = 'roboto',size = 130,weight = 1700,shadow = true, antialias = true})
surface.CreateFont('Trebuchet22', {size = 22,weight = 500,antialias = true,shadow = false,font = 'roboto'})
surface.CreateFont('PrinterSmall', {
	font = 'roboto',
	size = 50,
	weight = 500,
})

timer.Create('CleanBodys', 60, 0, function()
	RunConsoleCommand('r_cleardecals')
	for k, v in ipairs(ents.FindByClass('class C_ClientRagdoll')) do
		v:Remove()
	end
	for k, v in ipairs(ents.FindByClass('class C_PhysPropClientside')) do
		v:Remove()
	end
end)


-- [fastrp] убрана команда игроку при заходе (cl_updaterate/cl_interp/snd_restart)

