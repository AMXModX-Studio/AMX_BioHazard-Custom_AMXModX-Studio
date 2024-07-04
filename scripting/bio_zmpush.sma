#include <amxmodx>
#include <fakemeta>
#include <hamsandwich>
#include <biohazard>

#define PPOWER_1 100
#define PPOWER_2 300

#define MAX_DISTANCE 60

#define XO_WEAPON	4
#define m_pPlayer		41

public plugin_init ()
{
	register_plugin ( "[BIO] ZM Push", "1.0", "QooQa" )

	RegisterHam ( Ham_Weapon_PrimaryAttack, "weapon_knife", "fw_Weapon_PrimaryAttack_Post", 1 )
	RegisterHam ( Ham_Weapon_SecondaryAttack, "weapon_knife", "fw_Weapon_SecondaryAttack_Post", 1 )
}

public fw_Weapon_PrimaryAttack_Post ( ent )
{
	if ( pev_valid ( ent ) != 2 )
		return HAM_IGNORED

	new id = get_pdata_cbase ( ent, m_pPlayer, XO_WEAPON )

	if ( pev_valid ( id ) != 2 || !is_user_zombie ( id ) )
		return HAM_IGNORED

	new iTarget, iBody
	get_user_aiming ( id, iTarget, iBody, MAX_DISTANCE )

	if ( !iTarget || !iBody || !is_user_zombie ( iTarget ) )
		return HAM_IGNORED

	PushPlayer ( id, iTarget, PPOWER_1 )

	return HAM_IGNORED
}

public fw_Weapon_SecondaryAttack_Post ( ent )
{
	if ( pev_valid ( ent ) != 2 )
		return HAM_IGNORED

	new id = get_pdata_cbase ( ent, m_pPlayer, XO_WEAPON )

	if ( pev_valid ( id ) != 2 || !is_user_zombie ( id ) )
		return HAM_IGNORED

	new iTarget, iBody
	get_user_aiming ( id, iTarget, iBody, MAX_DISTANCE )

	if ( !iTarget || !iBody || !is_user_zombie ( iTarget ) )
		return HAM_IGNORED

	PushPlayer ( id, iTarget, PPOWER_2 )

	return HAM_IGNORED
}

PushPlayer ( id, target, power )
{
	new Float:fVelocity[3]
	velocity_by_aim ( id, power, fVelocity )
	set_pev ( target, pev_velocity, fVelocity )
}