/*================================================================================
=
=		Plugin: Time Bonus
=		Version: 1.0
=		Version mod: Public
=
=		Description:
=			- This is plugin add in game presents.
=			Presents are given every 3 min, 5 min, 10 min, 20 min, 30 min, 1 hour.
=           10 30 60 90 120 150
=           10 20 30 40 50 60
=================================================================================*/

#include <amxmodx>
#include <cstrike>


#define SMALL		500
#define AVERAGE		1000
#define LARGE		1500
#define MAX			2000
#define PRO			2500
#define HARD		3000


public plugin_init()
{
	register_plugin("Time Bonus", "1.1", "SKOBAR1K")
}


public client_putinserver(id)
{
	set_task(600.0, "small_present", id)
	set_task(1200.0, "average_present", id)
	set_task(1800.0, "large_present", id)
	set_task(2400.0, "max_present", id)
	set_task(3000.0, "pro_present", id)
	set_task(3600.0, "hard_present", id)
}


public client_disconnect(id)
{
	if(task_exists(id))
		remove_task(id)
}

public small_present(id)
{
	cs_set_user_money(id, min(cs_get_user_money(id) + SMALL, 50000), 1)
	client_printcolor(id, "^4[Time Bonus] ^1Вы получили ^4%d $^1, играя на нашем сервере^4 10 минут.", SMALL)
}

public average_present(id)
{
	cs_set_user_money(id, min(cs_get_user_money(id) + AVERAGE, 50000), 1)
	client_printcolor(id, "^4[Time Bonus] ^1Вы получили ^4%d $^1, играя на нашем сервере^4 20 минут.", AVERAGE)
}

public large_present(id)
{
	cs_set_user_money(id, min(cs_get_user_money(id) + LARGE, 50000), 1)
	client_printcolor(id, "^4[Time Bonus] ^1Вы получили ^4%d $^1, играя на нашем сервере^4 30 минут.", LARGE)
}

public max_present(id)
{
	cs_set_user_money(id, min(cs_get_user_money(id) + MAX, 50000), 1)
	client_printcolor(id, "^4[Time Bonus] ^1Вы получили ^4%d $^1, играя на нашем сервере^4 40 минут.", MAX)
}

public pro_present(id)
{
	cs_set_user_money(id, min(cs_get_user_money(id) + PRO, 50000), 1)
	client_printcolor(id, "^4[Time Bonus] ^1Вы получили ^4%d $^1, играя на нашем сервере^4 50 минут.", PRO)
}

public hard_present(id)
{
	cs_set_user_money(id, min(cs_get_user_money(id) + HARD, 50000), 1)
	client_printcolor(id, "^4[Time Bonus] ^1Вы получили ^4%d $^1, играя на нашем сервере^4 1 час.", HARD)
}


stock client_printcolor(const id, const input[], any:...)
{
	new iCount = 1, iPlayers[32]
	static szMsg[191]

	vformat(szMsg, charsmax(szMsg), input, 3)
	replace_all(szMsg, 190, "/g", "^4")
	replace_all(szMsg, 190, "/y", "^1")
	replace_all(szMsg, 190, "/ctr", "^1")
	replace_all(szMsg, 190, "/w", "^0")

	if(id) iPlayers[0] = id
	else get_players(iPlayers, iCount, "ch")
	for (new i = 0; i < iCount; i++)
	{
		if(is_user_connected(iPlayers[i]))
		{
			message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, iPlayers[i])
			write_byte(iPlayers[i])
			write_string(szMsg)
			message_end()
		}
	}
}