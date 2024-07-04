#include <amxmodx>
#include <amxmisc>
#include <sqlx>
#include <fakemeta>

#define SQL_HOST "db2.myarena.ru"
#define SQL_USER "strelok_nikita"
#define SQL_PASS "25562556"
#define SQL_DB "strelok_biozm"

#define DAY_TO_CLEAR 5

#define TAG "^4[GAG]^1"

new const g_IgnoreMsg[][] =
{
	"/me",
	"/vip",
	"vip",
	"/help",
	"help",
	"menu",
	"/class",
	"/guns",
	"/mute",
	"/money",
	"/rtv",
	"timeleft",
	"/shopmenu",
	"/antiinfect",
	"/bhop",
	"/jump",
	"/inv",
	"/sf",
	"/respawn",
	"/napalm",
	"/fn",
	"/light",
	"/buy_antidote",
	"/buy_hp",
	"/bhop",
	"/jump",
	"/rage",
	"/night",
	"/hats",
	"/knife",
	"/baz",
	"/rs",
	"/on",
	"/off",
	"/rus",
	"/eng"
}

new const iTime[] = { 5, 15, 30, 60, 120 }

new Handle:g_hSQLTuple

new g_TempMenuData[33], g_TempMenuPlayers[33][32]
new g_SelectTime[33]
new g_pGagTime[33], g_pGagStart[33]

public plugin_init()
{
	register_plugin("Gag Menu SQL", "1.0", "ill")
	
	register_concmd("amx_gagmenu", "CLCMD_GagMenu")
	
	register_menu("Player Menu", 1023, "player_menu")
	
	register_clcmd("say", "HookSay")
	register_clcmd("say_team", "HookSay")
	
	register_forward(FM_Voice_SetClientListening, "fw_VoiceSetClientListening")
	
	set_task(0.1, "SQL_Init_Connect")
}

public HookSay(id) 
{
	static msg[64]
	read_args(msg, charsmax(msg))
	remove_quotes(msg)
	
	for(new i = 0; i < sizeof g_IgnoreMsg; i++)
	{
		if(equal(msg, g_IgnoreMsg[i]))
		{
			return PLUGIN_CONTINUE
		}
	}
	
	if(g_pGagTime[id]) 
	{
		new iExp = g_pGagTime[id] - (get_systime() - g_pGagStart[id])
		
		if(iExp/60)
		{
			ChatColor(id, "%s У вас заблокирован чат. Ожидайте: ^4%d мин. ^1и ^4%d сек.", TAG, iExp/60, iExp%60)
		}
		else
		{
			ChatColor(id, "%s У вас заблокирован чат. Ожидайте: ^4%d сек.", TAG, iExp%60)
		}
		
		return PLUGIN_HANDLED
	}
	
	return PLUGIN_CONTINUE
}

public fw_VoiceSetClientListening(receiver, sender, listen) 
{
	if(receiver != sender) 
	{
		if(g_pGagTime[sender]) 
		{
			engfunc(EngFunc_SetClientListening, receiver, sender, 0)
		
			return FMRES_SUPERCEDE
		}
	}
	return FMRES_IGNORED
}

public client_putinserver(id)
{
	g_pGagTime[id] = 0
	g_pGagStart[id] = 0
	
	new szAuthid[32]
	get_user_authid(id, szAuthid, 31)
	
	new szQuery[512]
	formatex(szQuery, charsmax(szQuery), "SELECT `GAGGED_TIME` FROM `amx_gagged` WHERE `USER_KEY` = '%s'", szAuthid)
	
	new cData[1]
	cData[0] = id
	SQL_ThreadQuery(g_hSQLTuple, "LoadClient_QueryHandler", szQuery, cData, 1)
}

public LoadClient_QueryHandler(iFailState, Handle:hQuery, szError[], iErrnum, cData[], iSize, Float:fQueueTime)
{
	if(iFailState != TQUERY_SUCCESS)
	{
		log_amx("LoadClient_QueryHandler(): SQL Error #%d - %s", iErrnum, szError)
		return
	}
    
	new id = cData[0]
	
	if(!is_user_connected(id))
	{
		return
	}
	
	if(SQL_NumResults(hQuery))
	{
		g_pGagTime[id] = SQL_ReadResult(hQuery, 0)
		g_pGagStart[id] = get_systime()
		set_task(float(g_pGagTime[id]), "gag_expired", id)
	}
}

public client_disconnect(id)
{
	remove_task(id)
	
	if(g_pGagTime[id])
	{
		new szAuthid[32]
		get_user_authid(id, szAuthid, 31)

		new szQuery[512]
		formatex(szQuery, charsmax(szQuery),
		"UPDATE `amx_gagged` SET `GAGGED_TIME`='%d', `LAST_PLAY_DATE`='%d' WHERE `USER_KEY`='%s'", g_pGagTime[id] - (get_systime() - g_pGagStart[id]), get_systime(), szAuthid) 
		
		SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery)
	}
}

public CLCMD_GagMenu(id)
{
	if(!(get_user_flags(id) & ADMIN_LEVEL_B))
	{
		return PLUGIN_HANDLED
	}
	
	g_SelectTime[id] = 0
	show_menu_players(id, g_TempMenuData[id] = 0)
	
	return PLUGIN_HANDLED
}

public show_menu_players(id, iPage)
{
	if (iPage < 0) 
	{
		return PLUGIN_HANDLED
	}
	
	new len, iItem
	new apPlayers[32], iPlayers, menu[512], szName[32], pPlayer, i, iStart, iEnd, keys
	get_players(apPlayers, iPlayers)
	i = min(iPage * 7, iPlayers)
	iStart = i - (i % 7)
	iEnd = min(iStart + 7, iPlayers)
	iPage = iStart / 7
	keys = MENU_KEY_0
	g_TempMenuPlayers[id] = apPlayers
	g_TempMenuData[id] = iPage
	
	len += formatex(menu, charsmax(menu), "\yВыберите игрока \R%d/%d^n^n", iPage + 1, ((iPlayers - 1) / 7) + 1)

	for(i = iStart; i < iEnd; i++)
	{
		pPlayer = apPlayers[i]
		get_user_name(pPlayer, szName, charsmax(szName))
		
		if(pPlayer == id)
		{
			len += formatex(menu[len], charsmax(menu) - len, "\y%d. \d%s \w(это вы)^n", ++iItem, szName)
		}
		else if (access(pPlayer, ADMIN_IMMUNITY))
		{
			len += formatex(menu[len], charsmax(menu) - len, "\y%d. \d%s \w(недоступно)^n", ++iItem, szName)
		}
		else
		{
			keys |= (1 << iItem)
			
			if(g_pGagTime[pPlayer])
			{
				new iExp = g_pGagTime[pPlayer] - (get_systime() - g_pGagStart[pPlayer])
				
				if(iExp/60)
				{
					len += formatex(menu[len], charsmax(menu) - len, "\y%d. \w%s \r(%d мин и %d сек)^n", ++iItem, szName, iExp/60, iExp%60)
				}
				else
				{
					len += formatex(menu[len], charsmax(menu) - len, "\y%d. \w%s \r(%d сек)^n", ++iItem, szName, iExp%60)
				}
			}
			else
			{
				len += formatex(menu[len], charsmax(menu) - len, "\y%d. \w%s^n", ++iItem, szName)
			}
		}
	}
	
	keys |= MENU_KEY_8
	new sTime = g_SelectTime[id]
	len += formatex(menu[len], charsmax(menu) - len, "^n\y8. \wВремя: \y%d мин^n", iTime[sTime])
	
	if(iEnd < iPlayers)
	{
		keys |= MENU_KEY_9
		formatex(menu[len], charsmax(menu) - len, "^n\y9. \wДалее^n\y0. \w%s", iPage ? "Назад" : "Выход")
	}
	else
		formatex(menu[len], charsmax(menu) - len, "^n\y0. \w%s", iPage ? "Назад" : "Выход")

	show_menu(id, keys, menu, -1, "Player Menu")
	
	return PLUGIN_HANDLED
}

public player_menu(id, key)
{
	switch(key)
	{
		case 8: show_menu_players(id, ++g_TempMenuData[id])
		case 9: show_menu_players(id, --g_TempMenuData[id])

		case 7:
		{
			g_SelectTime[id]++
			g_SelectTime[id] %= sizeof iTime
			
			show_menu_players(id, g_TempMenuData[id])
		}
		default:
		{
			new iPlayer = g_TempMenuPlayers[id][(g_TempMenuData[id] * 7) + key]

			if(!is_user_connected(iPlayer))
			{
				show_menu_players(id, g_TempMenuData[id])
				ChatColor(id, "%s Извините, этот игрок отключился от сервера", TAG)
				return PLUGIN_HANDLED
			}
			
			new szName[2][32]
			get_user_name(id, szName[0], 31)
			get_user_name(iPlayer, szName[1], 31)
			new szAuthid[32]
			get_user_authid(iPlayer, szAuthid, 31)
			new szQuery[512]
			
			if(g_pGagTime[iPlayer])
			{
				g_pGagTime[iPlayer] = 0
				remove_task(iPlayer)
				
				formatex(szQuery, charsmax(szQuery), "DELETE FROM `amx_gagged` WHERE `USER_KEY`='%s'", szAuthid) 
				
				ChatColor(0, "%s Администратор ^4%s ^1снял бан чата с игрока ^4%s", TAG, szName[0], szName[1])
			}
			else
			{
				new sTime = g_SelectTime[id]
				
				g_pGagTime[iPlayer] = (iTime[sTime] * 60) - 1
				g_pGagStart[iPlayer] = get_systime()
				
				set_task(float(g_pGagTime[iPlayer]), "gag_expired", iPlayer)
				
				formatex(szQuery, charsmax(szQuery),
				"INSERT INTO `amx_gagged` SET `USER_KEY`='%s', `GAGGED_TIME`='%d', `LAST_PLAY_DATE`='%d' ON DUPLICATE KEY UPDATE `GAGGED_TIME`='%d', `LAST_PLAY_DATE`='%d'",
				szAuthid, g_pGagTime[iPlayer], g_pGagStart[iPlayer], g_pGagTime[iPlayer], g_pGagStart[iPlayer]) 
				
				ChatColor(0, "%s Администратор ^4%s ^1заблокировал чат игроку ^4%s ^1(на ^3%d ^1минут)", TAG, szName[0], szName[1], iTime[sTime])
			}
			
			SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery)
			show_menu_players(id, g_TempMenuData[id])
		}
	}

	return PLUGIN_HANDLED
}

public gag_expired(id)
{
	new szAuthid[32]
	get_user_authid(id, szAuthid, 31)
	
	new szQuery[512]
	formatex(szQuery, charsmax(szQuery), "DELETE FROM `amx_gagged` WHERE `USER_KEY`='%s'", szAuthid) 
	SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery)
	
	g_pGagTime[id] = 0
	
	ChatColor(id, "%s Время блокировки чата вышло", TAG)
}

public SQL_Init_Connect() 
{
	SQL_SetAffinity("mysql")
	
	g_hSQLTuple = SQL_MakeDbTuple(SQL_HOST, SQL_USER, SQL_PASS, SQL_DB)
	
	PrepareTable() 
	SQL_Clear()
}

PrepareTable() 
{
	new szQuery[512]
	formatex(szQuery, charsmax(szQuery),\
	"CREATE TABLE IF NOT EXISTS `amx_gagged` (\
	`USER_KEY` varchar(32) NOT NULL,\
	`GAGGED_TIME` int(1) NOT NULL,\
	`LAST_PLAY_DATE` int(1) NOT NULL,\
	PRIMARY KEY  (`USER_KEY`)\
	)")
	
	SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery);
}

SQL_Clear() 
{
	new iHour[3]
	get_time("%H", iHour, charsmax(iHour))
	
	if (equal(iHour, "00")) 
	{
		new szQuery[512]
		formatex(szQuery, charsmax(szQuery), "DELETE FROM `amx_gagged` WHERE `LAST_PLAY_DATE` < (%d - 86400 * %d)", get_systime(), DAY_TO_CLEAR)
		SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery)	
	}
}

public SaveClient_QueryHandler(iFailState, Handle:hQuery, szError[], iErrnum, iData[], iSize, Float:fQueueTime)
{
	if(iFailState != TQUERY_SUCCESS) 
	{
		log_amx("SaveClient_QueryHandler(): SQL Error #%d - %s", iErrnum, szError)
		return
	}
}

public plugin_end() 
{
	if (g_hSQLTuple)
	{
		SQL_FreeHandle(g_hSQLTuple)
	}
}

stock ChatColor(const id, const input[], any:...) 
{
	static msg[191], count, players[32], i, iSayText
	vformat(msg, 190, input, 3)
	
	replace_all(msg, 190, "!g", "^4") 
	replace_all(msg, 190, "!y", "^1") 
	replace_all(msg, 190, "!t", "^3") 
	
	count = 1
	
	if(id) players[0] = id
	else get_players(players, count, "ch")
	if(!iSayText) iSayText = get_user_msgid("SayText")
	
	for (i = 0; i < count; i++) 
	{
		if (is_user_connected(players[i])) 
		{
			message_begin(MSG_ONE_UNRELIABLE, iSayText, _, players[i])
			write_byte(players[i])
			write_string(msg)
			message_end()
		}
	}
}