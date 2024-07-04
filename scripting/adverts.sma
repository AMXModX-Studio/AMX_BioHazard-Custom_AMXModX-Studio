/*
	neygomon created ^_^ | http://www.neugomon.ru
	
	Advert Messages - плагин рекламы в чате.
	
	# Версия 1.2.2:
		* Добавлен автоответчик сообщений в чате. 
			пример добавления сообщения (в файл adverts.ini): 
				@ "/site" 	"!gНаш сайт!n: !twww.neugomon.ru"
		* Заменены дефайны ALL и REPEAT_TIME на квары am_msgall и am_msgrepeat
	# Остальные версии...
		* Инфы нет :D
*/

#include <amxmodx>
#if AMXX_VERSION_NUM < 183
	#include <colorchat>
#endif

#define MAX_MSG		128	// Не трогать!!!
new g_AdvertMsgCnt, g_AdvertMessages[MAX_MSG][191];
new g_AutoMsgCnt, g_MsgKwd[MAX_MSG][30], g_MsgMessage[MAX_MSG][191] // Wtf? O_o

new g_cvrMsgAll, g_pMsgAll, g_pMsgRepeat;

public plugin_init()
{
	register_plugin("Advert Messages", "1.2.2", "neygomon");
	
	register_clcmd("say", 		"Cmd_Say");
	register_clcmd("say_team", 	"Cmd_Say");
	
	g_pMsgAll 	= register_cvar("am_msgall", 	"1"); 	// Показывать всем сообщения? 1 - да, 0 - только мертвым и спектрам
	g_pMsgRepeat	= register_cvar("am_msgrepeat", "30"); 	// Частота показа сообщений. В секундах

	set_task(1.0, "PluginCfg");
}

public PluginCfg()
{
	g_cvrMsgAll = get_pcvar_num(g_pMsgAll);
	set_task(get_pcvar_float(g_pMsgRepeat), "advert", .flags="b");
	
	new string[200], message[191], file = fopen("addons/amxmodx/configs/adverts.ini", "rt");
	if(!file)
		set_fail_state("File ^"addons/amxmodx/configs/adverts.ini^" not found!");
	
	while(g_AdvertMsgCnt + g_AutoMsgCnt < MAX_MSG && !feof(file))
	{
		fgets(file, string, charsmax(string));
	
		if(!string[0] || string[0] == ';')
			continue;
		if(string[0] == '@' && parse(string[1], g_MsgKwd[g_AutoMsgCnt], charsmax(g_MsgKwd[]), message, charsmax(message)))
			FormatMessage(0, message);
		else if(parse(string, message, charsmax(message)))
			FormatMessage(1, message);	
	}
	fclose(file);
	if(!g_AdvertMsgCnt) 
		set_fail_state("Messages not found! Check file ^"addons/amxmodx/configs/adverts.ini^"");
}

public Cmd_Say(id)
{
	if(!g_AutoMsgCnt)
		return PLUGIN_CONTINUE;
	static szMessage[30]; read_args(szMessage, charsmax(szMessage));
	for(new i; i < g_AutoMsgCnt; i++)
		if(containi(szMessage, g_MsgKwd[i]) != -1)
			return client_print_color(id, 0, g_MsgMessage[i]);
	return PLUGIN_CONTINUE;
}

public advert()
{
	static g_iMsgCnt;
	if(g_cvrMsgAll)
		client_print_color(0, 0, "%s", g_AdvertMessages[g_iMsgCnt == g_AdvertMsgCnt ? (g_iMsgCnt = 0) : g_iMsgCnt++]);
	else
	{
		static players[32], pcount; get_players(players, pcount, "bch");
		for(new i; i < pcount; i++)
			client_print_color(players[i], 0, "%s", g_AdvertMessages[g_iMsgCnt == g_AdvertMsgCnt ? (g_iMsgCnt = 0) : g_iMsgCnt++]);
	}
}

FormatMessage(Type, szMsg[])
{
	while(replace(szMsg, 191, "!n", "^1")) {}
	while(replace(szMsg, 191, "!t", "^3")) {}
	while(replace(szMsg, 191, "!g", "^4")) {}
	
	switch(Type)
	{
		case 0: formatex(g_MsgMessage[g_AutoMsgCnt++], charsmax(g_MsgMessage[]), "^1%s", szMsg);	
		case 1: formatex(g_AdvertMessages[g_AdvertMsgCnt++], charsmax(g_AdvertMessages[]), "^1%s", szMsg);
	}
}