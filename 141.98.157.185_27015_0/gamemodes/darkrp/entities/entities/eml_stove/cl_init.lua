-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/eml_stove/cl_init.lua
include("shared.lua");
 
local laser = Material("cable/redlaser")
function ENT:Draw()
        self:DrawModel();
       
        local pos = self:GetPos()
        local ang = self:GetAngles()
       
        ang:RotateAroundAxis(ang:Up(), 90);
        ang:RotateAroundAxis(ang:Forward(), 90);
 
        if LocalPlayer():GetPos():Distance(self:GetPos()) < 250 then
                render.SetMaterial(laser)
                render.DrawBeam(self:GetPos()+(self:GetUp()*20)+(self:GetForward()*2.8)+(self:GetRight()*11.5), self:GetPos()+(self:GetUp()*24)+(self:GetForward()*2.8)+(self:GetRight()*11.5), 1, 1, 1, Color(255, 0, 0, 0));
                render.DrawBeam(self:GetPos()+(self:GetUp()*20)+(self:GetForward()*2.8)+(self:GetRight()*-11.2), self:GetPos()+(self:GetUp()*24)+(self:GetForward()*2.8)+(self:GetRight()*-11.2), 1, 1, 1, Color(255, 0, 0, 0));
                render.DrawBeam(self:GetPos()+(self:GetUp()*20)+(self:GetForward()*-9.8)+(self:GetRight()*-11.2), self:GetPos()+(self:GetUp()*24)+(self:GetForward()*-9.8)+(self:GetRight()*-11.2), 1, 1, 1, Color(255, 0, 0, 0));
                render.DrawBeam(self:GetPos()+(self:GetUp()*20)+(self:GetForward()*-9.8)+(self:GetRight()*11.5), self:GetPos()+(self:GetUp()*24)+(self:GetForward()*-9.8)+(self:GetRight()*11.5), 1, 1, 1, Color(255, 0, 0, 0));               
               
                cam.Start3D2D(pos+ang:Up()*14.5, ang, 0.1)
                        surface.SetDrawColor(Color(0, 0, 0, 200));
                        surface.DrawRect(-215, -51, 194, 20)
                        surface.SetDrawColor(EML_Stove_IndicatorColor);
                        surface.DrawRect(-213, -50, math.Round((self:GetGas() *190)/self.MaxGas), 18)
                        draw.SimpleTextOutlined(math.Round((self:GetGas() *100)/self.MaxGas).."%", "methFont1", -211, -48, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT, 1, Color(25, 25, 25, 200));
                cam.End3D2D()
        end
end
