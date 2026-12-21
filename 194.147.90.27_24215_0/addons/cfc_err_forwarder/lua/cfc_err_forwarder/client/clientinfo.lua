-- oink.industries
-- lua source: addons/cfc_err_forwarder/lua/cfc_err_forwarder/client/clientinfo.lua
local systemOS=system.IsWindows()&&"windows"||system.IsLinux()&&"linux"||system.IsOSX()&&"osx"||"unknown"
CreateConVar("cfc_err_forwarder_os",systemOS,{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
CreateConVar("cfc_err_forwarder_branch",BRANCH,{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
CreateConVar("cfc_err_forwarder_country",system.GetCountry(),{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
CreateConVar("cfc_err_forwarder_gmodversion",VERSIONSTR,{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
CreateConVar("cfc_err_forwarder_arch",jit.arch,{FCVAR_CHEAT,FCVAR_PROTECTED,FCVAR_USERINFO})
