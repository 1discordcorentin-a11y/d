-- oink.industries
-- lua source: addons/rp_dev/lua/autorun/client/cl_fastrp_perf.lua
-- [fastrp] Оптимизация FPS на клиенте: без теней, многопоточный рендер, дешёвая анимация рта.
-- Замер (30 игроков в кадре): mat_queue_mode 0 -> 60 fps, -1 -> 108 fps.
-- r_flashlightdepthtexture НЕ трогать: его смена перезагружает все материалы и лайтмапы (фриз на секунды).
local force = {
	-- r_shadows 0 выключает и проецируемый свет: фонарик, лампы, ProjectedTexture. Тени и так сняты
	-- с энтити через DrawShadow(false) здесь и на сервере, поэтому 1 (у тех, кому уже записался 0, вернётся).
	r_shadows = '1',
	gmod_mcore_test = '1',
	mat_queue_mode = '-1',
	r_threaded_particles = '1',
	r_queued_ropes = '1',
	studio_queue_mode = '1',
	-- 3D-небо выключено по решению владельца: +25% fps, в том числе в помещениях. Минус: за краем карты туман вместо города.
	r_3dsky = '0',
}

-- Подготовка костей в потоках: +20% FPS при 30 игроках в кадре (99-111 -> 124-127).
-- Падает, если у какой-то энтити есть ENT:BuildBonePositions, поэтому включаем, только если таких нет.
local function bonesSafe()
	for cls, v in pairs(scripted_ents.GetList()) do
		if v.t and v.t.BuildBonePositions then
			print('[fastrp_perf] cl_threaded_bone_setup не включён: BuildBonePositions у ' .. cls)
			return false
		end
	end
	return true
end

local function applyCvars()
	for k, v in pairs(force) do
		local cv = GetConVar(k)
		if cv and cv:GetString() ~= v then RunConsoleCommand(k, v) end
	end
	local bone = GetConVar('cl_threaded_bone_setup')
	if bone and bone:GetString() ~= '1' and bonesSafe() then
		RunConsoleCommand('cl_threaded_bone_setup', '1')
	end
end

local function noshadow(e)
	if IsValid(e) then e:DrawShadow(false) end
end

-- клиентские модели/рэгдоллы (у серверных энтити тень уже снята на сервере)
hook.Add('OnEntityCreated', 'fastrp_noshadow', function(e)
	timer.Simple(0, function() noshadow(e) end)
end)
hook.Add('CreateClientsideRagdoll', 'fastrp_noshadow', function(_, rag)
	noshadow(rag)
end)

-- База на каждого игрока каждый кадр ищет 5 флексов по имени и пишет веса. Здесь id флексов кэшируются по модели.
-- Веса пишем КАЖДЫЙ кадр, и молчащему тоже (0): сетевой вес флекса у клиента иногда залипает мусором (~40
-- вместо 0..1), сервер его не обновляет, и рот растягивается в огромные «шипы» до перезахода. Запись из
-- UpdateAnimation это маскирует, как было в базе. Пропуск молчащих (04.12.2026) и вскрыл баг 16.12.2026.
local flexNames = {'jaw_drop', 'left_part', 'right_part', 'left_mouth_drop', 'right_mouth_drop'}
local function fastMouth(gm, ply)
	local speaking = ply:IsSpeaking()
	local t = ply:GetTable()

	local mdl = ply:GetModel()
	if t.__fmMdl ~= mdl then
		t.__fmMdl = mdl
		local ids = {}
		for _, n in ipairs(flexNames) do
			local id = ply:GetFlexIDByName(n)
			if id then ids[#ids + 1] = id end
		end
		t.__fmIds = ids
	end

	local w = speaking and math.Clamp(ply:VoiceVolume() * 2, 0, 2) or 0
	for _, id in ipairs(t.__fmIds) do ply:SetFlexWeight(id, w) end
end

local function setup()
	applyCvars()
	if GAMEMODE and GAMEMODE.MouthMoveAnimation ~= fastMouth and not GAMEMODE.__fastMouth then
		GAMEMODE.__fastMouth = true
		GAMEMODE.MouthMoveAnimation = fastMouth -- weapon_ciga оборачивает это через 1 с после InitPostEntity
	end
end

hook.Add('Initialize', 'fastrp_perf', setup)
hook.Add('InitPostEntity', 'fastrp_perf', function()
	setup()
	timer.Simple(10, applyCvars)
	for _, e in ipairs(ents.GetAll()) do noshadow(e) end
end)
if GAMEMODE then setup() end -- перезагрузка файла

