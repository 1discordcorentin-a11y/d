-- oink.industries
-- lua source: lua/entities/sammyservers_textscreen/cl_init.lua
include("shared.lua")

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

local fonts = {
	Arial = true,
	Consolas = true,
	Constantia = true,
	Impact = true,
	Roboto = true,
	Tahoma = true,
	Verdana = true,
	["Arial Black"] = true,
	["Comic Sans MS"] = true,
	["Franklin Gothic Medium"] = true,
	["Segoe Print"] = true,
	["Segoe Script"] = true,
	["Segoe UI"] = true,
	["Times New Roman"] = true,
	["Trebuchet MS"] = true,
	["Webdings"] = 2,
}
_G.TSFonts = fonts

for fontname, extra in pairs(fonts) do
	for i = 1, 100 do
		surface.CreateFont("TS " .. fontname .. " " .. i, {
			font = fontname,
			size = i,
			weight = 400,
			antialias = true,
			shadow = true,
			--outline = true,
			extended = true,
			symbol = extra == 2,
		})
	end
end

local lines = {}
function ENT:DrawTranslucent()
	if self:GetPos():DistToSqr(LocalPlayer():GetPos()) < 2250000 then
		if not self.stringFilterCache then self.stringFilterCache = {} end

		local ang = self:GetAngles()
		local pos = self:GetPos() + ang:Up() * .5
		local fontname = self:GetNWString("font", "Tahoma")

		if not fonts[fontname] then fontname = "Tahoma" end

		for n = 1, 5 do
			local inputText = self:GetNWString("text" .. n)
			if inputText ~= "" then
				if not self.stringFilterCache[inputText] then
					self.stringFilterCache[inputText] = nxui.FilterText(inputText)
				end
				lines[n] = {text = self.stringFilterCache[inputText], color = Color(self:GetNWInt("r" .. n), self:GetNWInt("g" .. n), self:GetNWInt("b" .. n), self:GetNWInt("a" .. n)), size = self:GetNWInt("size" .. math.Clamp(n, 1, 100))}
			else
				lines[n] = false
			end
		end

		local totalheight = 0
		for k, v in next, lines do
			if not v then continue end
			--surface.SetFont("TS " .. fontname .. " " .. math.Clamp(v.size, 1, 100))
			--local TextHeight = select(2, surface.GetTextSize("W"))
			local TextHeight = math.Clamp(v.size, 1, 100)
			v.height = TextHeight
			totalheight = totalheight + TextHeight
		end

		local seeing_side = self:GetNWBool("twoway") and (EyePos():DistToSqr(self:GetPos() + self:GetUp())
								>
							EyePos():DistToSqr(self:GetPos() - self:GetUp())
								and 1 or 0) or 0

		ang:RotateAroundAxis(ang:Right(), 180 * seeing_side)

		local curheight = 0
		cam.Start3D2D(pos, ang, .25)
			for k, v in next, lines do
				if not v then continue end
				draw.DrawText(v.text, "TS " .. fontname .. " " .. math.Clamp(v.size, 1, 100), 0, curheight - totalheight / 2, v.color, TEXT_ALIGN_CENTER)
				curheight = curheight + v.height
			end
		cam.End3D2D()
	end
end
