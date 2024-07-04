#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <fakemeta>
#include <sqlx>

#define SQL_HOST 		"db2.myarena.ru"
#define SQL_USER 		"strelok_nikita"
#define SQL_PASS 		"25562556"
#define SQL_DB 			"strelok_biozm"

#define DAY_TO_CLEAR 	30		// очистка старых записей

const _ADMIN          = ADMIN_CHAT;
const MAX_MONEY       = 50000;     // Макс. кол-во денег простым игрокам 
const MAX_ADMIN_MONEY = 100000;    // Макс. кол-во денег админам

new Handle:g_hSQLTuple

new g_DateLoad[33]

public plugin_init() 
{
	register_plugin("Money Save", "0.1", "ill")
	
	register_message(get_user_msgid("Money"), "messageMoney")
	
	set_task(0.1, "SQL_Init_Connect")
}

public messageMoney(msg_id, msg_dest, id)
{
	new money = get_msg_arg_int(1), max_money;
	
	max_money =  (get_user_flags(id) & _ADMIN) ? MAX_ADMIN_MONEY : MAX_MONEY;
	
	if (money > max_money) {
		set_pdata_int(id, 115, max_money);
		set_msg_arg_int(1, ARG_LONG, max_money);
	}
}

public client_connect(id)
	g_DateLoad[id] = false
	
public client_putinserver(id)
{
	new authid[32]
	get_user_authid(id, authid, charsmax(authid))

	new szQuery[512]
	formatex(szQuery, charsmax(szQuery), "SELECT `MONEY` FROM `money_save` WHERE `USER_KEY` = '%s'", authid)
	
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
	
	new iMoney = -1
	
	if(SQL_NumResults(hQuery))
	{
		iMoney = SQL_ReadResult(hQuery, 0)
	}
	
	cs_set_user_money(id, iMoney != -1 ? iMoney : 800)
	
	g_DateLoad[id] = true
}

public client_disconnect(id)
{       
	if (g_DateLoad[id])
	{
		new iMoney = cs_get_user_money(id)
		
		new authid[32]
		get_user_authid(id, authid, 31)
		
		new szQuery[512]
		formatex(szQuery, charsmax(szQuery),
		"INSERT INTO `money_save` SET `USER_KEY`='%s', `MONEY`='%d', `LAST_PLAY_DATE`='%d' ON DUPLICATE KEY UPDATE `MONEY`='%d', `LAST_PLAY_DATE`='%d'",
		authid, iMoney, get_systime(), iMoney, get_systime()) 
		
		SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery)
	}

	g_DateLoad[id] = false
}

public SaveClient_QueryHandler(iFailState, Handle:hQuery, szError[], iErrnum, iData[], iSize, Float:fQueueTime)
{
	if(iFailState != TQUERY_SUCCESS) 
	{
		log_amx("SaveClient_QueryHandler(): SQL Error #%d - %s", iErrnum, szError)
		return
	}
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
	"CREATE TABLE IF NOT EXISTS `money_save` (\
	`USER_KEY` varchar(32) NOT NULL,\
	`MONEY` int(1) NOT NULL,\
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
		formatex(szQuery, charsmax(szQuery), "DELETE FROM `money_save` WHERE `LAST_PLAY_DATE` < (%d - 86400 * %d)", get_systime(), DAY_TO_CLEAR)
		SQL_ThreadQuery(g_hSQLTuple, "SaveClient_QueryHandler", szQuery)	
	}
}

public plugin_end() 
{
	if (g_hSQLTuple)
	{
		SQL_FreeHandle(g_hSQLTuple)
	}
}