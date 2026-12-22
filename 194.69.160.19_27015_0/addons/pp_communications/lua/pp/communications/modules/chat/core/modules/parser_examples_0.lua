-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/core/modules/parser_examples.lua
if not CLIENT then return end

local function exampleFor(parser)
	local tag = parser.example
	if istable(tag) then tag = tag[1] end

	return "<" .. (tag or parser.uid) .. "> Bien reçu."
end

local function keywords(parser)
	return table.concat({parser.uid, parser.description or "", exampleFor(parser)}, " ")
end

local function addExample(parent, parser, width)
	local ui, K = PP.UI.Modern, PP.UI.Settings
	local palette, S = ui.Themes.panels, ui.Scale
	local row = ui.Create("EditablePanel", parent)
	row:Dock(TOP)
	row:DockMargin(0, 0, S(5), S(10))
	row.key = K.Key(keywords(parser))
	row.Paint = function(_, w, h)
		K.Box(0, 0, w, h, palette.surface, palette.line)
	end
	local example = exampleFor(parser)
	local text = ui.Create("echat.richtext", row)
	local margin = S(14)
	text:Dock(FILL)
	text:DockMargin(margin, margin, margin, margin)
	text:SetW(width - margin * 2)
	text:SetVerticalScrollbarEnabled(false)
	text:SetMouseInputEnabled(false)
	local function line(color, font, value)
		text:InsertFontChange(font)
		text:InsertColorChange(color.r, color.g, color.b)
		text:AppendText(value)
	end

	line(palette.accent, ui.Font(22, 700), parser.uid .. "\n")
	line(palette.secondary, ui.Font(18, 500), parser.description or "")
	text:AppendEmptyLine(S(9))
	line(palette.text, ui.Font(19, 500), example .. "\n")
	echat:ConvertParsedToRichtext(text, echat:ParseText(example .. " "))
	row:SetTall(text:GetCanvas():CalculateMaxTall() + margin * 2 + S(4))

	return row
end

echat.addon:AddSettingsTab("parsers_examples", "realm_Client", 10, function(_, _, tabs)
	local function index()
		local terms = {}
		for _, parser in pairs(echat:GetParsers()) do terms[#terms + 1] = keywords(parser) end

		return table.concat(terms, " ")
	end
	tabs:AddTab("Mise en forme", function(parent, page)
		local ui, K = PP.UI.Modern, PP.UI.Settings
		local list = ui.Scroll(parent)
		list:Dock(FILL)
		local rows = {}
		local width = parent:GetWide() - ui.Scale(25)
		for _, parser in SortedPairs(echat:GetParsers()) do
			rows[#rows + 1] = addExample(list, parser, width)
		end
		page.scroll, page.filter = list, K.FilterList(list, rows)
	end, index)
end)

