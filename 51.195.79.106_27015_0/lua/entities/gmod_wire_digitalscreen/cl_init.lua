-- oink.industries
-- lua source: lua/entities/gmod_wire_digitalscreen/cl_init.lua
include("shared.lua")

DEFINE_BASECLASS("base_wire_entity")

function ENT:SendData()
	net.Start("wire_interactiveprop_action")

	local data	= WireLib.GetInteractiveModel(self:GetModel()).widgets
	net.WriteEntity(self)
	for i=1, #data do
		net.WriteFloat(self.InteractiveData[i])
	end
	net.SendToServer()
end

function ENT:GetPanel()
	if not self.IsInteractive then return end
	local data	= WireLib.GetInteractiveModel(self:GetModel())
	return WireLib.GetInteractiveWidgetBody(self, data)
end


function ENT:AddButton(id,button)
	if not self.IsInteractive then return end
	self.Buttons[id] = button
end

function ENT:Initialize()
	self.Memory1 = {}
	self.Memory2 = {}

	self.InteractiveData = {}
	self.LastButtons = {}
	self.Buttons = {}
	local interactive_model = WireLib.GetInteractiveModel(self:GetModel())
	self.IsInteractive = false
	if interactive_model then
		self.IsInteractive = true
		for i=1, #WireLib.GetInteractiveModel(self:GetModel()).widgets do
			self.InteractiveData[i] = 0
		end
	end

	self.LastClk = true
	self.NewClk = true
	self.Memory1[1048575] = 1
	self.Memory2[1048575] = 1
	self.NeedRefresh = true
	self.IsClear = true
	self.ClearQueued = false
	self.RefreshPixels = {}
	self.DirtyPixels = {}
	self.RefreshRows = {}

	self.ScreenWidth = 32
	self.ScreenHeight = 32

	for i=1,self.ScreenHeight do
		self.RefreshRows[i] = i-1
	end

	--0..786431 - RGB data

	--1048569 - Color mode (0: RGBXXX; 1: R G B)
	--1048570 - Clear row
	--1048571 - Clear column
	--1048572 - Screen Height
	--1048573 - Screen Width
	--1048574 - Hardware Clear Screen
	--1048575 - CLK

	self.GPU = WireGPU(self)

	self.buffer = {}
	self.bufferBytes = 0

	WireLib.netRegister(self)
end

function ENT:OnRemove()
	self.GPU:Finalize()
	self.NeedRefresh = true
	BaseClass.OnRemove(self)
end

local function stringToNumber(index, str, bytes)
	local newpos = index+bytes
	local n = 0
	for j = newpos - 1, index, -1 do n = n * 256 + str:byte(j) end
	return n, newpos
end

local pixelbits = {3, 1, 3, 4, 1}
-- Server payload budget plus the trailing range terminator and final cell.
local maxPacketBytes = 32768 + 8
local maxBufferBytes = 128 * 1024
net.Receive("wire_digitalscreen", function()
	local ent = Entity(net.ReadUInt(16))

	if IsValid(ent) and ent.Memory1 and ent.Memory2 then
		local pixelbit = pixelbits[net.ReadUInt(5)]
		local len = net.ReadUInt(32)
		if not pixelbit then return end
		local datastr = util.Decompress(net.ReadData(len), maxPacketBytes)
		if datastr and #datastr >= 3 then
			ent:AddBuffer(datastr,pixelbit)
		end
	end
end)

function ENT:AddBuffer(datastr,pixelbit)
	if #datastr > maxPacketBytes then return end
	-- Make room without dropping deltas (especially clock and clear commands).
	while self.bufferBytes + #datastr > maxBufferBytes or #self.buffer >= 32 do
		self:ProcessBuffer()
	end
	self.buffer[#self.buffer+1] = {datastr=datastr,readIndex=1,pixelbit=pixelbit}
	self.bufferBytes = self.bufferBytes + #datastr
end
function ENT:ProcessBuffer(deadline)
	local packet = self.buffer[1]
	local str, pos = packet.datastr, packet.readIndex
	local addr, left = packet.address, packet.remaining or 0
	while pos <= #str do
		if left == 0 then
			if pos + 2 > #str then break end
			left, pos = stringToNumber(pos, str, 3)
			if left == 0 or pos + 2 > #str then break end
			addr, pos = stringToNumber(pos, str, 3)
			if addr + left > 1048577 then break end
		end

		local width = addr >= 1048500 and 2 or packet.pixelbit
		if pos + width - 1 > #str then break end
		local value
		value, pos = stringToNumber(pos, str, width)
		self:WriteCell(addr, value)
		addr, left = addr + 1, left - 1
		if deadline and SysTime() >= deadline then
			packet.readIndex, packet.address, packet.remaining = pos, addr, left
			return
		end
	end
	self.bufferBytes = self.bufferBytes - #str
	table.remove(self.buffer, 1)
end

function ENT:Think()
	if self.buffer[1] ~= nil then
		local maxtime = SysTime() + RealFrameTime() * 0.05 -- do more depending on client FPS. Higher fps = more work

		while SysTime() < maxtime and self.buffer[1] do
			self:ProcessBuffer(maxtime)
		end
	end

	self:NextThink(CurTime()+0.1)
	return true
end

function ENT:ReadCell(Address,value)
	Address = math.floor(Address)
	if Address < 0 then return nil end
	if Address >= 1048577 then return nil end

	return self.Memory2[Address]
end

function ENT:WriteCell(Address,value)
	Address = math.floor(Address)
	if Address < 0 then return false end
	if Address >= 1048577 then return false end

	if Address == 1048575 then
		self.NewClk = value ~= 0
	elseif Address < 1048500 then
		self.IsClear = false
	end

	if (self.NewClk) then
		self.Memory1[Address] = value -- visible buffer
		self.NeedRefresh = true
		local pixel = self.Memory1[1048569] == 1 and math.floor(Address / 3) or Address
		if Address < 1048500 and pixel < self.ScreenWidth * self.ScreenHeight and not self.DirtyPixels[pixel] then
			self.DirtyPixels[pixel] = true
			self.RefreshPixels[#self.RefreshPixels+1] = pixel
		end
	end
	self.Memory2[Address] = value -- invisible buffer

	if Address == 1048574 then -- Hardware Clear Screen
		local mem1,mem2 = {},{}
		for addr = 1048500,1048575 do
			mem1[addr] = self.Memory1[addr]
			mem2[addr] = self.Memory2[addr]
		end
		self.Memory1,self.Memory2 = mem1,mem2
		self.IsClear = true
		self.ClearQueued = true
		self.NeedRefresh = true
		self.RefreshRows = {}
		self.RefreshPixels = {}
		self.DirtyPixels = {}
	elseif Address == 1048572 then
		self.ScreenHeight = math.Clamp(value, 1, 512)
		if not self.IsClear then
			self.NeedRefresh = true
			for i = 1,self.ScreenHeight do
				self.RefreshRows[i] = i-1
			end
		end
	elseif Address == 1048573 then
		self.ScreenWidth = math.Clamp(value, 1, 512)
		if not self.IsClear then
			self.NeedRefresh = true
			for i = 1,self.ScreenHeight do
				self.RefreshRows[i] = i-1
			end
		end
	end

	if self.LastClk ~= self.NewClk then
		-- swap the memory if clock changes
		self.LastClk = self.NewClk
		self.Memory1 = table.Copy(self.Memory2)

		self.NeedRefresh = true
		for i=1,self.ScreenHeight do
			self.RefreshRows[i] = i-1
		end
	end
	return true
end

local transformcolor = {}
transformcolor[0] = function(c) -- RGBXXX
	local crgb = math.floor(c / 1000)
	local cgray = c - math.floor(c / 1000)*1000

	return cgray+28*math.fmod(math.floor(crgb / 100), 10), cgray+28*math.fmod(math.floor(crgb / 10), 10), cgray+28*math.fmod(crgb, 10)
end
transformcolor[2] = function(c) -- 24 bit mode
	return math.fmod(math.floor(c / 65536), 256), math.fmod(math.floor(c / 256), 256), math.fmod(c, 256)
end
transformcolor[3] = function(c) -- RRRGGGBBB
	return math.fmod(math.floor(c / 1e6), 1000), math.fmod(math.floor(c / 1e3), 1000), math.fmod(c, 1000)
end
transformcolor[4] = function(c) -- XXX
	return c, c, c
end

function ENT:RedrawPixel(a)
	if a >= self.ScreenWidth*self.ScreenHeight then return end

	local cr,cg,cb

	local x = a % self.ScreenWidth
	local y = math.floor(a / self.ScreenWidth)

	local colormode = self.Memory1[1048569] or 0

	if colormode == 1 then
		cr = self.Memory1[a*3  ] or 0
		cg = self.Memory1[a*3+1] or 0
		cb = self.Memory1[a*3+2] or 0
	else
		local c = self.Memory1[a] or 0
		cr, cg, cb = (transformcolor[colormode] or transformcolor[0])(c)
	end


	surface.SetDrawColor(cr,cg,cb,255)
	surface.DrawRect( x, y, 1, 1 )
end

function ENT:RedrawRow(y)
	if y >= self.ScreenHeight then return end
	local a = y*self.ScreenWidth

	local colormode = self.Memory1[1048569] or 0

	for x = 0,self.ScreenWidth-1 do
		local cr,cg,cb

		if (colormode == 1) then
			cr = self.Memory1[(a+x)*3  ] or 0
			cg = self.Memory1[(a+x)*3+1] or 0
			cb = self.Memory1[(a+x)*3+2] or 0
		else
			local c = self.Memory1[a+x] or 0
			cr, cg, cb = (transformcolor[colormode] or transformcolor[0])(c)
		end

		surface.SetDrawColor(cr,cg,cb,255)
		surface.DrawRect( x, y, 1, 1 )
	end
end

local VECTOR_1_1_1 = Vector(1, 1, 1)
function ENT:Draw(flags)
	self:DrawModel(flags)

	local tone = render.GetToneMappingScaleLinear()
	render.SetToneMappingScaleLinear(VECTOR_1_1_1)

	if self.NeedRefresh then
		self.NeedRefresh = false
		local maxtime = SysTime() + RealFrameTime() * 0.01

		self.GPU:RenderToGPU(function()
			local idx = 0

			if self.ClearQueued then
				surface.SetDrawColor(0,0,0,255)
				surface.DrawRect(0,0, 1024,1024)
				self.ClearQueued = false
			end

			if (#self.RefreshRows > 0) then
				idx = #self.RefreshRows
				while ((idx > 0) and (SysTime() < maxtime)) do
					self:RedrawRow(self.RefreshRows[idx])
					self.RefreshRows[idx] = nil
					idx = idx - 1
				end
			else
				idx = #self.RefreshPixels
				while ((idx > 0) and (SysTime() < maxtime)) do
					self:RedrawPixel(self.RefreshPixels[idx])
					self.DirtyPixels[self.RefreshPixels[idx]] = nil
					self.RefreshPixels[idx] = nil
					idx = idx - 1
				end
			end
			if #self.RefreshRows > 0 or #self.RefreshPixels > 0 then
				self.NeedRefresh = true
			end
		end)
	end

	self.GPU:Render(0,0,1024,1024,nil,-(1024-self.ScreenWidth)/1024,-(1024-self.ScreenHeight)/1024)
	render.SetToneMappingScaleLinear(tone)
	Wire_Render(self)
end

function ENT:IsTranslucent()
	return true
end

