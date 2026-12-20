-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/realistic_police/sh_rpt_config.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

Realistic_Police = Realistic_Police or {}
Realistic_Police.PlateConfig = Realistic_Police.PlateConfig or {}
Realistic_Police.Application = Realistic_Police.Application or {}
Realistic_Police.PlateVehicle = Realistic_Police.PlateVehicle or {}
Realistic_Police.FiningPolice = Realistic_Police.FiningPolice or {}
Realistic_Police.Trunk = Realistic_Police.Trunk or {}
Realistic_Police.TrunkPosition = Realistic_Police.TrunkPosition or {}
 
-----------------------------------------------------------------------------
---------------------------- Main Configuration------------------------------
-----------------------------------------------------------------------------

Realistic_Police.Lang = "fr" -- You can choose fr , en , tr , cn 

Realistic_Police.DefaultJob = true -- Default Job Activate/Desactivate (Camera Repairer )

Realistic_Police.TrunkSystem = true -- Do you want to use the trunk system ? 

Realistic_Police.KeyOpenTablet = KEY_I -- Key for open the tablet into a vehicle  

Realistic_Police.WantedMessage = "Wanted By the Computer" -- Message when you wanted someone with the computer 

Realistic_Police.StungunAmmo = 40 -- Stungun ammo

Realistic_Police.DisableWantedButton = false -- Do you want to disable wanted button

Realistic_Police.CanConfiscateWeapon = true -- If the functionality for confiscate is activate or desactivate

Realistic_Police.UseDefaultArrest = false -- use the default DarkRP arrest system 

Realistic_Police.UseDarkRPNotify = false -- if you want to use the darkrp notification

Realistic_Police.CameraUpdateRate = 0.2 -- Update rate to optimise camera

Realistic_Police.SetModelWhenJail = false -- Set the model when the player is in jail

-- Set the model when the player is in jail
Realistic_Police.ModelWhenJail = { 
    "models/smalls_civilians/pack2/male/hoodie_jeans/male_01_hoodiejeans_pm.mdl",
}

Realistic_Police.AdminRank = { -- Rank Admin 
    ["superadmin"] = true,
    ["admin"] = true, 
}

Realistic_Police.OpenComputer = { -- Which job can open the computer 
    ["Policier"] = true,
    ["Citizen"] = false, 
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38

Realistic_Police.PoliceVehicle = { -- Police Vehicle
    ["sierratdm"] = true,
    ["Chevrolet Tahoe - RAID"] = true, 
}

Realistic_Police.TrunkPosition["Chevrolet Tahoe - RAID"] = {
    ["Pos"] = Vector(0,0,0),
    ["Ang"] = Angle(0,0,0),
}

-----------------------------------------------------------------------------
------------------------- Computer Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.MaxReport = 5 -- Max report per persson

Realistic_Police.MaxCriminalRecord = 30 -- Max Criminal Record per persson 

Realistic_Police.Application[1] = { -- Unique Id 
    ["Name"] = "Internet", -- Name of the Application 
    ["Materials"] = Material("rpt_internet.png"), -- Material of the Application 
    ["Function"] = Realistic_Police.FireFox, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[2] = { -- Unique Id 
    ["Name"] = "Camera", -- Name of the Application 
    ["Materials"] = Material("rpt_cctv.png"), -- Material of the Application    
    ["Function"] = Realistic_Police.Camera, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[3] = { -- Unique Id 
    ["Name"] = "Criminal Record", -- Name of the Application 
    ["Materials"] = Material("rpt_law.png"), -- Material of the Application 
    ["Function"] = Realistic_Police.CriminalRecord, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[4] = { -- Unique Id
    ["Name"] = "Report Menu", -- Name of the Application 
    ["Materials"] = Material("rpt_cloud.png"), -- Material of the Application   
    ["Function"] = Realistic_Police.ReportMenu, -- Function application 
    ["Type"] = "police",  
}

Realistic_Police.Application[5] = { -- Unique Id 
    ["Name"] = "List Report", -- Name of the Application 
    ["Materials"] = Material("rpt_documents.png"), -- Material of the Application  
    ["Function"] = Realistic_Police.ListReport, -- Function Application 
    ["Type"] = "police",   
}

Realistic_Police.Application[6] = { -- Unique Id 
    ["Name"] = "License Plate", -- Name of the Application  
    ["Materials"] = Material("rpt_listreport.png"), -- Material of the Application  
    ["Function"] = Realistic_Police.License, -- Function Application 
    ["Type"] = "police",  
}

Realistic_Police.Application[7] = { -- Unique Id 
    ["Name"] = "Computer CMD", -- Name of the Application  
    ["Materials"] = Material("rpt_cmd.png"), -- Material of the Application  
    ["Function"] = Realistic_Police.Cmd, -- Function Application  
    ["Type"] = "hacker", 
}

-----------------------------------------------------------------------------
--------------------------- Plate Configuration------------------------------
-----------------------------------------------------------------------------

Realistic_Police.PlateActivate = true -- If Module plate is activate

Realistic_Police.LangagePlate = "eu" -- You can choose eu or us

Realistic_Police.PlateConfig["us"] = { 
    ["Image"] = Material("rpt_plate_us.png"), -- Background of the plate 
    ["ImageServer"] = nil, -- Image server or Image of the department 
    ["TextColor"] = Color(24, 55, 66), -- Color Text of the plate 
    ["Country"] = "ARIZONA", -- Country Name 
    ["CountryPos"] = {2, 5}, -- The pos of the text 
    ["CountryColor"] = Color(26, 134, 185), -- Color of the country text 
    ["Department"] = "",  
    ["PlatePos"] = {2, 1.5}, -- Plate Pos 
    ["PlateText"] = false, -- AABCDAA
}

Realistic_Police.PlateConfig["eu"] = { 
    ["Image"] = Material("rpt_plate_eu.png"), -- Background of the plate  
    ["ImageServer"] = Material("rpt_department_eu.png"), -- Image server or Image of the department 
    ["TextColor"] = Color(0, 0, 0, 255), -- Color Text of the plate 
    ["Country"] = "F", -- Country Name 
    ["CountryPos"] = {1.065, 1.4}, -- The pos of the text 
    ["CountryColor"] = Color(255, 255, 255), -- Color of the country text 
    ["Department"] = "77", -- Department 
    ["PlatePos"] = {2, 2}, -- Plate Pos 
    ["PlateText"] = true, -- AA-BCD-AA
}

Realistic_Police.PlateVehicle["crsk_alfaromeo_8cspider"] = "us" 

--Realistic_Police.PlateVehicle["class"] = "nameplate"

-----------------------------------------------------------------------------
---------------------------- Trunk Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.KeyForOpenTrunk = KEY_E -- https://wiki.facepunch.com/gmod/Enums/KEY

Realistic_Police.KeyTrunkHUD = true -- Activate/desactivate the hud of the vehicle 

Realistic_Police.CanOpenTrunk = {
    ["Policier"] = true, 
    ["Civil Protection Chief"] = true, 
}

Realistic_Police.VehiclePoliceTrunk = {
    ["Airboat"] = true, 
    ["Jeep"] = true, 
}

Realistic_Police.MaxPropsTrunk = 10 -- Max props trunk 

Realistic_Police.Trunk["models/props_wasteland/barricade002a.mdl"] = {
    ["GhostPos"] = Vector(0,0,35),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_wasteland/barricade001a.mdl"] = {
    ["GhostPos"] = Vector(0,0,30),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_junk/TrafficCone001a.mdl"] = {
    ["GhostPos"] = Vector(0,0,16),
    ["GhostAngle"] = Vector(0,0,0),
}

Realistic_Police.Trunk["models/props_c17/streetsign004f.mdl"] = {
    ["GhostPos"] = Vector(0,0,12),
    ["GhostAngle"] = Vector(0,0,0),
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

Realistic_Police.Trunk["models/props_c17/streetsign001c.mdl"] = {
    ["GhostPos"] = Vector(0,0,12),
    ["GhostAngle"] = Vector(0,0,0),
}

-----------------------------------------------------------------------------
-------------------------- HandCuff Configuration----------------------------
-----------------------------------------------------------------------------

Realistic_Police.MaxDay = 10 -- Max Jail Day 

Realistic_Police.DayEqual = 60 -- 1 day = 60 Seconds 

Realistic_Police.PriceDay = 5000 -- Price to pay with the bailer per day 

Realistic_Police.JailerName = "Mettre en prison" -- Jailer Name 

Realistic_Police.BailerName = "Payer une caution" -- Bailer Name 

Realistic_Police.SurrenderKey = KEY_T -- The key for surrender 

Realistic_Police.SurrenderInfoKey = "T" -- The Key 

Realistic_Police.SurrenderActivate = true 

Realistic_Police.CanCuff = { -- Job which can arrest someone
    ["Policier"] = true,
    ["Citizen"] = false, 
}
 
Realistic_Police.CantBeCuff = { -- Job which can't be cuff
    ["Policier"] = false,
    ["Citizen"] = false, 
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0ac1303276eb2ecb75b2cc404b27ca3e7a42ac865721061dd7a7545c2af2ab46

Realistic_Police.CantConfiscate = { -- Job which can't be cuff
    ["gmod_tool"] = true,
    ["weapon_physgun"] = true, 
    ["gmod_camera"] = true, 
    ["weapon_physcannon"] = true, 
    ["weapon_rpt_cuffed"] = true, 
}

-----------------------------------------------------------------------------
-------------------------- Stungun Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.CantBeStun = { -- Job which can't be cuff
    ["Policier"] = true,
    ["Citizen"] = false, 
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

-----------------------------------------------------------------------------
--------------------------- Camera Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.CameraHealth = 50 -- Health of the Camera 

Realistic_Police.CameraRestart = 60 -- Camera restart when they don't have humans for repair 

Realistic_Police.CameraRepairTimer = 10 -- Time to repair the camera 10s 

Realistic_Police.CameraBrokeHud = true -- If when a camera was broken the Camera Worker have a Popup on his screen 

Realistic_Police.CameraBroke = true -- if camera broke sometime when a camera repairer is present on the server 

Realistic_Police.DisableBrokeCamera = false -- If you want to disable the broke camera system

Realistic_Police.CameraWorker = { -- Job which can repair the camera 
    ["Camera Repairer"] = true,
    ["Citizen"] = false, 
}

Realistic_Police.CameraGiveMoney = 500 -- Money give when a player repair a camera 

-----------------------------------------------------------------------------
--------------------------- Report Configuration-----------------------------
-----------------------------------------------------------------------------

Realistic_Police.JobDeleteReport = { -- Which job can delete Report 
    ["Policier"] = true,
    ["Citizen"] = false, 
}

Realistic_Police.JobEditReport = { -- Which job can create / edit report 
    ["Policier"] = true,
    ["Citizen"] = false, 
}

-----------------------------------------------------------------------------
------------------------ Criminal Record Configuration ----------------------
-----------------------------------------------------------------------------

Realistic_Police.JobDeleteRecord = { -- Which job can delete Criminal Record
    ["Policier"] = true,
    ["Citizen"] = false, 
}

Realistic_Police.JobEditRecord = { -- Which job can create / edit Criminal Record  
    ["Policier"] = true,
    ["Citizen"] = false, 
}

-----------------------------------------------------------------------------
---------------------------- Fining System ----------------------------------
-----------------------------------------------------------------------------

Realistic_Police.PlayerWanted = true -- if the player is wanted when he doesn't pay the fine 

Realistic_Police.PourcentPay = 10 -- The amount pourcent which are give when the player pay the fine 

Realistic_Police.MaxPenalty = 2 -- Maxe Penalty on the same player 

Realistic_Police.JobCanAddFine = { -- Which job can add fine
    ["Policier"] = true,
    ["Citizen"] = false, 
}

Realistic_Police.JobCantHaveFine = { -- Which job can't receive fine 
    ["Policier"] = true,
    ["Civil Protection Chief"] = true, 
}

Realistic_Police.VehicleCantHaveFine = { -- Which vehicle can't receive fine 
    ["lam_reventon_lw"] = false,
    ["sierratdm"] = true, 
}

Realistic_Police.FiningPolice[1] = { 
    ["Name"] = "Voyeurism", -- Unique Name is require 
    ["Price"] = 1000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a44959cdfc90fd50eb394e27e47f1a3ee73aa3103c6127417360e260f42f9bc

Realistic_Police.FiningPolice[2] = { 
    ["Name"] = "Prank Calls", -- Unique Name is require 
    ["Price"] = 1500,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[3] = { 
    ["Name"] = "Resisting Arrest", -- Unique Name is require 
    ["Price"] = 2500,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[4] = { 
    ["Name"] = "Refusing to listen", -- Unique Name is require 
    ["Price"] = 1000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[5] = { 
    ["Name"] = "Helping a suspect", -- Unique Name is require 
    ["Price"] = 5000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[6] = { 
    ["Name"] = "Swearing/Unpleasant Talk", -- Unique Name is require 
    ["Price"] = 500,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[7] = { 
    ["Name"] = "Prostitution", -- Unique Name is require 
    ["Price"] = 1000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[8] = { 
    ["Name"] = "Vandalism", -- Unique Name is require 
    ["Price"] = 2000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[9] = { 
    ["Name"] = "Cannabis Possession", -- Unique Name is require 
    ["Price"] = 2000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[10] = { 
    ["Name"] = "Violent Disorder", -- Unique Name is require  
    ["Price"] = 2000,
    ["Vehicle"] = false, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[11] = { 
    ["Name"] = "Using a vehicle with defective brakes", -- Unique Name is require 
    ["Price"] = 500,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[12] = { 
    ["Name"] = "Using a vehicle with defective steering", -- Unique Name is require 
    ["Price"] = 750,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[13] = { 
    ["Name"] = "Play street offences", -- Unique Name is require 
    ["Price"] = 1000,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[14] = { 
    ["Name"] = "Exceeding speed limit", -- Unique Name is require 
    ["Price"] = 250,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[15] = { 
    ["Name"] = "Failing to stop after an accident", -- Unique Name is require 
    ["Price"] = 600,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[16] = { 
    ["Name"] = "defective brakes", -- Unique Name is require 
    ["Price"] = 1200,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[17] = { 
    ["Name"] = "Undefined speed limit offence", -- Unique Name is require 
    ["Price"] = 1500,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[18] = {  
    ["Name"] = "Aggravated taking of a vehicle", -- Unique Name is require 
    ["Price"] = 700,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

Realistic_Police.FiningPolice[19] = { 
    ["Name"] = "Undefined speed limit offence", -- Unique Name is require 
    ["Price"] = 160,
    ["Vehicle"] = true, 
    ["Category"] = "General",
}

-----------------------------------------------------------------------------
--------------------------- Hacking System ----------------------------------
-----------------------------------------------------------------------------

Realistic_Police.NameOs = "PULSE" -- The name of the os 

Realistic_Police.ResolveHack = 120 -- Time which the computer will be repair 

Realistic_Police.WordCount = 10 -- How many word the people have to write for hack the computer

Realistic_Police.HackerJob = { -- Which are not able to use the computer without hack the computer 
    ["Citizen"] = true, 
    ["Hobo"] = true, 
}

Realistic_Police.WordHack = { -- Random Word for hack the computer 
    "run.hack.exe",
    "police.access.hack",
    "rootip64",
    "delete.password", 
    "password.breaker", 
    "run.database.sql", 
    "delete.access", 
    "recompil", 
    "connect.police.system", 
    "datacompil", 
    "username", 
    "mysqlbreaker", 
    "camera.exe",
    "criminal.record.exe",
    "deleteusergroup",
    "license.plate.exe",
    "cameracitizen.exe", 
    "loaddatapublic",
    "internet.exe",
    "reportmenu.exe",
    "listreport.exe",
}

-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
-----------------------------------------------------------------------------
 

