-- oink.industries
-- lua source: addons/gmodrprec/lua/gmodrprec/sh_cfg.lua
mr.cfg.price = 99

mr.cfg.theme = 'gmodrp'
mr.cfg.themes = {
    gmodrp = {
        text = 'GmodRP',
        color = Color( 76, 175, 255 )
    },
    infinity = {
        text = 'Infinity',
        color = Color( 255, 177, 60 )
    }
}

mr.cfg.mat = {
    lt = {
        bg = WebMaterial( 'gmodrprec/left_top/bg.png' ),
        icon = WebMaterial( 'gmodrprec/left_top/icon.png' )
    },
    lc = {
        bg = WebMaterial( 'gmodrprec/left_center/bg.png' )
    },
    lb = {
        bg = WebMaterial( 'gmodrprec/left_bottom/bg.png' ),
        icon = WebMaterial( 'gmodrprec/left_bottom/icon.png' )
    },
    ct = {
        bg = WebMaterial( 'gmodrprec/center_top/bg.png' ),
        icon = WebMaterial( 'gmodrprec/center_top/icon.png' )
    },
    cb = {
        bg = WebMaterial( 'gmodrprec/center_bottom/bg.png' )
    },
    rtl = {
        bg = WebMaterial( 'gmodrprec/right_top_left/bg.png' )
    },
    rtr = {
        bg = WebMaterial( 'gmodrprec/right_top_right/bg.png' )
    },
    rc = {
        bg = WebMaterial( 'gmodrprec/right_center/bg.png' ),
        icon = WebMaterial( 'gmodrprec/right_center/icon.png' )
    },
    rb = {
        bg = WebMaterial( 'gmodrprec/right_bottom/bg.png' ),
        icon = WebMaterial( 'gmodrprec/right_bottom/icon.png', 'smooth mips noclamp' )
    },
    btn = {
        bg = WebMaterial( 'gmodrprec/button/bg.png' )
    },
    popup = {
        bg = WebMaterial( 'gmodrprec/popup/bg.png' )
    },
    grad = Material( 'gui/gradient_down' )
}
