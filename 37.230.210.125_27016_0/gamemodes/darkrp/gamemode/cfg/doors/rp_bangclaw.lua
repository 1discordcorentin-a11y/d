-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/cfg/doors/rp_bangclaw.lua
rp.cfg.Doors = {
	-- team doors
	{
		Name = 'Полицейский участок',
		Teams = { TEAM_POLICE, TEAM_CHIEF, TEAM_MAYOR, TEAM_FBR, TEAM_SWAT, TEAM_SWATLEADER, TEAM_SWATMED, TEAM_SWATSUP, TEAM_SWATSNIP  },
		Locked = true,
		MapIDs = { 1436,1437,1433,1434,1430,1444,1439,1664 }
	},
	{
		Name = 'Тюремная камера',
		Teams = { TEAM_CHIEF, TEAM_FBR, TEAM_SWATLEADER, TEAM_MAYOR },
		Locked = true,
		MapIDs = { 1443,1442,1441 }
	},
	{
		Name = 'Мэрия',
		Teams = { TEAM_MAYOR, TEAM_CHIEF, TEAM_FBR, TEAM_SWATLEADER },
		MapIDs = { 1324,1323,1319,1320,1321,1322 }
	},

	-- Магазин 
	{
		Name = 'Магазин #1',
		MapIDs = { 1509 }
	},
	{
		Name = 'Магазин #2',
		MapIDs = { 1510 }
	},
	{
		Name = 'Магазин #3',
		MapIDs = { 1502 }
	},
	{
		Name = 'Магазин #4',
		MapIDs = { 1501 }
	},
	{
		Name = 'Магазин #5',
		MapIDs = { 1495 }
	},
	{
		Name = 'Магазин #6',
		MapIDs = { 1499 }
	},
	{
		Name = 'Магазин #7',
		MapIDs = { 1492 }
	},
	{
		Name = 'Магазин #8',
		MapIDs = { 1489 }
	},
	-- Отель
	{
		Name = 'Квартира #1',
		MapIDs = { 1298,1303,1302 }
	},
	{
		Name = 'Квартира #2',
		MapIDs = { 1299,1301,1300 }
	},
	{
		Name = 'Квартира #3',
		MapIDs = { 1307,1308,1309 }
	},
	{
		Name = 'Квартира #4',
		MapIDs = { 1306,1305,1304 }
	},

	-- Квартира
	{
		Name = 'Квартира #1',
		MapIDs = { 1410,1412,1411,1381 }
	},
	{
		Name = 'Квартира #2',
		MapIDs = { 1409,1407,1408,1378 }
	},
	{
		Name = 'Квартира #3',
		MapIDs = { 1392,1394,1393 }
	},
	{
		Name = 'Квартира #4',
		MapIDs = { 1404,1406,1405,1375 }
	},
	{
		Name = 'Квартира #5',
		MapIDs = { 1403,1401,1402,1373 }
	},
	{
		Name = 'Квартира #6',
		MapIDs = { 1391,1296,1297 }
	},
	{
		Name = 'Квартира #7',
		MapIDs = { 1398,1400,1399,1371 }
	}, 
	{
		Name = 'Квартира #8',
		MapIDs = { 1397,1396,1395,1368 }
	}, 
	{
		Name = 'Квартира #9',
		MapIDs = { 1292,1293,1295,1294 }
	}, 
	{
		Name = 'Квартира #10',
		MapIDs = { 1283,1290,1285,1282 }
	}, 
	{
		Name = 'Квартира #11',
		MapIDs = { 1284,1291,1286,1281 }
	},
	--Дома
	{
		Name = 'Дом #1',
		MapIDs = { 1278,1279,1280 }
	},
	{
		Name = 'Дом #2',
		MapIDs = { 1274,1275,1276 }
	},
	{
		Name = 'Дом #3',
		MapIDs = { 1271,1272,1273 }
	},
	{
		Name = 'Дом #4',
		MapIDs = { 1248,1249,1250 }
	},
	{
		Name = 'Дом #5',
		MapIDs = { 1547,1536,1534,1535,1531,1533,1532 }
	},
	{
		Name = 'Дом #6',
		MapIDs = { 1529,1518,1516,1517,1513,1515,1514 }
	},
	-- другие 
	{
		Name = 'Склад',
		MapIDs = { 1577,1576,1574,1575 }
	},
	{
		Name = 'Цимент',
		MapIDs = { 1310,1311,1312,1313 }
	},
	{
		Name = 'Крыша',
		MapIDs = { 1314,1315 }
	},
	{
		Name = 'Бункер',
		MapIDs = { 1289,1417,1418 }
	},
	{
		Name = 'Клуб',
		MapIDs = { 1562,1563,1564 }
	},
	{
		Name = 'Пустыня',
		MapIDs = { 1445,1426,1423,1424,1567,1425 }
	},

    {
		Name = 'Подземелье #1',
		MapIDs = { 1325 }
	},
	{
		Name = 'Подземелье #2',
		MapIDs = { 2187, 2177, 2597 }
	},
	{
		Name = 'Подземелье #4',
		MapIDs = { 2168 }
	},



	{
		Name = 'Помещение #1',
		MapIDs = { 1270 }
	},
	{
		Name = 'Помещение #2',
		MapIDs = { 1251 }
	},
	{
		Name = 'Помещение #3',
		MapIDs = { 1566,1565, }
	},
	{
		Name = 'Помещение #4',
		MapIDs = { 1240 }
	},
	{
		Name = 'Дом #5',
		MapIDs = { 1246 }
	},
	{
		Name = 'Помещение #6',
		MapIDs = { 1245 }
	},
	{
		Name = 'Ангар #7',
		MapIDs = { 1268,1269,1239 }
	},
	{
		Name = 'Дом #8',
		MapIDs = { 1316 }
	},
	{
		Name = 'Дом #9',
		MapIDs = { 1328,1325,1327,1326 }
	},
	{
		Name = 'Дом #11',
		MapIDs = { 1568 }
	},
	{
		Name = 'Дом #12',
		MapIDs = { 2601 }
	},
	{
		Name = 'Дом #13',
		MapIDs = { 2600 }
	},
	{
		Name = 'Помещение #14',
		MapIDs = { 2161 }
	},
	{
		Name = 'Вышка',
		MapIDs = { 1550,1553 }
	},
	  {
        Name = 'Подземелье #5',
        MapIDs = { 2171, 2172, 2170 }
    },
    {
        Name = 'Болото',
        MapIDs = { 2183 }
    },
    {
        Name = 'Подземелье #6',
        MapIDs = { 2181 }
    }, 


	

}

