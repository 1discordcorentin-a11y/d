-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/calling_cards/sh_load.lua
Tokens.CallingCards = Tokens.CallingCards || {}

Tokens.IncludeSH("sh_cfg.lua")
Tokens.CFG.AddCategory("Cards")

for _, item in pairs(Tokens.CallingCards.Items) do
	Tokens.CFG.AddItem(item)
end

