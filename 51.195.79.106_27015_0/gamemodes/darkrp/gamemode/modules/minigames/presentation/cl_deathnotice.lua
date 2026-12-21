-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/presentation/cl_deathnotice.lua
local minigames = DarkRP.Minigames
local npcColor = Color(250, 50, 50)
local weaponColor = Color(255, 255, 255)

surface.CreateFont("MatchDeathNotice", {
	font = system.IsWindows() and "Tahoma" or "Roboto",
	size = 24,
	weight = 500,
})

net.Receive("DarkRP.Minigames.DeathNotice", function()
	local id = net.ReadUInt(32)
	local match = minigames.GetActive()
	if not match or match.state ~= "running" or match.serverInstanceId ~= id then return end

	local attacker, attackerTeam = net.ReadString(), net.ReadInt(16)
	local weapon = net.ReadString()
	local victim, victimTeam = net.ReadString(), net.ReadInt(16)
	local now = RealTime()
	match.deathNotices = match.deathNotices or {}

	for _, notice in ipairs(match.deathNotices) do
		if notice.expires > now and notice.attacker == attacker and notice.victim == victim and notice.weapon == weapon then
			notice.time, notice.expires = now, now + 6
			notice.count = notice.count + 1
			return
		end
	end

	local definition = weapons.GetStored(weapon)
	local weaponText = language.GetPhrase(definition and definition.PrintName or weapon)
	if weaponText == weapon then
		weaponText = weaponText:gsub("^weapon_", ""):gsub("_", " "):gsub("^%l", string.upper)
	end

	table.insert(match.deathNotices, {
		attacker = attacker, victim = victim, weapon = weapon,
		left = attacker:sub(1, 1) == "#" and language.GetPhrase(attacker):gsub("^#", ""):gsub("_", " ") or attacker,
		right = victim, label = "[" .. weaponText .. "]",
		color1 = attackerTeam == -1 and npcColor or team.GetColor(attackerTeam),
		color2 = victimTeam == -1 and npcColor or team.GetColor(victimTeam),
		time = now, expires = now + 6, count = 1,
	})
end)

hook.Add("HUDPaint", "DarkRP.Minigames.DeathNotice", function()
	local match = minigames.GetActive()
	local notices = match and match.deathNotices
	if not notices then return end

	local now = RealTime()
	for index, notice in backipairs(notices) do
		if notice.expires <= now then table.remove(notices, index) end
	end

	if not GetConVar("cl_drawhud"):GetBool() then return end
	if hook.Run("HUDShouldDraw", "CHudDeathNotice") == false then return end

	local y = 16
	for _, notice in ipairs(notices) do
		local x = ScrW() - 16
		notice.y = Lerp(math.min(1, RealFrameTime() * 15), notice.y or y, y)
		surface.SetAlphaMultiplier(math.Clamp(notice.expires - now, 0, 1))

		if notice.count > 1 then
			local scale = 1 + math.max(0, (notice.time + .1 - now) / .1)
			local matrix = Matrix()
			local text = "x " .. notice.count
			surface.SetFont("MatchDeathNotice")
			local width = surface.GetTextSize(text)
			matrix:Translate(Vector(x - width, notice.y, 0))
			matrix:Scale(Vector(scale, scale, 1))
			cam.PushModelMatrix(matrix)
			draw.SimpleTextOutlined(text, "MatchDeathNotice", 0, 0, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_black)
			cam.PopModelMatrix()
			x = x - width - 8
		end

		x = x - draw.SimpleTextOutlined(
			notice.right, "MatchDeathNotice", x, notice.y, notice.color2,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_black
		) - 8
		weaponColor.g = 64 + 64 * math.abs(math.sin((now - notice.time) * 8))
		weaponColor.b = weaponColor.g
		x = x - draw.SimpleTextOutlined(
			notice.label, "MatchDeathNotice", x, notice.y, weaponColor,
			TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_black
		) - 8
		if notice.left ~= "" then
			draw.SimpleTextOutlined(notice.left, "MatchDeathNotice", x, notice.y, notice.color1, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_black)
		end

		surface.SetAlphaMultiplier(1)
		y = y + 32
	end
end)

