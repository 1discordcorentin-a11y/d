-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/utilities/cl_textwrap.lua
local function charWrap(text, remainingWidth, maxWidth)
	local totalWidth = 0

	text = string.gsub(text, ".", function(char)
		totalWidth = totalWidth + surface.GetTextSize(char)

		if totalWidth >= remainingWidth then
			totalWidth = surface.GetTextSize(char)
			remainingWidth = maxWidth
			return "\n" .. char
		end

		return char
	end)

	return text, totalWidth
end

function BATTLEPASS.SafeText(text)
	return string.match(text, "^#([a-zA-Z_]+)$") and (text .. " ") or text
end

function BATTLEPASS.TextWrap(text, font, maxWidth)
	local totalWidth = 0

	surface.SetFont(font)

	local spaceWidth = surface.GetTextSize(" ")

	text = string.gsub(text, "(%s?[%S]+)", function(word)
		local char = string.sub(word, 1, 1)
		if (char == "\n") or (char == "\t") then
			totalWidth = 0
		end

		local wordlen = surface.GetTextSize(word)
		totalWidth = totalWidth + wordlen

		if wordlen >= maxWidth then
			local splitWord, splitPoint = charWrap(word, maxWidth - (totalWidth - wordlen), maxWidth)
			totalWidth = splitPoint

			return splitWord
		elseif totalWidth < maxWidth then
			return word
		end

		if char == " " then
			totalWidth = wordlen - spaceWidth
			return "\n" .. string.sub(word, 2)
		end

		totalWidth = wordlen
		return "\n" .. word
	end)

	return text
end
