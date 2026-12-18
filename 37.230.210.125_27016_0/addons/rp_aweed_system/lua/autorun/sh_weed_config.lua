-- oink.industries
-- lua source: addons/rp_aweed_system/lua/autorun/sh_weed_config.lua

WEED_CONFIG = {}

--Only enable this in case gonzo asks it
WEED_CONFIG.Debug = false

WEED_CONFIG.Tablet = {TEAM_DEALER}

//Beeper price
WEED_CONFIG.BeeperPrice = 300

//How many weed does give a vial
WEED_CONFIG.VialAmount = 15

//Destroyable? greater than 0 to make stuff destroyable
WEED_CONFIG.ItemsHealth = 50

//Seconds between taking battery
WEED_CONFIG.LampDrain = 5

//How many water do we loss
WEED_CONFIG.WaterLoss = {1,5}
//Every time weed grows, we have a chance to loss water, what's that chance
WEED_CONFIG.WaterLossChance = 70
//Waterizer power
WEED_CONFIG.WaterEffectiveness = 3

//How many seconds until tank gets 1%
WEED_CONFIG.WaterSourceSpeed = 0.25
//How many buckets can you load
WEED_CONFIG.WaterSourceBuckets = 50

//Charger reload rate
WEED_CONFIG.ReloadRate = 1

//Provider's tablet price
WEED_CONFIG.TabletPrice = 300

//Weed can purchase?
WEED_CONFIG.WeedPurchase = true

//Weed price -> Quantity
WEED_CONFIG.QuantityPrice = 0.75
//Weed price -> Quality
WEED_CONFIG.QualityPrice = 2
//Wweed price -> Sell
WEED_CONFIG.SellingPrice = 0.75

//Demo mode, no health and ultra fast growing
WEED_CONFIG.Demo = false

timer.Simple(1,function()

//Jobs that CANT use this dealer
WEED_CONFIG.AvoidJobs = {TEAM_POLICE,TEAM_CHEFPOLICE}

//Jobs that CAN use this dealer, leave it blank so everyone can use it
WEED_CONFIG.AbleJobs = {}

//Give sniffers to the following jobs
--WEED_CONFIG.Sniffers = {TEAM_ADMIN}

//Use group data?
WEED_CONFIG.UseGroupData = true

//Groups data, {groupname,how many pots according every element players can have}
WEED_CONFIG.GroupData = {["user"]=2,["vip"]=3,["trainee"]=3,["helper"]=3,["dmoderator"]=3,["moderator"]=3,["dadmin"]=4,["sadmind"]=4,["sponsor"]=4,["admin"]=4,["stadmin"]=4,["operator"]=4,["superadmin"]=4,["globaladmin"]=4,["sudoroot"]=5,["root"]=5}
--WEED_CONFIG.GroupData = {user=2,helper=2,vip=4,admin=4,stadmin=4,operator=4,sponsor=6,superadmin=6,globaladmin=6,sudoroot=6,root=4}

//Custom function to check
//If this is true, we'll override jobs check
WEED_CONFIG.GoesFirst = true
//Custom function to run
WEED_CONFIG.Check = function(s,ply)
  return false //Replace this to true in case you want to let everyone that's not on the avoidjobs list to use this
end

//Can use dealer
function WEED_CONFIG:CanDeal(ply)
  if(self.GoesFirst) then
    if(self:Check(ply)) then
      return true
    end
  end
  if(table.HasValue(self.AvoidJobs,ply:Team())) then
    return false
  end
  if(table.HasValue(self.AbleJobs,ply:Team()) || #self.AbleJobs == 0) then
    return true
  end
  return self:Check(ply)
end


end)

function _weedDebug(txt)
    if(WEED_CONFIG.Debug) then
        if(!file.Exists("weed_debug.txt","DATA")) then
            file.Write("weed_debug.txt","DEBUG FILE")
        end
        file.Append("weed_debug.txt",txt.."\n")
    end
end

