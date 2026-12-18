-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/entities/mayor_money/cl_init.lua
include( "shared.lua" )

surface.CreateFont("MAYOR_FontHeader", {
	font = "Trebuchet MS", 
	size = 68, 
	weight = 1000
})

surface.CreateFont("MAYOR_FundsLarge", {
	font = "Trebuchet MS", 
	size = 38, 
	weight = 900
})

surface.CreateFont("MAYOR_FundsLarger", {
	font = "Trebuchet MS", 
	size = 44, 
	weight = 1000
})

surface.CreateFont("MAYOR_TextLarge", {
	font = "Trebuchet MS", 
	size = 27, 
	weight = 650
})

function ENT:Initialize()
end

net.Receive( "MAYOR_RestartCooldown", function( length, ply )
	local cooldowntime = net.ReadDouble()
	LocalPlayer().FundsCooldown = CurTime() + cooldowntime
end )

net.Receive( "MAYOR_KillCooldown", function( length, ply ) 
	LocalPlayer().FundsCooldown = 0
end )

net.Receive( "MAYOR_RestartCountdown", function( length, ply )
	local countdowntime = net.ReadDouble()
	LocalPlayer().FundsCountdown = CurTime() + countdowntime
end )

net.Receive( "MAYOR_KillCountdown", function( length, ply ) 
	LocalPlayer().FundsCountdown = 0
end )

function ENT:Draw()
	self:DrawModel()
	if not self:GetAttachment( 1 ) then return end 
	local ang = self:GetAttachment( 1 ).Ang
	local pos = self:GetAttachment( 1 ).Pos
	ang:RotateAroundAxis(ang:Forward(), 90)

	local MayorFunds = nw.GetGlobal( "MAYOR_Money" )
	local CurrentRobber = nw.GetGlobal( "MAYOR_CurrentRobber" )

    local postop = self:GetPos() + Vector(10,10,0) + Vector( 0, 0, 1 ) * math.sin( CurTime() * 2 ) * 2
	local PlayersAngle = LocalPlayer():GetAngles()
	local angtop = Angle( 0, PlayersAngle.y - 180, 0 )
	
	angtop:RotateAroundAxis( angtop:Right(), -90 )
	angtop:RotateAroundAxis( angtop:Up(), 90 )
		
	cam.Start3D2D(postop, angtop, 0.11)
		if LocalPlayer().FundsCooldown and LocalPlayer().FundsCooldown > CurTime() then
			draw.SimpleTextOutlined("Задержка", "MAYOR_FundsLarger", 0, -500, ADVMayor.Design.TopText, 1, 1, 2.1, ADVMayor.Design.TopTextBoarder)
			draw.SimpleTextOutlined(string.ToMinutesSeconds(math.Round(LocalPlayer().FundsCooldown - CurTime())), "MAYOR_FundsLarge", 0, -460, ADVMayor.Design.BottomText, 1, 1, 2.1, ADVMayor.Design.BottomTextBoarder)
		end
		if LocalPlayer().FundsCountdown and LocalPlayer().FundsCountdown > CurTime() then
			draw.SimpleTextOutlined("Ограбление", "MAYOR_FundsLarger", 0, -500, ADVMayor.Design.TopText, 1, 1, 2.1, ADVMayor.Design.TopTextBoarder)
			draw.SimpleTextOutlined(string.ToMinutesSeconds(math.Round(LocalPlayer().FundsCountdown - CurTime())), "MAYOR_FundsLarge", 0, -460, ADVMayor.Design.BottomText, 1, 1, 2.1, ADVMayor.Design.BottomTextBoarder)	
		end
		draw.SimpleTextOutlined("Казна города", "MAYOR_FontHeader", 0, -600, Color( 255, 136, 0, 230), 1, 1, 3, Color( 0, 0, 0, 230))
		draw.SimpleTextOutlined( "".. DarkRP.formatMoney( MayorFunds ), "MAYOR_FundsLarge", 0, -550, ADVMayor.Design.FundsAmount, 1, 1, 2.3, ADVMayor.Design.FundsAmountBoarder )

    cam.End3D2D()
end
