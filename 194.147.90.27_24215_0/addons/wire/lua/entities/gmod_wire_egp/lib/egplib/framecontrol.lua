-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp/lib/egplib/framecontrol.lua




local EGP=EGP

EGP.Frames=WireLib.RegisterPlayerTable()
EGP.FrameCounts=WireLib.RegisterPlayerTable()

function EGP:SaveFrame(ply,Ent,index)
if!EGP.Frames[ply]then EGP.Frames[ply]={}end
 if!EGP.FrameCounts[ply]then EGP.FrameCounts[ply]=0 end
 if EGP.FrameCounts[ply]>256&&(!EGP.Frames[ply][index])then return false end
 if!EGP.Frames[ply][index]then EGP.FrameCounts[ply]=EGP.FrameCounts[ply]+1 end
 EGP.Frames[ply][index]=table.Copy(Ent.RenderTable)
return true
end

function EGP:LoadFrame(ply,Ent,index)
if!EGP.Frames[ply]then EGP.Frames[ply]={}return false end



 do
 local frame=EGP.Frames[ply][index]

if!frame then return false end
 Ent.RenderTable=table.Copy(frame)
Ent:EGP_Update()
end
end
