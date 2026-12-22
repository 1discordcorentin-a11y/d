-- oink.industries
-- lua source: addons/bank_vault/lua/autorun/br_config.lua
﻿--I moved everything  to one file.
-- Drawing 3D2D things distance.
BR_DrawDistance = 300;

-- Robbers can steal only 16 cases from bank, regardless of money amount in vault.
BR_Bank_MaxCases = 20;
-- Shall cop get awarded?
BR_MoneyCase_RewardCop = true;
-- Reward for cop in % from case price if he returned money back by clicking 'E' on case.
BR_MoneyCase_ReturnReward = 0.1;
-- Bank vault name.
BR_BankName = "Банк";
-- Bank vault name color.
BR_BankNameColor = Color(96, 158, 219);
--Money income per citizen.
BR_MoneyIncome = 1500;
--Money stored on start.
BR_MoneyStored = 50000;
--Max amount of money which can be stored.
BR_MaxMoneyStored = 5000000;
--Money income timer in seconds.
BR_IncomeTime = 30;
--Money expense timer in seconds.
BR_ExpenseTime = 450;
--Payment part from stored money in %.
BR_PaymentAmount = 0.0015;
--Max payment part from stored money in %.
BR_MaxPaymentAmount = 0.0020;
--Can mayor change payment amount?
BR_MayorPayment = true;
--Bank robbery music.
BR_RobberyMusic = "hl2_song20_submix0.mp3"
--Robber who starts robbery says 'Let's Go!'
BR_RobberyInitiator = true;
--Amount of cops required to rob the bank vault.
BR_CopsRequired = 2;
--Make wanted everyone who close to it.
BR_RobberyWanted = true;
--Combine styled report.
BR_RobberyReport = true;
--Choose money color.
BR_MoneyColor = Color(96, 158, 219, 200);
--Set up money name.
BR_MoneyName = "Банкноты";
--Set up money name color.
BR_MoneyNameColor = Color(255, 255, 255, 200);
--Choose money case color.
BR_MoneyCaseColor = Color(96, 158, 219, 200);
--Players can't pocket money case. Don't set it to 'false'.
BR_MoneyCaseNoPocket = true;
--If true - money cases can be destroyed with damage
BR_MoneyCaseDamage = false;
--If true - money cases can be returned back to vault.
BR_MoneyCaseReturn = true;
--Set up money case name.
BR_MoneyCaseName = "Кейс с деньгами";
--Set up money case name color.
BR_MoneyCaseNameColor = Color(96, 158, 219, 200);
--Should it be locked if stays near vault?
BR_MoneyCaseLock = true;
--Lock distance.
BR_MoneyCaseLockDistance = 100;
--Open time while robbery on.
BR_OpenTime = 100;
--Cooldown time after robbery.
BR_CooldownTime = 1800; -- 1 hour btw
--Minimal money rob amount.
BR_MinMoneyAmount = 1000;
--Maximum money rob amount.
BR_MaxMoneyAmount = 2000;
--Minimal money case rob amount.
BR_MinMoneyCaseAmount = 1;
--Maximum money case rob amount.
BR_MaxMoneyCaseAmount = 15000;
--Set up name for robbery boss.
BR_RobberyBoss = "Грабитель";
--Set up phrases for robbery boss.
BR_RobberyPhrases = {
" "
}

BR_PoliceJobs = {
	'Полицейский',
	'Рядовой полиции',
	'Шеф полиции',
	'SWAT',
	'FBI',
	'Директор FBI',
	'Лидер SWAT',
	'Бульдозер',
	'Минато',
	'Легион'
}

BR_RobberJobs = {
	'Глава мафии',
	'Мафия',
	'Элитная Мафия',
	'Кибер мафия',
	'Захватчица',
	'Ребекка',
	'Темный лорд'
}

-- 'vault_spawn <name>' will spawn bank vault at your target position, vault fron text will be faced to you.
-- 'vault_remove <name>' removes bank vault.

