-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/extensions/masks_cl.lua
local clearStencil = render.ClearStencil
local setStencilEnable = render.SetStencilEnable
local setStencilWriteMask = render.SetStencilWriteMask
local setStencilTestMask = render.SetStencilTestMask
local setStencilFailOperation = render.SetStencilFailOperation
local setStencilPassOperation = render.SetStencilPassOperation
local setStencilZFailOperation = render.SetStencilZFailOperation
local setStencilCompareFunction = render.SetStencilCompareFunction
local setStencilReferenceValue = render.SetStencilReferenceValue

local function mask(drawMask, draw, compareFunction)
	clearStencil()
	setStencilEnable(true)

	setStencilWriteMask(1)
	setStencilTestMask(1)

	setStencilFailOperation(STENCIL_REPLACE)
	setStencilPassOperation(STENCIL_REPLACE)
	setStencilZFailOperation(STENCIL_KEEP)
	setStencilCompareFunction(STENCIL_ALWAYS)
	setStencilReferenceValue(1)

	drawMask()

	setStencilFailOperation(STENCIL_KEEP)
	setStencilPassOperation(STENCIL_REPLACE)
	setStencilZFailOperation(STENCIL_KEEP)
	setStencilCompareFunction(compareFunction)
	setStencilReferenceValue(1)

	draw()

	setStencilEnable(false)
	clearStencil()
end

function vg.mask(drawMask, draw)
	mask(drawMask, draw, STENCIL_EQUAL)
end

function vg.maskInverted(drawMask, draw)
	mask(drawMask, draw, STENCIL_NOTEQUAL)
end
