-- oink.industries
-- lua source: lua/includes/util/model_database.lua








local DatabasedModels={}

if!sql.TableExists("modelinfo")then

 sql.Query([[CREATE TABLE IF NOT EXISTS modelinfo ( name TEXT NOT NULL PRIMARY KEY,
														poseparams INTEGER,
														numsequences INTEGER,
														numattachments INTEGER,
														numbonecontrollers INTEGER,
														numskins INTEGER,
														size INTEGER );]])

end






function OnModelLoaded(ModelName,NumPoseParams,NumSeq,NumAttachments,NumBoneControllers,NumSkins,Size)

local ModelName=string.lower(string.gsub(ModelName,"\\","/"))
ModelName="models/".. ModelName


 if DatabasedModels[ ModelName]then return end
 DatabasedModels[ ModelName]=true



 if!sql.TableExists("modelinfo")then return end

 local safeModelName=SQLStr(ModelName)





sql.Query("DELETE FROM modelinfo WHERE name = "..safeModelName)
sql.Query(Format([[INSERT INTO modelinfo ( name,
												poseparams,
												numsequences,
												numattachments,
												numbonecontrollers,
												numskins,
												size )

												VALUES

												( %s, %i, %i, %i, %i, %i, %i ) ]],

safeModelName,
NumPoseParams,
NumSeq,
NumAttachments,
NumBoneControllers,
NumSkins,
Size
))











end





function NumModelSkins(ModelName)

local ModelName=string.lower(ModelName)
local safeModelName=SQLStr(ModelName)
local num=sql.QueryValue("SELECT numskins FROM modelinfo WHERE name = ".. safeModelName)
if num==nil then return 0 end

 return tonumber(num)||0

end
