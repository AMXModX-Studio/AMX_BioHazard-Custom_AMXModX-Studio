#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <fun>
#include <hamsandwich>
#include <war3ft_natives.inc>

forward event_antidot(id)
forward event_infect(victim, attacker)

#define is_valid_player(%1) (1 <= %1 <= 32)

new KL_V_MODEL[64] = "models/wc3_Shop/goldenawp/v_goldenawp.mdl"
new KL_P_MODEL[64] = "models/wc3_Shop/goldenawp/p_goldenawp.mdl"
new KL_W_MODEL[64] = "models/wc3_Shop/goldenawp/w_goldenawp.mdl"

#define XO_WEAPON 4
#define XO_PLAYER 5
#define m_rgpPlayerItems_CWeaponBox 34
#define m_pNext				42
#define m_iId 						43
#define m_rgpPlayerItems_CBasePlayer	367

/* Pcvars */
new cvar_dmgmultiplier

// Item ID
new g_itemid_awp
new const g_item_name[] = {"Золотое AWP"}

new iCvarItemCost,iCvarOnOffItem;
new bool:g_HasDg[33], bool:g_bHasGA[33]

#define WK 1111

public plugin_init()
{
	cvar_dmgmultiplier = register_cvar("zp_goldenawp_dmg_multiplier", "2")
	register_plugin("Golden Awp", "1.1", "Davidoff")
	register_concmd("amx_giveawp", "giveawp", ADMIN_RCON, "<name/id>");
	iCvarItemCost = register_cvar("wc3_awp_cost", "4000");
	iCvarOnOffItem = register_cvar("wc3_awp_on_off", "1");
	g_itemid_awp = wc3_register_extra_item(g_item_name, get_pcvar_num(iCvarItemCost),iCvarOnOffItem,1);	
	register_event("DeathMsg", "Death", "a")
	register_event("WeapPickup","checkModel","b","1=19")
	register_event("CurWeapon","checkWeapon","be","1=1")
	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage")
	register_forward(FM_SetModel, "fw_SetModel")
	RegisterHam ( Ham_Item_AttachToPlayer, "weapon_awp", "fw_Item_AttachToPlayer" )
	register_event ( "HLTV", "ev_RoundStart", "a", "1=0", "2=0" )
}

public ev_RoundStart ()
{
	new iPlayers[32], iNum
	get_players ( iPlayers, iNum )

	for ( --iNum; iNum >= 0; --iNum )
		g_bHasGA[iPlayers[iNum]] = false
}

public event_antidot(id)
{
	if(g_bHasGA[id])
	{
		g_bHasGA[id] = false
		give_gawp(id)
	}
}

public event_infect(victim, attacker)
{
	if(g_HasDg[victim])
	{
		g_bHasGA[victim] = true
		g_HasDg[victim] = false
	}
}

public client_connect(id)
{
	g_HasDg[id] = false
	g_bHasGA[id] = false
}

public client_disconnect(id)
{
	g_HasDg[id] = false
	g_bHasGA[id] = false
}

public Death()
{
	g_HasDg[read_data(2)] = false
	g_bHasGA[read_data(2)] = false
}

public plugin_precache()
{
	precache_model(KL_V_MODEL)
	precache_model(KL_P_MODEL)
	precache_model(KL_W_MODEL)
}

public checkModel(id)
{
	
	new szWeapID = read_data(2)
	
	if ( szWeapID == CSW_AWP && g_HasDg[id] == true )
	{
		set_pev(id, pev_viewmodel2, KL_V_MODEL)
		set_pev(id, pev_weaponmodel2, KL_P_MODEL)
	}
	return PLUGIN_HANDLED
}

public checkWeapon(id)
{
	new plrClip, plrAmmo
	new plrWeapId
	
	plrWeapId = get_user_weapon(id, plrClip , plrAmmo)
	
	if (plrWeapId == CSW_AWP && g_HasDg[id])
	{
		checkModel(id)
	}
	else 
	{
		return PLUGIN_CONTINUE
	}
	return PLUGIN_HANDLED
}



public fw_TakeDamage(victim, inflictor, attacker, Float:damage)
{
	if(inflictor != attacker) return;
	if ( is_valid_player( attacker ) && get_user_weapon(attacker) == CSW_AWP && g_HasDg[attacker] )
	{
		SetHamParamFloat(4, damage * get_pcvar_float( cvar_dmgmultiplier ) )
	}
}


public wc3_extra_item_selected(id, itemid)  
{  
    if (itemid == g_itemid_awp && is_user_alive(id))  
    {  
		give_gawp(id)
    }  
} 

public giveawp(id, level, cid)
{
	if(!cmd_access(id, level, cid, 2))
		return PLUGIN_HANDLED
		
	new arg[32]; read_argv(1, arg, 31)
	new player = cmd_target(id, arg, 7)
	if(!player)
	{
		console_print(id, "[Minigun] Give Minigun Failed") 
		return PLUGIN_HANDLED

	}
	give_gawp(player)
	return PLUGIN_CONTINUE
}

give_gawp(id)
{
	Player_DropWeapons ( id, 1 )
	new iWeapon = give_item(id, "weapon_awp")
	set_pev(iWeapon, pev_impulse, WK)
	g_HasDg[id] = true
}

public fw_SetModel ( ent, model[] )
{
	if ( pev_valid ( ent ) != 2 )
		return FMRES_IGNORED

	if ( strlen ( model ) < 8 )
		return FMRES_IGNORED

	if ( model[7] != 'w' || model[8] != '_' )
		return FMRES_IGNORED

	static sClassName[32]
	pev ( ent, pev_classname, sClassName, charsmax ( sClassName ) )
	
	if ( !equal ( sClassName, "weaponbox" ) )
		return FMRES_IGNORED

	new id = pev ( ent, pev_owner )

	if ( pev_valid ( id ) != 2 )
		return FMRES_IGNORED

	#define MAX_ITEM_TYPES 6
	
	for (new i, iItem; i < MAX_ITEM_TYPES; i++)
	{
		iItem = get_pdata_cbase ( ent, m_rgpPlayerItems_CWeaponBox + i, XO_WEAPON )
		
		if ( pev_valid ( iItem ) == 2 && pev(iItem, pev_impulse) == WK )
		{
			g_HasDg[id] = false
			engfunc ( EngFunc_SetModel, ent, KL_W_MODEL )
			return FMRES_SUPERCEDE
		}
	}

	return FMRES_IGNORED
}

public fw_Item_AttachToPlayer ( ent, id )
{
	if ( pev_valid ( ent ) !=2 || !is_user_alive ( id ) )
		return HAM_IGNORED

	if ( pev ( ent, pev_impulse ) == WK )
		g_HasDg[id] = true

	return HAM_IGNORED
}

Player_DropWeapons(const iPlayer, const iSlot)
{
	new szWeaponName[32], iItem = get_pdata_cbase(iPlayer, m_rgpPlayerItems_CBasePlayer + iSlot, XO_PLAYER);

	while (pev_valid(iItem) == 2)
	{
		pev(iItem, pev_classname, szWeaponName, charsmax(szWeaponName));
		engclient_cmd(iPlayer, "drop", szWeaponName);

		iItem = get_pdata_cbase(iItem, m_pNext, XO_WEAPON);
	}
}