/*Thanks Safety1st for help:)*/

#include <amxmodx>
#include <amxmisc>
#include <hamsandwich>
#include <fakemeta>
#include <biohazard>

#if AMXX_VERSION_NUM < 183
#include <dhudmessage>
#endif

#define PLUGIN "biohazard notifier"
#define VERSION "1.2"
#define AUTHOR "voed"

#define CHECK_COOLDOWN 5
#define VIP_FLAG ADMIN_CHAT
#define MAXMONEY 50000
#define MAXMONEY_VIP 100000

#define OFFSET_CSMONEY 115
#define fm_get_user_money(%1) get_pdata_int(%1, OFFSET_CSMONEY)

new pcv_min_health
new g_minhealth
new NextMsgTime[33]
new notified[33]

public plugin_init() {
	register_plugin(PLUGIN, VERSION, AUTHOR)
	
	RegisterHam ( Ham_TakeDamage, "player", "takeDamage", 1)
	RegisterHam(Ham_Spawn, "player", "player_respawn", 1)
	pcv_min_health = register_cvar("zm_notifier_minhealth", "1000")
}
public plugin_cfg()
{
	g_minhealth = get_pcvar_num(pcv_min_health)
}
public player_respawn(id)
{
	if(!is_user_alive(id))
		return PLUGIN_CONTINUE
		
	new money = fm_get_user_money(id)
	new maxmoney
	if(get_user_flags(id) & VIP_FLAG)
	{
		maxmoney = MAXMONEY_VIP
	}
	else
		maxmoney = MAXMONEY
		
	if(money==maxmoney)
	{
		set_task(1.0, "task_money", id)
	}
	return PLUGIN_CONTINUE
}
public task_money(id)
{
		set_dhudmessage( 0, 238, 118, -1.0, 0.75, 0, 0.0, 5.5, 0.0, 0.0);
		show_dhudmessage( id, "У вас максимальное количество денег, пора бы потратить их!");
			
		client_cmd(id ,"spk buttons/bell1.wav")
}
public takeDamage( victim, weapon, attacker, Float:damage, damagebits )
{
	if(!is_user_alive(victim) || !is_user_zombie(victim))
		return HAM_IGNORED
	new health = pev(victim, pev_health)
		
	if(health < g_minhealth && !notified[victim])
	{	
		new flTime = get_systime()
		if( flTime > NextMsgTime[victim] ) 
		{

			set_dhudmessage( 0, 160, 0, -1.0, 0.75, 0, 0.0, 4.5, 0.0, 0.0 );
			show_dhudmessage( victim, "У вас осталось %d здоровья!", health );
			
			client_cmd(victim,"spk buttons/bell1.wav")
			notified[victim] = true
			
			NextMsgTime[victim] = flTime + CHECK_COOLDOWN
		}
	} 
	else if(health > g_minhealth)
			notified[victim] = false

	return HAM_IGNORED
}

/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
