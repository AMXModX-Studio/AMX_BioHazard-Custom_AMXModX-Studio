#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <fun>
#include <hamsandwich>
#include <biohazard>

#define PLUGIN "Anti Infection Armor"
#define VERSION "1.0"
#define AUTHOR "Zombie-Mod & Strelok"

new g_Cost


public plugin_init() 
{
	register_plugin(PLUGIN, VERSION, AUTHOR)

	g_Cost = register_cvar("amx_infectarmor", "2500")
	register_logevent("Event_Round_Start", 2, "1=Round_Start")
	register_clcmd("say /antiinfect", "cmd_buyarmor")
	register_clcmd("antiinfect", "cmd_buyarmor")
	register_dictionary("anti_infect_armor.txt")
	RegisterHam(Ham_Spawn, "player", "fw_Spawn", 1);
}

public Event_Round_Start()
{
	server_cmd("bh_obeyarmor 1") 
}

public fw_Spawn(id)
{
	if(is_user_alive(id) && get_user_armor(id) <= 200 && get_user_flags(id) & ADMIN_KICK)
	{
		set_user_armor(id, get_user_armor(id)+50)
	}
}

public cmd_buyarmor(id)
{
	if (!is_user_alive(id))
	{
		ChatColor(id, "%L", LANG_PLAYER, "DEAD")
		return PLUGIN_HANDLED
	}
	
	if (is_user_zombie(id))
	{
		ChatColor(id, "%L", LANG_PLAYER, "ZOMBIE")
		return PLUGIN_HANDLED
	}
	
	if (get_user_armor(id) >= 200)
	{
		ChatColor(id, "%L", LANG_PLAYER, "MAX")
		return PLUGIN_HANDLED
	}
	
	new iMoney = cs_get_user_money(id)
	new iCost = get_pcvar_num(g_Cost)
	
	if (iMoney >= iCost)
	{
		static armor;
		
		armor = clamp(get_user_armor(id) + 100, 0, 200);
		set_user_armor(id, armor)
		
		cs_set_user_money(id, iMoney - iCost)
		ChatColor(id, "%L", LANG_PLAYER, "BOUGHT")
		return PLUGIN_HANDLED
	}
	else
	{
		ChatColor(id, "%L", LANG_PLAYER, "NOT_ENOUGH", iCost)
		return PLUGIN_HANDLED
	}
	return PLUGIN_HANDLED
}


stock ChatColor(const id, const input[], any:...)
{
    new count = 1, players[32]
    static msg[191]
    vformat(msg, 190, input, 3)
    
    replace_all(msg, 190, "!g", "^4") // Green Color
    replace_all(msg, 190, "!y", "^1") // Default Color
    replace_all(msg, 190, "!t", "^3") // Team Color
    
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

//client_print(id, print_chat, "[MAXX] %L", LANG_PLAYER, "NOT_ENOUGH", iCost)
//ChatColor(id, "[AMXX] %L", LANG_PLAYER, "DEAD")
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
