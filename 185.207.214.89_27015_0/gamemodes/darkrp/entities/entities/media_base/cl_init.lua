-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/media_base/cl_init.lua
include'shared.lua'
cvar.Register'media_enable':SetDefault(true):AddMetadata('State', 'RPMenu'):AddMetadata('Menu', 'Медиа-Плеер')
cvar.Register'media_mute_when_unfocused':SetDefault(true):AddMetadata('State', 'RPMenu'):AddMetadata('Menu', 'Заглушить Медиа-Плеер при сворачивании игры')
cvar.Register'media_volume':SetDefault(0.37):AddMetadata('State', 'RPMenu'):AddMetadata('Menu', 'Медиа-Плеер звук'):AddMetadata('Type', 'number')
cvar.Register'media_quality':SetDefault('low')
cvar.Register'media_favs':SetDefault({})

function ENT:Think()
	local link = self:GetURL()
	local shouldplay = cvar.GetValue('media_enable') and (LocalPlayer():EyePos():Distance(self:GetPos()) < 400)
	if IsValid(self.Media) and (not link or not shouldplay) then
		self.Media:stop()
		self.Media = nil
	elseif shouldplay and (not IsValid(self.Media) or self.Media:getUrl() ~= link) then
		if IsValid(self.Media) then
			self.Media:stop()
			self.Media = nil
		end
		if (link ~= '') then
			local service = medialib.load('media').guessService(link)

			if service then
				local mediaclip = service:load(link, {
					use3D = true,
					ent3D = self
				})

				mediaclip:setVolume((system.HasFocus() and cvar.GetValue('media_volume') or ((not cvar.GetValue('media_mute_when_unfocused')) and cvar.GetValue('media_volume') or 0)))
				mediaclip:setQuality(cvar.GetValue('media_quality'))

				if (self:GetTime() ~= 0) then
					mediaclip:seek(CurTime() - self:GetStart())
				end

				mediaclip:play()
				self.Media = mediaclip
                self.MediaVolume = nil
			end
		end
	end
    if IsValid(self.Media) then
        local volume = cvar.GetValue('media_volume')
        if not system.HasFocus() and cvar.GetValue('media_mute_when_unfocused') then volume = 0 end
        if self.MediaVolume ~= volume then
            self.Media:setVolume(volume)
            self.MediaVolume = volume
        end
    end
end

function ENT:OnRemove()
	if IsValid(self.Media) then
		self.Media:stop()
	end
end

local color_bg = rp.col.Black
local color_text = rp.col.White

function ENT:DrawScreen(x, y, w, h)
	if IsValid(self.Media) then
		self.Media:draw(x, y, w, h)
	else
		draw.Box(x, y, w, h, color_bg)
		draw.SimpleText('Нет медиа. Нажмите кнопку «E» на проекторе / телевизоре.', 'DermaLarge', x + (w * .5), y + (h * .5), color_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local fr
local song
local ent
local text
local favs = cvar.GetValue('media_favs')


local function AddRow(p, l, n)
	if (not IsValid(p)) then return end -- menu got closed before the link info loaded
	local media = p:AddRow(n)

	media.DoClick = function(s)
		local m = ui.DermaMenu(self)

		m:AddOption('Play', function()
			if not IsValid(ent) then
				return
			end

			local link = song.Link
			if not ent.Links[link] then
				return
			end

			cmd.Run('playsong', ent:EntIndex(), link)
			song = nil
		end)

		m:Open()
		song = s
	end

	media.Link = l
	media.Name = n

	return media
end

net.Receive('rp.MediaMenu', function()
	if IsValid(fr) then
		fr:Close()
	end

	ent = net.ReadEntity()
	local w, h = ScrW() * .45, ScrH() * .4 + 35
	local play
	local save

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('Медиа плеер')
		self:SetSize(w, h)
		self:MakePopup()
		self:Center()
	end)


	local function buildrow(args)
		row = ui.Create('ui_listview', function(self, p)
			self:DockToFrame()
			self:SetSize(p:GetWide() - 10, p:GetTall() - 100)

			for k, v in pairs(ent.Links) do
				if args and !string.find(string.lower(v[1]), string.lower(args)) then print(string.find(v[1], args)) continue end
				AddRow(self, k, v[1])
				--print(k)
			end

		end, fr)
	end

	buildrow()

    local volume = vgui.Create('DNumSlider', fr)
    volume:SetPos(10, h - 65)
    volume:SetSize(w - 20, 25)
    volume:SetText('Громкость')
    volume:SetMinMax(0, 100)
    volume:SetDecimals(0)
    volume:SetValue(cvar.GetValue('media_volume') * 100)
    volume.OnValueChanged = function(_, value)
        cvar.SetValue('media_volume', value / 100)
    end

	text = ui.Create('DTextEntry', function(self, p)
		self:SetSize(p:GetWide() - 120, 25)
		self:SetPos(5, p:GetTall() - 30)

		function self:OnChange()
			if IsValid(row) then row:Remove() end

			buildrow(self:GetValue())
		end

	end, fr)

	stop = ui.Create('DButton', function(self, p)
		self:SetText('Стоп')
		self:SetSize(100, 25)
		self:SetPos(p:GetWide() - 110, p:GetTall() - 30)

		self.DoClick = function()
			if IsValid(ent) then
				cmd.Run('playsong', ent:EntIndex(), 'test')
				song = nil
			end
		end
	end, fr)

	//play = ui.Create('DButton', function(self, p)
	//	self:SetText('Пуск')
	//	self:SetSize(110, 25)
	//	self:SetPos(p:GetWide() - 170, p:GetTall() - 30)
//
	//	self.DoClick = function()
	//		if IsValid(ent) then
	//			RunConsoleCommand('playsong', ent:EntIndex(), text:GetValue() or song.Link)
	//			song = nil
	//		end
	//	end
//
	//	self.Think = function(self)
	//		if (not medialib.load('media').guessService(text:GetValue())) then
	//			self:SetDisabled(true)
	//		else
	//			self:SetDisabled(false)
	//		end
	//	end
	//end, fr)


end)

