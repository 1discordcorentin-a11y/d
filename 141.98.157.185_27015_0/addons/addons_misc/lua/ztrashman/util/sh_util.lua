-- oink.industries
-- lua source: addons/addons_misc/lua/ztrashman/util/sh_util.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

ztm = ztm or {}
ztm.util = ztm.util or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

function ztm.Print(msg)
	print("[Zero´s Trashman] " .. msg)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789370

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112

if (CLIENT) then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

	// Checks if the entity did not got drawn for certain amount of time and call update functions for visuals
	function ztm.util.UpdateEntityVisuals(ent)
		if zclib.util.InDistance(LocalPlayer():GetPos(), ent:GetPos(), 1000) then

			local curDraw = CurTime()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347

			if ent.LastDraw == nil then
				ent.LastDraw = CurTime()
			end

			if ent.LastDraw < (curDraw - 1) then
				//print("Entity: " .. ent:EntIndex() .. " , Call UpdateVisuals() at " .. math.Round(CurTime()))

				ent:UpdateVisuals()
			end

			ent.LastDraw = curDraw
		end
	end
end

