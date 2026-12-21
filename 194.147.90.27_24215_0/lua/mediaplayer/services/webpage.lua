-- oink.industries
-- lua source: lua/mediaplayer/services/webpage.lua
















DEFINE_BASECLASS("mp_service_browser")

SERVICE.Name="Webpage"
SERVICE.Id="www"
SERVICE.Base="res"
SERVICE.Abstract=true

 do

 function SERVICE:OnBrowserReady(browser)
BaseClass.OnBrowserReady(self,browser)
browser:OpenURL(self.url)
end

 function SERVICE:IsMouseInputEnabled()
return IsValid(self.Browser)
end







end
