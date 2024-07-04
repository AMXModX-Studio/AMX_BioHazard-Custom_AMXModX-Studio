#include <amxmodx>
#include <cstrike>
#include <fun>
#include <hamsandwich>
#include <biohazard>

#define TAG "^3[^4ZM Shop^3]^1"

new pCvarCost, pCvarCount

new g_health_count[33]

new g_msgSayText, g_maxplayers

native Float:get_zombie_maxhelth(id)

public plugin_init()
{
	register_plugin("[Bio] Zombie Buy Health", "1.0", "ill")
	
	register_clcmd("say /buy_hp", "clcmd_buyhealth")
	
	pCvarCost = register_cvar("bio_zombiehealth_cost", "2000")
	pCvarCount = register_cvar("bio_zombiehealth_count", "3")
	
	RegisterHam(Ham_Spawn, "player", "PlayerPostSpawn", 1)
	
	g_msgSayText = get_user_msgid("SayText")
	g_maxplayers = get_maxplayers()
}

public PlayerPostSpawn(id)
{
	if(!is_user_alive(id))
		return HAM_IGNORED;
	
	g_health_count[id] = 1;
	
	return HAM_IGNORED;
}

public clcmd_buyhealth(id)
{
	if(!is_user_alive(id))
	{
		ChatColor(id, "%s Вы мертвы!", TAG)
		return PLUGIN_HANDLED
	}
	
	if(!is_user_zombie(id))
	{
		ChatColor(id, "%s Только для зомби", TAG)
		return PLUGIN_HANDLED
	}
	
	if(cs_get_user_money(id) < get_pcvar_num(pCvarCost))
	{
		ChatColor(id, "%s Недостаточно денег", TAG)
		return PLUGIN_HANDLED
	}
	
	if(get_user_health(id) >= get_zombie_maxhelth(id))
	{
		ChatColor(id, "%s Восстановить жизни сейчас нельзя", TAG)
		return PLUGIN_HANDLED
	}
	
	if(get_boss_index()==id)
	{
		ChatColor(id, "%s Босс не может восстановить жизни!", TAG)
		return PLUGIN_HANDLED
	}
	
	if(g_health_count[id] > get_pcvar_num(pCvarCount))
	{
		ChatColor(id, "%s Восстановить жизни можно !g3 !yраза!", TAG)
		return PLUGIN_HANDLED
	}
	
	set_user_health(id, floatround(get_zombie_maxhelth(id)))
	
	cs_set_user_money(id, cs_get_user_money(id) - get_pcvar_num(pCvarCost))
	
	g_health_count[id]++
	
	static szName[32]
	get_user_name(id, szName, charsmax(szName))
	
	for(new i = 1; i <= g_maxplayers; i++)
	{
		if(!is_user_connected(i))
			continue
			
		if(i == id)
			ChatColor(i, "%s Вы восстановили^3 HP", TAG)
		else
			ChatColor(i, "%s Зомби ^4%s ^1восстановил^3 HP", TAG, szName)
	}
	return PLUGIN_HANDLED
}

stock ChatColor(const id, const input[], any:...) {
	new count = 1, players[32]
	static msg[191]
	vformat(msg, 190, input, 3)
	replace_all(msg, 190, "!g", "^4") 
	replace_all(msg, 190, "!y", "^1") 
	replace_all(msg, 190, "!team", "^3")
	if (id) players[0] = id; else get_players(players, count, "ch"); {
		for (new i = 0; i < count; i++) {
			if (is_user_connected(players[i])) {
				message_begin(MSG_ONE_UNRELIABLE, g_msgSayText, _, players[i])
				write_byte(players[i]);
				write_string(msg);
				message_end();
			}
		}
	}
}