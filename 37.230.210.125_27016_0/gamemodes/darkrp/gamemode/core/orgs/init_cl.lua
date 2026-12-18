-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/orgs/init_cl.lua
--include('painter_cl.lua')
rp.orgs = rp.orgs or {}
rp.orgs.Banners = rp.orgs.Banners or {}
-- Теперь пиксели присылает игровой сервер (rp.OrgBannerData), клиент рисует их в render target.
rp.orgs.BannerMats = rp.orgs.BannerMats or {}
local bannerQueue = {}

local function bannerKey(orgName)
	return 'rp_orgbanner_' .. util.CRC(orgName)
end

local function bannerMaterial(orgName, dim)
	local key = bannerKey(orgName) .. '_' .. dim
	local m = rp.orgs.BannerMats[key]
	if m then return m end
	local rt = GetRenderTargetEx(key, dim, dim, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 1 + 4 + 8 + 256, 0, IMAGE_FORMAT_RGBA8888)
	local mat = CreateMaterial(key, 'UnlitGeneric', {
		['$basetexture'] = rt:GetName(),
		['$translucent'] = 1,
		['$vertexcolor'] = 1,
		['$vertexalpha'] = 1,
	})
	m = {rt = rt, mat = mat}
	rp.orgs.BannerMats[key] = m
	return m
end

net.Receive('rp.OrgBannerData', function()
	local orgName = net.ReadString()
	local dim = net.ReadUInt(8)
	if dim == 0 then
		rp.orgs.Banners[orgName] = 3
		timer.Simple(120, function() if rp.orgs.Banners[orgName] == 3 then rp.orgs.Banners[orgName] = nil end end)
		return
	end
	local len = net.ReadUInt(32)
	local raw = util.Decompress(net.ReadData(len) or '')
	if not raw or #raw < dim * dim * 3 then
		rp.orgs.Banners[orgName] = 3
		return
	end
	bannerQueue[#bannerQueue + 1] = {name = orgName, dim = dim, raw = raw}
end)

hook.Add('DrawOverlay', 'rp.OrgBannerRender', function()
	local job = table.remove(bannerQueue, 1)
	if not job then return end
	local m = bannerMaterial(job.name, job.dim)
	local raw, dim = job.raw, job.dim
	local byte = string.byte

	local clipped = DisableClipping(true)
	render.PushRenderTarget(m.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.SetWriteDepthToDestAlpha(false)
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start2D()
	draw.NoTexture()
	for x = 0, dim - 1 do
		local y = 0
		while y < dim do
			local p = (x * dim + y) * 3 + 1
			local r, g, b = byte(raw, p, p + 2)
			if r + g + b > 0 then
				-- склеиваем одинаковые пиксели столбца в один прямоугольник
				local y2 = y + 1
				while y2 < dim do
					local q = (x * dim + y2) * 3 + 1
					local r2, g2, b2 = byte(raw, q, q + 2)
					if r2 ~= r or g2 ~= g or b2 ~= b then break end
					y2 = y2 + 1
				end
				surface.SetDrawColor(r, g, b, 255)
				surface.DrawRect(x, y, 1, y2 - y)
				y = y2
			else
				y = y + 1
			end
		end
	end
	cam.End2D()
	render.OverrideAlphaWriteEnable(false)
	render.SetWriteDepthToDestAlpha(true)
	render.PopRenderTarget()
	DisableClipping(clipped)

	rp.orgs.BannerMats[job.name] = m.mat
	rp.orgs.Banners[job.name] = 2
end)

net('rp.OrgBannerInvalidate', function(len)
	local orgName = net.ReadString()
	for i = #bannerQueue, 1, -1 do
		if bannerQueue[i].name == orgName then table.remove(bannerQueue, i) end
	end
	rp.orgs.Banners[orgName] = nil
end)

function rp.orgs.GetBanner(orgName)
	local st = rp.orgs.Banners[orgName]
	if st == 2 then return rp.orgs.BannerMats[orgName] end
	if st == nil then rp.orgs.LoadBanner(orgName) end
end

function rp.orgs.LoadBanner(orgName)
	rp.orgs.Banners[orgName] = 1
	net.Start('rp.OrgBannerRequest')
	net.WriteString(orgName)
	net.SendToServer()
	-- нет ответа (лимит запросов) — повторим позже
	timer.Simple(15, function() if rp.orgs.Banners[orgName] == 1 then rp.orgs.Banners[orgName] = nil end end)
end
