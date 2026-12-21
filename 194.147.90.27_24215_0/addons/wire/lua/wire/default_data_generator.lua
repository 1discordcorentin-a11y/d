-- oink.industries
-- lua source: addons/wire/lua/wire/default_data_generator.lua

local function RecursivelyGenerateFolder(path)
local files,dirs=file.Find(path .. "*","GAME")
local subpath=string.sub(path,13,nil)
file.CreateDir(subpath)

for _,filename in ipairs(files)do
 local filepath=path .. filename
 file.Write(subpath .. filename,file.Read(filepath,"GAME"))
end

 for _,dir in ipairs(dirs)do
 RecursivelyGenerateFolder(path .. dir .. "/")
end
end

function WireLib.GenerateDefaultData()

RecursivelyGenerateFolder("data_static/expression2/")
RecursivelyGenerateFolder("data_static/fpgachip/")
RecursivelyGenerateFolder("data_static/cpuchip/")
RecursivelyGenerateFolder("data_static/gpuchip/")
RecursivelyGenerateFolder("data_static/spuchip/")
RecursivelyGenerateFolder("data_static/soundlists/")
end


local DataVersion=3

if cookie.GetNumber("wire_data_version",0)<DataVersion then
 cookie.Set("wire_data_version",tostring(DataVersion))
WireLib.GenerateDefaultData()
end

concommand.Add("wire_generate_data_files",function(ply)

WireLib.GenerateDefaultData()
end)
