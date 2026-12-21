-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stools/duplicator/arming.lua

local DUPE_SEND_SIZE=60000

 do





 local LastDupeArm=0
 concommand.Add("dupe_arm",function(ply,cmd,arg)

if!arg[ 1]then return end
 local dupeName=tostring(arg[ 1])

if LastDupeArm>CurTime()&&!game.SinglePlayer()then ply:ChatPrint("Please wait a second before trying to load another duplication!")return end
 LastDupeArm=CurTime()+1


 local res,msg=hook.Run("CanArmDupe",ply)
if res==false then ply:ChatPrint(msg||"Refusing to load dupe, server has blocked usage of the Duplicator tool!")return end


 local dupe=engine.OpenDupe(dupeName)
if!dupe then ply:ChatPrint("Error loading dupe.. (".. dupeName .. ")")return end

 local uncompressed=util.Decompress(dupe.data,5242880)
if!uncompressed then ply:ChatPrint("That dupe seems to be corrupted!")return end




 local length=dupe.data:len()
local parts=math.ceil(length/ DUPE_SEND_SIZE)

local start=0
 for i=1,parts do
 local endbyte=math.min(start+DUPE_SEND_SIZE,length)
local size=endbyte - start

 net.Start("ArmDupe")
net.WriteUInt(i,8)
net.WriteUInt(parts,8)

net.WriteUInt(size,32)
net.WriteData(dupe.data:sub(start+1,endbyte+1),size)
if i==parts then
 net.WriteString(dupeName:sub(1,128))
end
 net.SendToServer()

start=endbyte
 end

 end,nil,"Arm a dupe",{FCVAR_DONTRECORD})

end
