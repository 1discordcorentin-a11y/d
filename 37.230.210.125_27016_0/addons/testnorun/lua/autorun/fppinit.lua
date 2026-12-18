-- oink.industries
-- lua source: addons/testnorun/lua/autorun/fppinit.lua
if SERVER then
    AddCSLuaFile()

    include("config/mysql.lua")
    include("libraries/mysqlite/mysqlite.lua")
    include("antimultirun/server/norun.lua")

    if FPP_MySQLConfig and FPP_MySQLConfig.EnableMySQL then
        hook.Add("DatabaseInitialized", "FPP Init")
        MySQLite.connectToMySQL(FPP_MySQLConfig.Host, FPP_MySQLConfig.Username, FPP_MySQLConfig.Password, FPP_MySQLConfig.Database_name, FPP_MySQLConfig.Database_port)
    end
end

