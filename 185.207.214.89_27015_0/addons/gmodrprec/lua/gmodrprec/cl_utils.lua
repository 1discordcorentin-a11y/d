-- oink.industries
-- lua source: addons/gmodrprec/lua/gmodrprec/cl_utils.lua
local Cos = math.cos
local Sin = math.sin
local Pi = math.pi

function mr.scale( i )
    return ( i / 1920 ) * ScrW()
end

function mr.mask( doMask, doDraw )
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

    doMask()

    render.SetStencilCompareFunction( STENCIL_EQUAL )
    render.SetStencilFailOperation( STENCIL_KEEP )

    doDraw()

    render.SetStencilEnable( false )
end

function mr.precache( x, y, w, h, r, seg )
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
