-- oink.industries
-- lua source: lua/autorun/client/sgm_emv_stencils.lua
SGM = SGM or {}
SGM.ComponentStencils = SGM.ComponentStencils or {}

SGM.ComponentStencils["models/sentry/props/ion_grommet.mdl"] = {
    {
        isBoolean = true,
        Pos = Vector( 0, 0, 0 ),
		Ang = Angle( 0, 0, 0 ),
        BooleanObject = "",
        BooleanMask = "models/sentry/props/ion_grommet_mask.mdl",
        BooleanResult = "models/sentry/props/ion_grommet.mdl",
        Post = true,
    },
}

SGM.ComponentStencils["models/sentry/props/nforce_18_pushbar.mdl"] = {
    {
        isBoolean = true,
        Pos = Vector( 0, 0, 0 ),
		Ang = Angle( 0, 0, 0 ),
        BooleanObject = "",
        BooleanMask = "models/sentry/props/nforce_18_pushbar_mask.mdl",
        BooleanResult = "models/sentry/props/nforce_18_pushbar.mdl",
        Post = true,
    },
}
