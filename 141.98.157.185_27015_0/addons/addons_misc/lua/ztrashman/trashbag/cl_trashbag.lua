-- oink.industries
-- lua source: addons/addons_misc/lua/ztrashman/trashbag/cl_trashbag.lua
/*
    Addon id: 28ddc61a-392d-42d6-8fb0-ed07a8920d3c
    Version: v1.6.3 (stable)
*/

if SERVER then return end
ztm = ztm or {}
ztm.Trashbag = ztm.Trashbag or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3c6fc4ae65f575076dcad00fc576cd60eebc097717b6fd358bec03f56b5d78e4

function ztm.Trashbag.Initialize(Trashbag)
    zclib.EntityTracker.Add(Trashbag)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 6ee24d9f89202d6c9f38908ca57f18fd4ab8bab43cdac519ca13422ce9acd112
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

function ztm.Trashbag.Draw(Trashbag)
    if zclib.Convar.Get("zclib_cl_drawui") == 1 and zclib.util.InDistance(LocalPlayer():GetPos(), Trashbag:GetPos(), 300) and ztm.Player.IsTrashman(LocalPlayer()) then
        ztm.HUD.DrawTrash(Trashbag:GetTrash(),Trashbag:GetPos() + Vector(0, 0, 35))
    end
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197970789347


function ztm.Trashbag.OnRemove(Trashbag)
    ztm.Effects.Trash(Trashbag:GetPos())
    ztm.Effects.Trash(Trashbag:GetPos())
    ztm.Effects.Trash(Trashbag:GetPos())
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1e8fa7f3e26d39acce50cebc3315e1384e6657f4579f29db5a2c05ee91e42c90

