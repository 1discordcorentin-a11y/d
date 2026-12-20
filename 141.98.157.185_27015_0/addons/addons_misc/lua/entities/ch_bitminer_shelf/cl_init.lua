-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_bitminer_shelf/cl_init.lua
include( "shared.lua" )

--[[
	VARS
--]]
local mat_rgb_btn
local rgb_col
local power_btn_col
local health_bar_clr
local stress_bar_clr
local temp_bar_clr
local crash_blue = Color( 0, 162, 237 )

--[[
	CIRCLES
--]]
local back_circle_capacity = CH_Bitminers.UTIL_CreateCircle( 290, 715, 180, 80, 360, 150 ) -- Back circle
local front_circle_capacity = CH_Bitminers.UTIL_CreateCircle( 290, 715, 180, 40, 360, 130 ) -- Front circle

local back_circle_watts = CH_Bitminers.UTIL_CreateCircle( 765, 715, 180, 80, 360, 150 ) -- Back circle
local front_circle_watts = CH_Bitminers.UTIL_CreateCircle( 765, 715, 180, 40, 360, 130 ) -- Front circle

function ENT:DrawTranslucent()
	self:DrawModel()
	
	local ply = LocalPlayer()
	
	-- Distance check
	if ply:GetPos():DistToSqr( self:GetPos() ) >= CH_Bitminers.Config.ShelfScreenDrawDistance then
		return
	end
	
	local att = self:GetAttachment( 1 )
	local pos = att.Pos
	local ang = att.Ang

	if ( EyePos() - pos ):Dot( ang:Up() ) < 0 then
		return
	end

	local tr = self:WorldToLocal( ply:GetEyeTrace().HitPos )
	
	local bitcoin_rate = CH_Bitminers.Config.BitcoinRate
	local cur_time = CurTime()

	if self:GetCrashed() and self:GetHasPower() then
		cam.Start3D2D( pos, ang, 0.05 )
			surface.SetDrawColor( crash_blue )
			surface.DrawRect( 0, 0, 429, 255 )

			draw.SimpleText( ":(", "dank_ui.large", 214.5, 100, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( "Restart required.", "dank_ui.medium", 214.5, 160, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		cam.End3D2D()

		return
	end

	cam.Start3D2D( pos, ang, 0.01 )
		if not self:GetIsMining() and self:GetHasPower() then
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2145, 1275 )
			
			if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.power_btn_one, CH_Bitminers.Config.ScreenPositions.power_btn_two ) then
				if self:GetHasPower() then
					power_btn_col = CH_Bitminers.Colors.GreenButton
				end
			else
				power_btn_col = color_white
			end
			
			surface.SetDrawColor( power_btn_col )
			surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
			surface.DrawTexturedRect( 700, 250, 750, 750 )
		elseif self:GetHasPower() and ( self.HackingCountdown and self.HackingCountdown > cur_time ) then
			-- IS BEING HACKED
			surface.SetDrawColor( CH_Bitminers.Colors.Green )
			surface.DrawRect( 0, 0, 2145, 1275 )

			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.HackingIcon )
			surface.DrawTexturedRect( 722.5, 125, 700, 700 )
			
			-- Moving rect & text
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 322.5, 950, 1500, 200 )
			
			surface.SetDrawColor( CH_Bitminers.Colors.GrayAlpha )
			surface.DrawRect( 322.5, 950, ( self.HackingCountdown - cur_time ) * ( 1500 / CH_Bitminers_DLC.Config.BitminerHackingTime ), 200 )
			
			draw.DrawText( "HACKING BITMINER", "CH_Bitminers_Font_Size85", 1072.5, 970, color_white, TEXT_ALIGN_CENTER )
			draw.DrawText( string.ToMinutesSeconds( math.Round( self.HackingCountdown - cur_time ) ), "CH_Bitminers_Font_Size85", 1072.5, 1040, color_white, TEXT_ALIGN_CENTER )
		elseif self:GetHasPower() and ply:GetEyeTrace().Entity != self then
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2145, 1275 )

			draw.SimpleText( math.Round( self:GetBitcoinsMined() / CH_Bitminers.Config.MaxBitcoinsMined * 100, 1 ) .."% Mined", "CH_Bitminers_Font_Size110", 1072.5, 570, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

			if self:GetWattsGenerated() < math.min( self:GetWattsRequired(), 15 * CH_Bitminers.Config.WattsRequiredPerMiner ) then
				surface.SetDrawColor( Color( 255, 255, 255, 150 * math.abs( math.sin( cur_time * 1.5 ) ) ) )
				surface.SetMaterial( CH_Bitminers.Materials.LowBattery )
				surface.DrawTexturedRect( 972.5, 700, 200, 200 )
			end
		elseif self:GetHasPower() then
			--Background for 76561197970789347
			surface.SetDrawColor( CH_Bitminers.Colors.BG )
			surface.DrawRect( 0, 0, 2145, 1275 )
			
			-- DRAW HEALTH
			-- Outline
			draw.RoundedBox( 8, 70, 100, 900, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 70 + 2, 100 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.HealthIcon )
			surface.DrawTexturedRect( 100, 130, 90, 90 )
			
			-- Text
			local calc_health = math.Round( self:Health() / self:GetMaxHealth() * 100 )
			
			draw.SimpleText( "MINER HEALTH", "CH_Bitminers_Font_Size85", 70, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( calc_health .."%", "CH_Bitminers_Font_Size65", 950, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing health
			draw.RoundedBox( 8, 220, 150, 600, 50, CH_Bitminers.Colors.GrayAlpha )

			if self:Health() >= ( self:GetMaxHealth() / 1.3 ) then
				health_bar_clr = CH_Bitminers.Colors.Green
			elseif self:Health() >= ( self:GetMaxHealth() / 2 ) then
				health_bar_clr = CH_Bitminers.Colors.Orange
			else
				health_bar_clr =  CH_Bitminers.Colors.Red
			end
			
			draw.RoundedBox( 8, 220, 150, math.Clamp( calc_health * 6, 0, 600 ), 50, health_bar_clr )
			
			-- DRAW STRESS
			-- Outline
			draw.RoundedBox( 8, 70, 370, 900, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 70 + 2, 370 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.StressIcon )
			surface.DrawTexturedRect( 100, 400, 90, 90 )
			
			-- Text
			local calc_stress = math.Round( self:GetStressDamage() / CH_Bitminers.Config.BurnoutStressPointMax * 100 )
			
			draw.SimpleText( "MINER STRESS", "CH_Bitminers_Font_Size85", 70, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( calc_stress .."%", "CH_Bitminers_Font_Size65", 950, 445, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing stress
			draw.RoundedBox( 8, 220, 420, 600, 50, CH_Bitminers.Colors.GrayAlpha )

			if calc_stress <= 40 then
				stress_bar_clr = CH_Bitminers.Colors.Green
			elseif calc_stress <= 70 then
				stress_bar_clr = CH_Bitminers.Colors.Orange
			else
				stress_bar_clr =  CH_Bitminers.Colors.Red
			end
			
			draw.RoundedBox( 8, 220, 420, math.Clamp( calc_stress * 6, 0, 600 ), 50, stress_bar_clr )
			
			-- DRAW CAPACITY
			CH_Bitminers.UTIL_DrawCircle( back_circle_capacity, CH_Bitminers.Colors.GrayBG ) -- Back circle
			
			local mined_bitcoins_degrees = math.Clamp( math.floor( 361 * self:GetBitcoinsMined() / CH_Bitminers.Config.MaxBitcoinsMined ), 0, 361 )
			if self.CapacityCircleDeg != mined_bitcoins_degrees then
				self.CapacityCircleDeg = mined_bitcoins_degrees
				self.CapacityCircle = CH_Bitminers.UTIL_CreateCircle( 290, 715, 180, 80, mined_bitcoins_degrees, 150 ) -- Money circle
			end
			CH_Bitminers.UTIL_DrawCircle( self.CapacityCircle, CH_Bitminers.Colors.GMSBlue ) -- Money circle
			
			CH_Bitminers.UTIL_DrawCircle( front_circle_capacity, CH_Bitminers.Colors.BG ) -- Front circle

			draw.SimpleText( "Mined", "CH_Bitminers_Font_Size60", 290, 640, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( math.Round( self:GetBitcoinsMined() / CH_Bitminers.Config.MaxBitcoinsMined * 100, 1 ) .."%", "CH_Bitminers_Font_Size75", 290, 700, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			draw.SimpleText( math.Round( self:GetBitcoinsMined(), 3 ) .." / ".. CH_Bitminers.Config.MaxBitcoinsMined, "CH_Bitminers_Font_Size50", 290, 760, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			-- DRAW WATTS
			CH_Bitminers.UTIL_DrawCircle( back_circle_watts, CH_Bitminers.Colors.GrayBG ) -- Back circle
			
			local watts_generated_degrees = math.Clamp( math.floor( 361 * self:GetWattsGenerated() / self:GetWattsRequired() ), 0, 361 )
			if self.WattsCircleDeg != watts_generated_degrees then
				self.WattsCircleDeg = watts_generated_degrees
				self.WattsCircle = CH_Bitminers.UTIL_CreateCircle( 765, 715, 180, 80, watts_generated_degrees, 150 ) -- Money circle
			end
			CH_Bitminers.UTIL_DrawCircle( self.WattsCircle, CH_Bitminers.Colors.GMSBlue ) -- Money circle
			
			CH_Bitminers.UTIL_DrawCircle( front_circle_watts, CH_Bitminers.Colors.BG ) -- Front circle
			
			draw.SimpleText( "Watts", "CH_Bitminers_Font_Size60", 770, 640, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.Comma( math.Round( self:GetWattsGenerated() ) ), "CH_Bitminers_Font_Size50", 770, 685, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			draw.SimpleText( "Required", "CH_Bitminers_Font_Size60", 770, 740, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( string.Comma( math.Round( self:GetWattsRequired() ) ), "CH_Bitminers_Font_Size50", 770, 785, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			-- WITHDRAW BUTTON
			-- Outline
			draw.RoundedBox( 8, 70, 910, 900, 300, color_black )
		
			-- Front
			draw.RoundedBox( 8, 70 + 2, 910 + 2, 900 - 4, 300 - 4, CH_Bitminers.Colors.GrayBG )
			
			if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.withdraw_one, CH_Bitminers.Config.ScreenPositions.withdraw_two ) then
				-- Outline
				draw.RoundedBox( 8, 120, 1060, 800, 120, color_black )
		
				-- Front
				draw.RoundedBox( 8, 120 + 2, 1060 + 2, 800 - 4, 120 - 4, CH_Bitminers.Colors.GreenButtonHover )
			else
				-- Outline
				draw.RoundedBox( 8, 120, 1060, 800, 120, color_black )
		
				-- Front
				draw.RoundedBox( 8, 120 + 2, 1060 + 2, 800 - 4, 120 - 4, CH_Bitminers.Colors.GreenButton )
			end
			
			if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
				draw.SimpleText( "Take ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Name, "CH_Bitminers_Font_Size85", 525, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				draw.SimpleText( math.Round( self:GetBitcoinsMined(), 3 ) .. " ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency, "CH_Bitminers_Font_Size110", 525, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				if CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ] then
					local crypto_price = CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Price
					draw.SimpleText( "1 ".. CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Currency .." = ".. DarkRP.formatMoney( crypto_price ), "CH_Bitminers_Font_Size60", 525, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			else
				draw.SimpleText( "Sell Bitcoins (" ..math.Round( self:GetBitcoinsMined(), 3 ) .." BTC)", "CH_Bitminers_Font_Size75", 525, 960, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				draw.SimpleText( "1 BTC = "..DarkRP.formatMoney( bitcoin_rate ), "CH_Bitminers_Font_Size60", 525, 1020, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				
				if bitcoin_rate then
					draw.SimpleText( DarkRP.formatMoney( math.Round( self:GetBitcoinsMined() * bitcoin_rate ) ), "CH_Bitminers_Font_Size110", 525, 1120, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
				end
			end

			-- BITMINERS
			-- Outline
			draw.RoundedBox( 8, 1170, 100, 900, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1170 + 2, 100 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.MinerIcon )
			surface.DrawTexturedRect( 1200, 130, 90, 90 )
			
			draw.SimpleText( "MINERS", "CH_Bitminers_Font_Size85", 1170, 50, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( self:GetMinersInstalled() .." / ".. self:GetMinersAllowed(), "CH_Bitminers_Font_Size65", 2050, 175, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing amount of bitminers
			draw.RoundedBox( 8, 1320, 150, 600, 50, CH_Bitminers.Colors.GrayAlpha )

			local multiple_rate = 0
			
			if self:GetMinersAllowed() <= 4 then
				multiple_rate = 150
			elseif self:GetMinersAllowed() <= 8 then
				multiple_rate = 75
			elseif self:GetMinersAllowed() <= 12 then
				multiple_rate = 50
			elseif self:GetMinersAllowed() <= 16 then
				multiple_rate = 37.5
			end
			
			draw.RoundedBox( 8, 1320, 150, self:GetMinersInstalled() * multiple_rate, 50, CH_Bitminers.Colors.GMSBlue )

			-- UPS'S INSTALLED
			-- Outline
			draw.RoundedBox( 8, 1170, 370, 900, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1170 + 2, 370 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.PowerIcon )
			surface.DrawTexturedRect( 1200, 400, 90, 90 )
			
			draw.SimpleText( "POWER SUPPLIES", "CH_Bitminers_Font_Size85", 1170, 320, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( self:GetUPSInstalled() .." / 4", "CH_Bitminers_Font_Size65", 2050, 445, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing amount of ups's installed
			draw.RoundedBox( 8, 1320, 420, 600, 50, CH_Bitminers.Colors.GrayAlpha )

			draw.RoundedBox( 8, 1320, 420, self:GetUPSInstalled() * 150, 50, CH_Bitminers.Colors.GMSBlue )

			-- VENTILATION
			-- Outline
			draw.RoundedBox( 8, 1170, 640, 900, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1170 + 2, 640 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.FansIcon )
			surface.DrawTexturedRect( 1200, 670, 90, 90 )
			
			draw.SimpleText( "VENTILATION", "CH_Bitminers_Font_Size85", 1170, 590, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( self:GetFansInstalled() .." / 3", "CH_Bitminers_Font_Size65", 2050, 715, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			-- Rect showing amount of ups's installed
			draw.RoundedBox( 8, 1320, 690, 600, 50, CH_Bitminers.Colors.GrayAlpha )

			draw.RoundedBox( 8, 1320, 690, self:GetFansInstalled() * 200, 50, CH_Bitminers.Colors.GMSBlue )

			-- TEMPERATURE
			-- Outline
			draw.RoundedBox( 8, 1170, 910, 900, 150, color_black )
		
			-- Front
			draw.RoundedBox( 8, 1170 + 2, 910 + 2, 900 - 4, 150 - 4, CH_Bitminers.Colors.GrayBG )
			
			-- Icon
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.TemperatureIcon )
			surface.DrawTexturedRect( 1200, 940, 90, 90 )
			
			draw.SimpleText( "TEMPERATURE", "CH_Bitminers_Font_Size85", 1170, 860, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
			draw.SimpleText( math.Round( self:GetTemperature(), 1 ) .."°", "CH_Bitminers_Font_Size65", 2050, 985, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
			
			if self:GetTemperature() <= 33 then
				temp_bar_clr = CH_Bitminers.Colors.Green
			elseif self:GetTemperature() <= 66 then
				temp_bar_clr = CH_Bitminers.Colors.Orange
			elseif self:GetTemperature() <= 100 then
				temp_bar_clr =  CH_Bitminers.Colors.Red
			end
			
			-- Rect showing temp
			draw.RoundedBox( 8, 1320, 960, 600, 50, CH_Bitminers.Colors.GrayAlpha )

			draw.RoundedBox( 8, 1320, 960, self:GetTemperature() * 6, 50, temp_bar_clr )

			-- RGB BUTTON
			if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.rgb_btn_one, CH_Bitminers.Config.ScreenPositions.rgb_btn_two ) then
				if self:GetRGBInstalled() then
					rgb_col = color_white
					mat_rgb_btn = self:GetRGBEnabled() and CH_Bitminers.Materials.RGBButtonOff or CH_Bitminers.Materials.RGBButtonOn
				else
					rgb_col = CH_Bitminers.Colors.GrayAlpha
					mat_rgb_btn = CH_Bitminers.Materials.RGBButtonOff
				end
			else
				if self:GetRGBInstalled() then
					rgb_col = color_white
					mat_rgb_btn = self:GetRGBEnabled() and CH_Bitminers.Materials.RGBButtonOn or CH_Bitminers.Materials.RGBButtonOff
				else
					rgb_col = CH_Bitminers.Colors.GrayAlpha
					mat_rgb_btn = CH_Bitminers.Materials.RGBButtonOff
				end
			end
			
			-- Outline
			draw.RoundedBox( 64, 1170, 1090, 120, 120, color_black )
		
			-- Front
			draw.RoundedBox( 64, 1170 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

			surface.SetDrawColor( rgb_col )
			surface.SetMaterial( mat_rgb_btn )
			surface.DrawTexturedRectRotated( 1230, 1150, 100, 100, cur_time * 360 )
			
			-- BATTERY BUTTON
			-- Outline
			draw.RoundedBox( 64, 1328, 1090, 120, 120, color_black )
		
			-- Front
			draw.RoundedBox( 64, 1328 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )
			
			if self:GetWattsGenerated() < math.min( self:GetWattsRequired(), 15 * CH_Bitminers.Config.WattsRequiredPerMiner ) then
				surface.SetDrawColor( Color( 255, 255, 255, 150 * math.abs( math.sin( cur_time * 1.5 ) ) ) )
				surface.SetMaterial( CH_Bitminers.Materials.LowBattery )
				surface.DrawTexturedRect( 1340, 1100, 100, 100 )
			else
				surface.SetDrawColor( color_white )
				surface.SetMaterial( CH_Bitminers.Materials.FullBattery )
				surface.DrawTexturedRect( 1340, 1100, 100, 100 )
			end

			-- POWER BUTTON
			-- Outline
			draw.RoundedBox( 64, 1486, 1090, 120, 120, color_black )
		
			-- Front
			draw.RoundedBox( 64, 1486 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )
			
			if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.power_btn_small_one, CH_Bitminers.Config.ScreenPositions.power_btn_small_two ) then
				power_btn_col = CH_Bitminers.Colors.Red
			else
				power_btn_col = color_white
			end

			surface.SetDrawColor( power_btn_col )
			surface.SetMaterial( CH_Bitminers.Materials.PowerButton )
			surface.DrawTexturedRect( 1497.5, 1100, 100, 100 )

			-- LOCK/UNLOCK BUTTON
			-- Outline
			draw.RoundedBox( 64, 1644, 1090, 120, 120, color_black )
	
			-- Front
			draw.RoundedBox( 64, 1644 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )
		
			surface.SetDrawColor( color_white )
			if self:GetIsHacked() then
				surface.SetMaterial( CH_Bitminers.Materials.UnlockIcon )
			else
				surface.SetMaterial( CH_Bitminers.Materials.LockIcon )
			end
			surface.DrawTexturedRect( 1665, 1105, 80, 80 )
			
			-- EJECT BITMINER BUTTON
			if CH_Bitminers.Config.EnableEjectingBitminers then
				-- Outline
				draw.RoundedBox( 64, 1802, 1090, 120, 120, color_black )
			
				-- Front
				draw.RoundedBox( 64, 1802 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

				if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.eject_bitminer_btn_one, CH_Bitminers.Config.ScreenPositions.eject_bitminer_btn_two ) then
					surface.SetDrawColor( CH_Bitminers.Colors.Green )
				else
					surface.SetDrawColor( color_white )
				end

				surface.SetMaterial( CH_Bitminers.Materials.EjectMiner )
				surface.DrawTexturedRect( 1817.5, 1105, 90, 90 )
			end
			
			-- Draw current mined coin based on Cryptos if extension is enabled
			-- Outline
			draw.RoundedBox( 64, 1960, 1090, 120, 120, color_black )
			
			-- Front
			draw.RoundedBox( 64, 1960 + 2, 1090 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )
			
			if CH_Bitminers.Config.IntegrateCryptoCurrencies and CH_CryptoCurrencies then
				surface.SetMaterial( CH_CryptoCurrencies.CryptosCL[ self:GetCryptoIntegrationIndex() ].Icon )
			else
				surface.SetMaterial( CH_Bitminers.Materials.BTCIcon )
			end
			surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )
			
			if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.change_mined_crypto_btn_one, CH_Bitminers.Config.ScreenPositions.change_mined_crypto_btn_two ) then
				surface.SetDrawColor( CH_Bitminers.Colors.WhiteAlpha )
				surface.DrawTexturedRect( 1970, 1100, 100, 100 )
			else
				surface.DrawTexturedRectRotated( 2020, 1150, 100, 100, cur_time * 100 )
			end
			
			-- MUTE UPGRADE PROGRESS
			-- Outline
			draw.RoundedBox( 64, 467.5, 580, 120, 120, color_black )
		
			-- Front
			draw.RoundedBox( 64, 467.5 + 2, 580 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )
			
			draw.SimpleText( self:GetDecibel().. "dB", "CH_Bitminers_Font_Size40", 530, 617.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.DecibelIcon )
			surface.DrawTexturedRect( 502.5, 632.5, 55, 55 )
			
			-- SELL BITMINER BUTTON
			if CH_Bitminers.Config.EnableBitminerSell then
				-- Outline
				draw.RoundedBox( 64, 467.5, 720, 120, 120, color_black )
			
				-- Front
				draw.RoundedBox( 64, 467.5 + 2, 720 + 2, 120 - 4, 120 - 4, CH_Bitminers.Colors.GrayBG )

				if tr:WithinAABox( CH_Bitminers.Config.ScreenPositions.sell_btn_one, CH_Bitminers.Config.ScreenPositions.sell_btn_two ) then
					surface.SetDrawColor( CH_Bitminers.Colors.Green )
				else
					surface.SetDrawColor( color_white )
				end

				surface.SetMaterial( CH_Bitminers.Materials.SellIcon )
				surface.DrawTexturedRect( 479, 729, 100, 100 )
			end
		else
			surface.SetDrawColor( color_white )
			surface.SetMaterial( CH_Bitminers.Materials.LowBattery )
			surface.DrawTexturedRect( 700, 250, 750, 750 )
		end
	cam.End3D2D()
end
