-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/client/cl_fonts.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

ACC2 = ACC2 or {}
ACC2.ScrW, ACC2.ScrH = ScrW(), ScrH()

function ACC2.LoadFonts()
	surface.CreateFont("ACC2:Font:01", {
		font = "Georama",
		extended = false,
		size = ACC2.ScrH*0.07,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
		rotary = false,
	})

	surface.CreateFont("ACC2:Font:02", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.07,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:03", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.035,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:04", {
		font = "Georama Black",
		extended = false,
		size = ACC2.ScrH*0.022,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:05", {
		font = "Georama",
		extended = false,
		size = ACC2.ScrH*0.049,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:06", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.036,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:07", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.028,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

	surface.CreateFont("ACC2:Font:08", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.024,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:09", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.026,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:10", {
		font = "Georama",
		extended = false,
		size = ACC2.ScrH*0.033,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:11", {
		font = "Georama",
		extended = false,
		size = ACC2.ScrH*0.045,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:12", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.024,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		italic = false,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

	surface.CreateFont("ACC2:Font:13", {
		font = "Georama Black",
		extended = false,
		size = ACC2.ScrH*0.04,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:14", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.025,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:15", {
		font = "Georama",
		extended = false,
		size = ACC2.ScrH*0.026,
		italic = false,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5b8111a974124d353f0b39400cb6d1aa1457a81c48ef7b03f73ddcf148e58173

	surface.CreateFont("ACC2:Font:16", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.02,
		italic = false,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98

	surface.CreateFont("ACC2:Font:17", {
		font = "Georama Medium",
		extended = false,
		size = ACC2.ScrH*0.026,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:18", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.026,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:19", {
		font = "Georama",
		extended = false,
		size = ACC2.ScrH*0.026,
		italic = false,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 538024c2ef634a9d302ee4910f02603e319a6bc3d9f45676c94c6dc26dcd75f3

	surface.CreateFont("ACC2:Font:20", {
		font = "Georama Medium",
		extended = false,
		size = 165,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:21", {
		font = "Georama Medium",
		extended = false,
		size = 47,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:22", {
		font = "Georama Black",
		extended = false,
		size = 55,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:23", {
		font = "Georama Black",
		extended = false,
		size = ACC2.ScrH*0.045,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:24", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.028,
		weight = 1000, 
		blursize = 0,
		scanlines = 0,
		italic = true,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:25", {
		font = "Georama Medium",
		extended = false,
		size = ACC2.ScrH*0.021,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	surface.CreateFont("ACC2:Font:26", {
		font = "Georama Light",
		extended = false,
		size = ACC2.ScrH*0.021,
		italic = false,
		weight = 0, 
		blursize = 0,
		scanlines = 0,
		antialias = true,
	})

	ACC2.LoadedFonts = true
end

