-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/utilities/cl_utils.lua
local MAT_BLUR = Material( 'pp/blurscreen' )

local Cos = math.cos
local Sin = math.sin
local Pi = math.pi

function mb.mask( doMask, doDraw )
    render.SetStencilWriteMask( 0xFF )
    render.SetStencilTestMask( 0xFF )
    render.SetStencilReferenceValue( 0 )
    render.SetStencilPassOperation( STENCIL_KEEP )
    render.SetStencilZFailOperation( STENCIL_KEEP )
    render.ClearStencil()

    render.SetStencilEnable( true )
    render.SetStencilReferenceValue( 1 )
    render.SetStencilCompareFunction( STENCIL_NEVER )
    render.SetStencilFailOperation( STENCIL_REPLACE )

    draw.NoTexture()
    doMask()

    render.SetStencilCompareFunction( STENCIL_EQUAL )
    render.SetStencilFailOperation( STENCIL_KEEP )

    doDraw()

    render.SetStencilEnable( false )
end

function mb.precache( x, y, w, h, r, seg )
    local min = ( w > h and h or w ) * 0.5
    r = r > min and min or r

    local poly = {}
    for i = 0, seg do
        local a = Pi * 0.5 * i / seg
        local cosine, sine = r * Cos( a ), r * Sin( a )

        poly[i + 1] = {
            x = x + r - cosine,
            y = y + r - sine
        }

        poly[i + seg + 1] = {
            x = x + w - r + sine,
            y = y + r - cosine
        }

        poly[i + ( seg * 2 ) + 1] = {
            x = x + w - r + cosine,
            y = y + h - r + sine
        }

        poly[i + ( seg * 3 ) + 1] = {
            x = x + r - sine,
            y = y + h - r + cosine
        }
    end

    return poly
end

function mb.blur( pan, amount )
    local x, y = pan:LocalToScreen( 0, 0 )
    local sw, sh = ScrW(), ScrH()

    surface.SetDrawColor( 255, 255, 255 )
    surface.SetMaterial( MAT_BLUR )

    for i = 1, 3 do
        MAT_BLUR:SetFloat( '$blur', ( i / 3 ) * ( amount or 6 ) )
        MAT_BLUR:Recompute()

        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect( x * -1, y * -1, sw, sh )
    end
end

function mb.scale( i )
    return ( i / 1920 ) * ScrW()
end
