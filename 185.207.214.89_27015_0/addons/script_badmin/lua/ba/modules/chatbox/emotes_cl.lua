-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/emotes_cl.lua
ba.chatEmotes = {}

local Emotes = {
	["witch"] = false,
	["pumpkin"] = false,
	["peepohey"] = false,
	["angrygun"] = false,
	["ban"] = false,
	["da"] = false,
	["smile"] = false,
	["angry"] = false,
	["ghost"] = false,
	["key-a"] = false,
	["key-b"] = false,
	["key-c"] = false,
	["key-d"] = false,
	["key-e"] = false,
	["key-f"] = false,
	["key-g"] = false,
	["key-h"] = false,
	["key-i"] = false,
	["key-j"] = false,
	["key-k"] = false,
	["key-l"] = false,
	["key-m"] = false,
	["key-n"] = false,
	["key-o"] = false,
	["key-p"] = false,
	["key-q"] = false,
	["key-r"] = false,
	["key-s"] = false,
	["key-t"] = false,
	["key-u"] = false,
	["key-v"] = false,
	["key-w"] = false,
	["key-x"] = false,
	["key-y"] = false,
	["key-z"] = false,
	["boohoo"] = false,
	["mega-flushed"] = false,
	["spookycat"] = false,
	["clownspooky"] = false,
	["amogus"] = false,
	["plak-plak"] = false,
	["kekw"] = false,
	["uno"] = false,
	["notkekw"] = false,
	["gigachad"] = false,
	["doge"] = false,
	["dwayne"] = false,
	["cman"] = false,
	["kappa"] = false,
	["rip"] = false,
	["mrin"] = false,
	["joecool"] = false,
	["roflanebalo"] = false,
	["diamond"] = false,
	["ethereum"] = false,
	["eth"] = false,
	["like"] = false,
	["dislike"] = false,
	["pizdec"] = false,
	["test"] = false,
	["papich"] = false,
	["hehe"] = false,
	["blyat"] = false,
}

for name in pairs(Emotes) do
	local em = ":" .. name .. ":"
	ba.chatEmotes[em] = {
		name = em,
		path = "chat/emotes/" .. name .. ".png",
		mat = false
	}
end

