#include <amxmodx>
#include <fun>
#include <cstrike>
 
public plugin_init()
{
	register_plugin( "Reset_Score", "1.0", "miRror" )
	register_clcmd("say /rs", "reset_score")
}

public reset_score(id)
{
	if (is_user_connected(id)) 
	{
		new name[33]
		
		get_user_name(id, name, 32)
		set_user_frags(id, 0)
		cs_set_user_deaths(id, 0)
		
		ChatColor (id, "^3[^4Информация^3]^1 Вы сбросили свой счет!")
		client_cmd(id, "spk fvox/beep")
	}
}

stock ChatColor(const id, const input[], any:...)
{
        new count = 1, players[32]
        static msg[191]
        vformat(msg, 190, input, 3)
       
        replace_all(msg, 190, "!g", "^4") // Green Color
        replace_all(msg, 190, "!y", "^1") // Default Color
        replace_all(msg, 190, "!team", "^3") // Team Color
        replace_all(msg, 190, "!team2", "^0") // Team2 Color
       
        if (id) players[0] = id; else get_players(players, count, "ch")
        {
                for (new i = 0; i < count; i++)
                {
                        if (is_user_connected(players[i]))
                        {
                                message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, players[i])
                                write_byte(players[i]);
                                write_string(msg);
                                message_end();
                        }
                }
        }
}