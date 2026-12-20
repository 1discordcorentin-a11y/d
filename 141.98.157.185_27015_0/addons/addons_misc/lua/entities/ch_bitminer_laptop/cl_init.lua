-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_bitminer_laptop/cl_init.lua
include( "shared.lua" )

--[[
	VARS
--]]
local rgb_col
local power_btn_col
local health_bar_clr
local temp_bar_clr
local battery_bar_clr

-- Store output lines so it scrolls over time
ENT.ConsoleLines = ENT.ConsoleLines or {}
ENT.LastConsoleUpdate = 0

function ENT:DrawTranslucent()
	self:DrawModel()
	
	local ply = LocalPlayer()
	
	-- Distance check
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_Bitminers.Config.DistanceTo3D2D then
		return
	end
	
	local pos = self:GetPos()
	local ang = self:GetAngles()
	
	ang:RotateAroundAxis( ang:Forward(), 90 )
	ang:RotateAroundAxis( ang:Right(), -90 )
	ang:RotateAroundAxis( ang:Forward(), -8.7 )
	
	pos = pos + self:GetUp() * 11.75 + self:GetForward() * -2.02 + self:GetRight() * 8.85

	if ( EyePos() - pos ):Dot( ang:Up() ) < 0 then
		return
	end

	local tr = self:WorldToLocal( ply:GetEyeTrace().HitPos )
	
	local bitcoin_rate = CH_Bitminers.Config.BitcoinRate
	local cur_time = CurTime()

	cam.Start3D2D( pos, ang, 0.0075 )
		if not self:GetIsMining() and self:GetHasPower() then
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2360, 1290 )
			
			if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.power_btn_one, CH_Bitminers.Config.LaptopScreenPositions.power_btn_two ) then
				if self:GetHasPower() then
					power_btn_col = CH_Bitminers.Colors.GreenButton
				end
			else
				power_btn_col = color_white
			end
			
			surface.SetDrawColor( power_btn_col )
			surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
			surface.DrawTexturedRect( 785, 250, 750, 750 )
		elseif self:GetHasPower() and ( self.HackingCountdown and self.HackingCountdown > cur_time ) then
			-- IS BEING HACKED
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
			surface.DrawRect( 0, 0, 2360, 1290 )

			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.HackingIcon )
			surface.DrawTexturedRect( 830, 125, 700, 700 )
			
			-- Moving rect & text
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 430, 950, 1500, 200 )
			
			surface.SetDrawColor( CH_Bitminers.Colors.GrayAlpha )
			surface.DrawRect( 430, 950, ( self.HackingCountdown - cur_time ) * ( 1500 / CH_Bitminers_DLC.Config.BitminerHackingTime ), 200 )
			
			draw.DrawText( "HACKING BITMINER", "CH_Bitminers_Font_Size85", 1180, 970, color_white, TEXT_ALIGN_CENTER )
			draw.DrawText( string.ToMinutesSeconds( math.Round( self.HackingCountdown - cur_time ) ), "CH_Bitminers_Font_Size85", 1180, 1040, color_white, TEXT_ALIGN_CENTER )
		elseif self:GetHasPower() and ply:GetEyeTrace().Entity != self then
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2360, 1290 )

			draw.SimpleText( math.Round( self:GetBitcoinsMined() / CH_Bitminers.Config.LaptopMaxBitcoinsMined * 100, 1 ) .."% Mined", "CH_Bitminers_Font_Size110", 1180, 590, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		elseif self:GetHasPower() then
			--Background for 76561197970789347
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2360, 1290 )
			
			-- DRAW BITCOINS MINED IN CAPACITY
			-- Outline
			draw.RoundedBox( 8, 100, 100, 1000, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 100 + 2, 100 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.HealthIcon )
			surface.DrawTexturedRect( 130, 130, 90, 90 )
			
			-- Text
			local calc_mined_perc = math.Round( self:GetBitcoinsMined() / CH_Bitminers.Config.LaptopMaxBitcoinsMined * 100, 1 )
			
			draw.SimpleText( "CAPACITY", "CH_Bitminers_Font_Size85", 100, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( calc_mined_perc .."%", "CH_Bitminers_Font_Size65", 1080, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing capacity
			draw.RoundedBox( 8, 250, 150, 680, 50, CH_Bitminers.Colors.GrayAlpha )

			if calc_mined_perc >= 75 then
				health_bar_clr = CH_Bitminers.Colors.Red
			elseif calc_mined_perc >= 50 then
				health_bar_clr = CH_Bitminers.Colors.Orange
			else
				health_bar_clr =  CH_Bitminers.Colors.Green
			end
			
			draw.RoundedBox( 8, 250, 150, math.Clamp( calc_mined_perc * 6.8, 0, 680 ), 50, health_bar_clr )
			
			-- DRAW MINING TERMINAL
			-- Outline
			draw.RoundedBox( 8, 100, 370, 1000, 420, color_black )
		
			-- Front
			draw.RoundedBox( 8, 100 + 2, 370 + 2, 1000 - 4, 420 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Text
			draw.SimpleText( "CONSOLE", "CH_Bitminers_Font_Size85", 100, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			
			-- CONSOLE
			-- Add new fake console lines
			if not self.NextConsoleUpdate or cur_time >= self.NextConsoleUpdate then
				self.LastConsoleUpdate = cur_time
				self.NextConsoleUpdate = cur_time + math.random( CH_Bitminers.Config.LaptopConsoleUpdateInterval[1], CH_Bitminers.Config.LaptopConsoleUpdateInterval[2] )

				local messages = {
					"> Mining block... %.8f BTC found",
					"> Connecting to blockchain node...",
					"> Hash rate: " .. math.random( 100, 600 ) .. " MH/s",
					"> Block confirmed. Reward received.",
					"> Synchronizing wallet...",
					"> New transaction added to mempool",
					"> Difficulty adjusted to " .. math.random( 50000, 80000 ),
					"> Verifying block integrity...",
					"> Broadcasting new block to peers...",
					"> Node latency: " .. math.random( 20, 90 ) .. "ms",
					"> Uploading block data to network...",
					"> Mining thread #1 active...",
					"> Mining thread #2 active...",
					"> Wallet balance updated.",
					"> RPC handshake successful.",
					"> Received new job from pool.",
					"> GPU temperature: " .. self:GetTemperature() .. "°C",
					"> Power usage: " .. math.random( 120, 320 ) .. "W",
					"> Submitting share...",
					"> Share accepted!",
					"> Share rejected (stale)",
					"> Reconnecting to node...",
					"> Validating transaction signatures...",
					"> Network difficulty: " .. math.random( 60000, 95000 ),
					"> Estimated time to block: " .. math.random( 2, 8 ) .. " min",
					"> New peer connected: " .. math.random( 32, 255 ) .. "." .. math.random( 0, 255 ) .. "." .. math.random( 0, 255 ) .. "." .. math.random( 0, 255 ),
					"> Block height: " .. math.random( 800000, 1000000 ),
					"> Received reward confirmation.",
					"> Updating local ledger...",
					"> Wallet sync: " .. math.random( 90, 100 ) .. "%",
					"> Fetching current BTC/USD rate...",
					"> BTC/USD: $" .. bitcoin_rate,
					"> Allocating new memory buffer...",
					"> Compiling new hash target...",
					"> GPU fan speed: " .. math.random( 45, 90 ) .. "%",
					"> Job queue size: " .. math.random( 1, 6 ),
					"> Connection stable.",
					"> Network peers: " .. math.random( 8, 25 ),
					"> Sending heartbeat to pool...",
					"> Session uptime: " .. math.random( 10, 360 ) .. " min",
					"> Block candidate submitted to network.",
					"> Hashrate stabilized.",
					"> Fetching peer statistics...",
					"> Backup pool standby: enabled.",
					"> Pool ping: " .. math.random( 20, 70 ) .. " ms",
					"> Verifying payout address...",
					"> Transaction broadcast complete.",
					"> Wallet file encrypted successfully.",
					"> New difficulty target received.",
					"> Checking DAG integrity...",
					"> GPU overclock profile loaded.",
					"> Block validation succeeded.",
					"> Stratum connection alive.",
					"> Auto-tuning miner threads...",
					"> Received payout from pool.",
				}

				table.insert( self.ConsoleLines, messages[ math.random( #messages ) ] )

				-- Limit number of lines (so it scrolls)
				if #self.ConsoleLines > 9 then
					table.remove( self.ConsoleLines, 1 )
				end
			end

			-- Text
			local y = 410
			for _, line in ipairs( self.ConsoleLines ) do
				draw.SimpleText( line, "CH_Bitminers_Font_Size60", 130, y, CH_Bitminers.Colors.ConsoleGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				y = y + 40
			end

			-- Blinking cursor
			if math.sin( CurTime() * 5 ) > 0 then
				draw.SimpleText( "_", "CH_Bitminers_Font_Size60", 130, y - 10, CH_Bitminers.Colors.ConsoleGreen, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			end

			-- WITHDRAW BUTTON
			-- Outline
			draw.RoundedBox( 8, 100, 910, 1000, 300, color_black )
		
			-- Front
			draw.RoundedBox( 8, 100 + 2, 910 + 2, 1000 - 4, 300 - 4, CH_Bitminers.Colors.GrayBG )
			
			if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.withdraw_one, CH_Bitminers.Config.LaptopScreenPositions.withdraw_two ) then
				-- Outline
				draw.RoundedBox( 8, 150, 1060, 900, 120, color_black )
		
				-- Front
				draw.RoundedBox( 8, 150 + 2, 1060 + 2, 900 - 4, 120 - 4, CH_Bitminers.Colors.GreenButtonHover )
			else
				-- Outline
				draw.RoundedBox( 8, 150, 1060, 900, 120, color_black )
		
				-- Front
				draw.RoundedBox( 8, 150 + 2, 1060 + 2, 900 - 4, 120 - 4, CH_Bitminers.Colors.GreenButton )
			end
			
			if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
				draw.SimpleText( "Take ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Name, "CH_Bitminers_Font_Size85", 605, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				draw.SimpleText( math.Round( self:GetBitcoinsMined(), 3 ) .. " ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency, "CH_Bitminers_Font_Size110", 605, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				if CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ] then
					local crypto_price = CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Price
					draw.SimpleText( "1 ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency .." = ".. DarkRP.formatMoney( crypto_price ), "CH_Bitminers_Font_Size60", 605, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			else
				draw.SimpleText( "Sell Bitcoins (" ..math.Round( self:GetBitcoinsMined(), 3 ) .." BTC)", "CH_Bitminers_Font_Size75", 605, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				draw.SimpleText( "1 BTC = "..DarkRP.formatMoney( bitcoin_rate ), "CH_Bitminers_Font_Size60", 605, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				if bitcoin_rate then
					draw.SimpleText( DarkRP.formatMoney( math.Round( self:GetBitcoinsMined() * bitcoin_rate ) ), "CH_Bitminers_Font_Size110", 605, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end
			
			
			-- HEALTH
			-- Outline
			draw.RoundedBox( 8, 1270, 100, 1000, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1270 + 2, 100 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.MinerIcon )
			surface.DrawTexturedRect( 1300, 130, 90, 90 )
			
			local calc_health = math.Round( self:Health() / self:GetMaxHealth() * 100 )
			
			draw.SimpleText( "LAPTOP HEALTH", "CH_Bitminers_Font_Size85", 1270, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( calc_health .."%", "CH_Bitminers_Font_Size65", 2250, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing health
			draw.RoundedBox( 8, 1420, 150, 680, 50, CH_Bitminers.Colors.GrayAlpha )
			
			if self:Health() >= ( self:GetMaxHealth() / 1.3 ) then
				health_bar_clr = CH_Bitminers.Colors.Green
			elseif self:Health() >= ( self:GetMaxHealth() / 2 ) then
				health_bar_clr = CH_Bitminers.Colors.Orange
			else
				health_bar_clr =  CH_Bitminers.Colors.Red
			end
			
			draw.RoundedBox( 8, 1420, 150, math.Clamp( calc_health * 6.8, 0, 680 ), 50, health_bar_clr )
			
			-- TEMPERATURE
			-- Outline
			draw.RoundedBox( 8, 1270, 370, 1000, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1270 + 2, 370 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.TemperatureIcon )
			surface.DrawTexturedRect( 1300, 400, 90, 90 )
			
			draw.SimpleText( "TEMPERATURE", "CH_Bitminers_Font_Size85", 1270, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( math.Round( self:GetTemperature(), 1 ) .."°", "CH_Bitminers_Font_Size65", 2250, 445, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			if self:GetTemperature() <= 33 then
				temp_bar_clr = CH_Bitminers.Colors.Green
			elseif self:GetTemperature() <= 66 then
				temp_bar_clr = CH_Bitminers.Colors.Orange
			elseif self:GetTemperature() <= 100 then
				temp_bar_clr =  CH_Bitminers.Colors.Red
			end
			
			-- Rect showing temp
			draw.RoundedBox( 8, 1420, 420, 680, 50, CH_Bitminers.Colors.GrayAlpha )

			draw.RoundedBox( 8, 1420, 420, self:GetTemperature() * 6.8, 50, temp_bar_clr )
			
			
			--BATTERY LEVEL
			-- Outline
			draw.RoundedBox( 8, 1270, 640, 1000, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1270 + 2, 640 + 2, 1000 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.PowerIcon )
			surface.DrawTexturedRect( 1300, 670, 90, 90 )
			
			local calc_battery = math.Round( self:GetBatteryCapacity() / 100 * 100, 1 )
			
			draw.SimpleText( "BATTERY CAPACITY", "CH_Bitminers_Font_Size85", 1270, 590, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( calc_battery .."%", "CH_Bitminers_Font_Size65", 2250, 715, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing battery capacity
			draw.RoundedBox( 8, 1420, 690, 680, 50, CH_Bitminers.Colors.GrayAlpha )
			
			if calc_battery >= 70 then
				battery_bar_clr = CH_Bitminers.Colors.Green
			elseif calc_battery >= 35 then
				battery_bar_clr = CH_Bitminers.Colors.Orange
			else
				battery_bar_clr =  CH_Bitminers.Colors.Red
			end
			
			draw.RoundedBox( 8, 1420, 690, math.Clamp( calc_battery * 6.8, 0, 680 ), 50, battery_bar_clr )

			
			-- KEYBOARD BUTTON
			if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.rgb_btn_one, CH_Bitminers.Config.LaptopScreenPositions.rgb_btn_two ) then
				if self:GetRGBInstalled() then
					rgb_col = self:GetRGBEnabled() and Color( 100 + math.sin(cur_time*2)*50, 0, 0, 255 ) or color_white
				else
					rgb_col = CH_Bitminers.Colors.GrayAlpha
				end
			else
				if self:GetRGBInstalled() then
					rgb_col = self:GetRGBEnabled() and Color( 100 + math.sin(cur_time*2)*50, 0, 0, 255 ) or color_white
				else
					rgb_col = CH_Bitminers.Colors.GrayAlpha
				end
			end
			
			-- Outline
			draw.RoundedBox( 64, 1270, 1030, 180, 180, color_black )
		
			-- Front
			draw.RoundedBox( 64, 1270 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )

			surface.SetDrawColor( rgb_col )
			surface.SetMaterial( CH_Bitminers.Materials.KeyboardIcon )
			surface.DrawTexturedRect( 1285, 1045, 150, 150, 0 )

			-- POWER BUTTON
			-- Outline
			draw.RoundedBox( 64, 1550, 1030, 180, 180, color_black )
		
			-- Front
			draw.RoundedBox( 64, 1550 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )
			
			if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.power_btn_small_one, CH_Bitminers.Config.LaptopScreenPositions.power_btn_small_two ) then
				power_btn_col = CH_Bitminers.Colors.Red
			else
				power_btn_col = color_white
			end

			surface.SetDrawColor( power_btn_col )
			surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
			surface.DrawTexturedRect( 1565, 1045, 150, 150 )

			-- LOCK/UNLOCK BUTTON
			-- Outline
			draw.RoundedBox( 64, 1820, 1030, 180, 180, color_black )
	
			-- Front
			draw.RoundedBox( 64, 1820 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )
		
			surface.SetDrawColor( color_white )
			if self:GetIsHacked() then
				surface.SetMaterial( CH_Bitminers.Materials.UnlockIcon )
			else
				surface.SetMaterial( CH_Bitminers.Materials.LockIcon )
			end
			surface.DrawTexturedRect( 1847.5, 1050, 130, 130 )

			-- Draw current mined coin based on Cryptos if extension is enabled
			-- Outline
			draw.RoundedBox( 64, 2090, 1030, 180, 180, color_black )
			
			-- Front
			draw.RoundedBox( 64, 2090 + 2, 1030 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )
			
			if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
				surface.SetMaterial( CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Icon )
			else
				surface.SetMaterial( CH_Bitminers.Materials.BTCIcon )
			end
			surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )
			
			if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.change_mined_crypto_btn_one, CH_Bitminers.Config.LaptopScreenPositions.change_mined_crypto_btn_two ) then
				surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )
				surface.DrawTexturedRect( 2107.5, 1045, 150, 150 )
			else
				surface.DrawTexturedRectRotated( 2180, 1120, 150, 150, cur_time * 100 )
			end
			
			if CH_Bitminers.Config.EnableBitminerSell then
				-- SELL BUTTON
				-- Outline
				draw.RoundedBox( 64, 1820, 820, 180, 180, color_black )
		
				-- Front
				draw.RoundedBox( 64, 1820 + 2, 820 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )
				
				if tr:WithinAABox( CH_Bitminers.Config.LaptopScreenPositions.sell_btn_one, CH_Bitminers.Config.LaptopScreenPositions.sell_btn_two ) then
					surface.SetDrawColor( CH_Bitminers.Colors.Green )
				else
					surface.SetDrawColor( color_white )
				end
				
				surface.SetMaterial( CH_Bitminers.Materials.SellIcon )
				surface.DrawTexturedRect( 1835, 832.5, 150, 150 )
			end

			-- DECIBEL BUTTON
			-- Outline
			draw.RoundedBox( 64, 2090, 820, 180, 180, color_black )
	
			-- Front
			draw.RoundedBox( 64, 2090 + 2, 820 + 2, 180 - 4, 180 - 4, CH_Bitminers.Colors.GrayBG )
			
			draw.SimpleText( self:GetDecibel().. "dB", "CH_Bitminers_Font_Size50", 2180, 860, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.DecibelIcon )
			surface.DrawTexturedRect( 2130, 885, 100, 100 )
		end
	cam.End3D2D()

end
