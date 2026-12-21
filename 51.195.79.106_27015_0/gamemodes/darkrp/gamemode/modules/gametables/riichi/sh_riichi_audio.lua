-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/sh_riichi_audio.lua
RiichiAudio = RiichiAudio or {}
RiichiAudio.voices = {"anju", "hana", "sawako", "yui"}
RiichiAudio.effects = {
	discard = "nxrp/mahjong/discard.ogg",
	collect = "nxrp/mahjong/pon_chi_hai_collect_s_p.ogg",
	turn = "nxrp/mahjong/turn_old.ogg",
	prompt = "nxrp/mahjong/coin_1.ogg",
	join = "nxrp/mahjong/new_dora.ogg",
	reveal = "nxrp/mahjong/showtile.ogg",
}
RiichiAudio.calls = {
	chi = "act_chi.ogg",
	kan = "act_kan.ogg",
	pon = "act_pon.ogg",
	riichi = "act_rich.ogg",
	ron = "act_ron.ogg",
	tsumo = "act_tsumo.ogg",
}

function RiichiAudio.getFile(event, voiceIndex)
	if type(event) ~= "string" then return end
	if RiichiAudio.effects[event] then return RiichiAudio.effects[event] end
	if not RiichiAudio.calls[event] then return end
	if type(voiceIndex) ~= "number" or voiceIndex % 1 ~= 0 then return end

	local voice = RiichiAudio.voices[voiceIndex]
	if not voice then return end

	return "nxrp/mahjong/voices/" .. voice .. "/" .. RiichiAudio.calls[event]
end

if SERVER then
	for _, path in pairs(RiichiAudio.effects) do resource.AddFile("sound/" .. path) end
	for voiceIndex in ipairs(RiichiAudio.voices) do
		for event in pairs(RiichiAudio.calls) do
			resource.AddFile("sound/" .. RiichiAudio.getFile(event, voiceIndex))
		end
	end
end

