#include <amxmodx>
#include <cstrike>
#include <hamsandwich>
#include <biohazard>

#define DAMAGE 500
#define MONEY 100

const _ADMIN          = ADMIN_CHAT;
const MAX_MONEY       = 50000;
const MAX_ADMIN_MONEY = 100000;

new g_iDamage[33]

public plugin_init ()
{
	register_plugin ( "Damage money", "1.0", "QooQa" )

	RegisterHam ( Ham_TakeDamage, "player", "fw_PlayerTakeDamage_Post", 1 )
}

public client_putinserver ( id )
{
	g_iDamage[id] = 0
}

public fw_PlayerTakeDamage_Post ( victim, inflictor, attacker, Float:damage, damagebits )
{
	if ( victim == attacker || !is_user_connected ( attacker ) )
		return HAM_IGNORED

	if ( is_user_zombie ( attacker ) || !is_user_zombie ( victim ) )
		return HAM_IGNORED

	g_iDamage[attacker] += floatround ( damage )

	while ( g_iDamage[attacker] >= DAMAGE )
	{
		static max_money;
		max_money =  (get_user_flags(attacker) & _ADMIN) ? MAX_ADMIN_MONEY : MAX_MONEY;
		
		cs_set_user_money (attacker, min ( max_money, cs_get_user_money ( attacker ) + MONEY ), 1 )

		g_iDamage[attacker] -= DAMAGE
	}

	return HAM_IGNORED
}