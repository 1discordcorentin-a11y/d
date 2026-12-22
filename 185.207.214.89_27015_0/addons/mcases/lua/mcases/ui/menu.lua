-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/menu.lua
local pFrame
net.Receive("mCases_SendSpin", function()
	local iSpinTime = net.ReadUInt(6)
	local sLootId = net.ReadString()

	if IsValid(pFrame) then
		pFrame:Spin(iSpinTime, sLootId)
	end
end)

local tLastLoot = mCases.LastLoot or {}
net.Receive("mCases_SyncLastLoot", function()
	local iBytes = net.ReadUInt(32)
	local sCompressed = net.ReadData(iBytes)
	local sDecompressed = util.Decompress(sCompressed)

	tLastLoot = util.JSONToTable(sDecompressed)
	mCases.LastLoot = tLastLoot

	if IsValid(pFrame) then
		pFrame.LastLoot = tLastLoot
		pFrame:FillLastLoot()
	end
end)

local nextSync, syncDeadline
net.Receive("mCases_SyncFreeCases", function()
	local pl = LocalPlayer()
	if not IsValid(pl) then return end
	pl.MCasesFreeStatus = net.ReadInt(16)
	pl.MCasesFreeStamp = RealTime()
	if pl.MCasesFreeStatus > 0 then nextSync = pl.MCasesFreeStamp + pl.MCasesFreeStatus end
end)

local function openMenu()
	if IsValid(pFrame) then
		return
	end

	pFrame = vgui.Create("mCases_Frame")
	pFrame.LastLoot = tLastLoot
	nextSync = 0
	syncDeadline = RealTime() + 10
end

net.Receive("mCases_Menu", openMenu)

local f2Down = false
hook.Add("Think", "mCases_Bind", function()
	local down = input.IsKeyDown(KEY_F2)
	local pressed = down and not f2Down
	f2Down = down

	if not pressed and not IsValid(pFrame) then return end
	local pLocalPlayer = LocalPlayer()
	if not IsValid(pLocalPlayer) then return end

	if pressed and not IsValid(pFrame) then
		local tTrace = pLocalPlayer:GetEyeTrace()
		local eDoor = tTrace.Entity
		local eHitPos = tTrace.HitPos

		local vPos = pLocalPlayer:GetPos()
		if (IsValid(eDoor) and eDoor:IsDoor() and eDoor:GetPropertyInfo()) and (eHitPos:DistToSqr(vPos) < 22500) then
			return
		end

		openMenu()
	end

	if not IsValid(pFrame) then return end

	local now = RealTime()
	if now < nextSync then return end
	if util.NetworkStringToID("mCases_SyncFreeCases") == 0 then
		nextSync = now < syncDeadline and now + 0.25 or math.huge
		return
	end

	local status = pLocalPlayer.MCasesFreeStatus
	nextSync = now + (status and status > 0 and math.min(60, status) or 10)
	net.Start("mCases_SyncFreeCases")
	net.SendToServer()
end)

