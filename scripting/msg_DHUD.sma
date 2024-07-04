#include <amxmodx>
#include <amxmisc>

#if AMXX_VERSION_NUM < 183
	// AMXX 1.8.3 since git3790 dev build has its own support of DHUD messages
	#include <dhudmessage>
#endif

new szConfigFile[256]
new Fsize
new szMSG[255] , len
new red, green, blue
new i = 0

public plugin_init()
{
	register_plugin("message dhud" , "0.1", "legenda")
	register_event("HLTV", "NewRound", "a", "1=0", "2=0")
	set_task(0.5, "ReadConfig")
}

public ReadConfig()
{	
	get_localinfo("amxx_configsdir", szConfigFile, 63)
	format(szConfigFile, charsmax(szConfigFile), "%s/msg.ini", szConfigFile)
	Fsize = file_size(szConfigFile, 1)

	if (Fsize > 0)
	{
		read_file(szConfigFile, 0, szMSG, charsmax(szMSG), len)
		set_task(12.0, "DisplayHudMessage", .flags = "b")
	}
	else
	{
		log_amx("msg.ini is empty!")
	} 
}

public DisplayHudMessage()
{
	new iPlayers[32], iPlayersNum, iPlayer
	get_players( iPlayers, iPlayersNum, "bch" )
	for ( new i = 0; i < iPlayersNum; i++ )
	{
		iPlayer = iPlayers[i]
		set_dhudmessage(red, green, blue, -1.0, 0.14, 0, 12.0, 12.0,0.0,0.0)
		show_dhudmessage(iPlayer, szMSG)
	}
}

public NewRound()
{
	red = random_num(0,255)
	green = random_num(0,255)
	blue = random_num(0,255)
	i ++
	if (i > Fsize)
	{
		i = 0
	}
	read_file(szConfigFile,i,szMSG,charsmax(szMSG),len)
	while (replace(szMSG, charsmax(szMSG)-3, "\n", "^n")) {}
}