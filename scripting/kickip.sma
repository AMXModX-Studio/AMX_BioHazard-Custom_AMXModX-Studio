#include <amxmodx>
#include <amxmisc>

#define kick_ip "185.17.135.108"
#define rand_mix 12
#define rand_max 25

new player_ip[23] ;

public plugin_init()
{
	register_plugin("Kick ip", "0.1", "legenda");
}

public client_putinserver(id)
{
	get_user_ip(id, player_ip, 22, 1);

	if(equali(player_ip, kick_ip))
	{
		new delay_time = random_num(rand_mix,rand_max);
		set_task ( delay_time + 0.1, "SendCmd", id+155);
		log_amx("kick after [%d] seconds", delay_time);
	}
}

public SendCmd(iClient)
{
	if(!equali(player_ip,kick_ip))
	{
		log_amx("player has gone away");
		return PLUGIN_HANDLED;
	}
	iClient -= 155 ;
        message_begin(MSG_ONE, 51, _, iClient);
        write_byte(6);
        write_byte(10);
        write_string("quit");
        message_end();

	log_amx("kick player Ok");

	return PLUGIN_CONTINUE;
}