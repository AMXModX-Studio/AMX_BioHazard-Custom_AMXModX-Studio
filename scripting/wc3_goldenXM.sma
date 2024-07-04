#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <fun>
#include <hamsandwich>
#include <war3ft_natives.inc>

forward event_antidot(id)
forward event_infect(victim, attacker)

new const g_item_name[] = {"Золотой Дробовик"}
#define is_valid_player(%1) (1 <= %1 <= 32)

new XM_V_MODEL[] = "models/wc3_Shop/golden_xm/v_golden_xm.mdl"
new XM_P_MODEL[] = "models/wc3_Shop/golden_xm/p_golden_xm.mdl"
new XM_W_MODEL[] = "models/wc3_Shop/golden_xm/w_golden_xm.mdl"

#define XO_WEAPON 4
#define XO_PLAYER 5
#define m_rgpPlayerItems_CWeaponBox 34
#define m_pNext				42
#define m_iId 						43
#define m_rgpPlayerItems_CBasePlayer	367

new cvar_dmgmultiplier

new bool:g_HasXm[33], bool:g_bHasXM[33]

new g_itemid_xm
new iCvarItemCost,iCvarOnOffItem

#define WK 9999

public plugin_precache()
{
	precache_model(XM_V_MODEL);
	precache_model(XM_P_MODEL);
	precache_model(XM_W_MODEL);
}	

public plugin_init()
{
	cvar_dmgmultiplier = register_cvar("goldenXm_dmg_multiplier", "2")
	iCvarItemCost = register_cvar("wc3_Xm_cost", "4500");
	iCvarOnOffItem = register_cvar("wc3_Xm_on_off", "1");
	g_itemid_xm = wc3_register_extra_item(g_item_name,get_pcvar_num(iCvarItemCost),iCvarOnOffItem,1);
	register_concmd("amx_giveXm", "give_Xm", ADMIN_RCON, "<name/id>");

	register_plugin("Golden Ak 47", "1.0", "AlejandroSk")
	register_event("DeathMsg", "Death", "a")
	register_event("WeapPickup","checkModel","b","1=19")
	register_event("CurWeapon","checkWeapon","be","1=1")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage")
	register_forward(FM_SetModel, "fw_SetModel")
	RegisterHam ( Ham_Item_AttachToPlayer, "weapon_xm1014", "fw_Item_AttachToPlayer" )
	register_event ( "HLTV", "ev_RoundStart", "a", "1=0", "2=0" )
}

public ev_RoundStart ()
{
	new iPlayers[32], iNum
	get_players ( iPlayers, iNum )

	for ( --iNum; iNum >= 0; --iNum )
		g_bHasXM[iPlayers[iNum]] = false
}

public plugin_natives ()
	register_native ( "buy_xm", "native_buy_xm" )

public native_buy_xm ( plugin_id, num_params )
{
	new id = get_param ( 1 )

	if ( !is_user_connected ( id ) )
		return false
		
	giveXm(id)
	return true
}

public client_connect(id)
{
	g_HasXm[id] = false
	g_bHasXM[id] = false
}

public client_disconnect(id)
{
	g_HasXm[id] = false
	g_bHasXM[id] = false
}

public Death()
{
	g_HasXm[read_data(2)] = false
	g_bHasXM[read_data(2)] = false
}

public event_antidot(id)
{
	if(g_bHasXM[id])
	{
		g_bHasXM[id] = false
		giveXm(id)
	}
}

public event_infect(victim, attacker)
{
	if(g_HasXm[victim])
	{
		g_bHasXM[victim] = true
		g_HasXm[victim] = false
	}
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
			g_HasXm[id] = false
			engfunc ( EngFunc_SetModel, ent, XM_W_MODEL )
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
		g_HasXm[id] = true

	return HAM_IGNORED
}

public checkModel(id)
{
	if ( !g_HasXm[id] )
		return PLUGIN_HANDLED
	
	new szWeapID = read_data(2)
	
	if ( szWeapID == CSW_XM1014 && g_HasXm[id] == true )
	{
		set_pev(id, pev_viewmodel2, XM_V_MODEL)
		set_pev(id, pev_weaponmodel2, XM_P_MODEL)
	}
	return PLUGIN_HANDLED
}

public wc3_extra_item_selected(id, itemid)
	if (itemid == g_itemid_xm && is_user_alive(id))
		giveXm(id)

public giveXm(id)
{
	Player_DropWeapons ( id, 1 )
	new iWeapon = give_item(id, "weapon_xm1014")
	set_pev(iWeapon, pev_impulse, WK)
	g_HasXm[id] = true
}

public give_Xm(id, level, cid)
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
	giveXm(player)
	return PLUGIN_CONTINUE
}	

public checkWeapon(id)
{
	new plrClip, plrAmmo
	new plrWeapId
	
	plrWeapId = get_user_weapon(id, plrClip , plrAmmo)
	
	if (plrWeapId == CSW_XM1014 && g_HasXm[id])
		checkModel(id)
	else 
		return PLUGIN_CONTINUE
		
	return PLUGIN_HANDLED
}

public fw_TakeDamage(victim, inflictor, attacker, Float:damage)
{
	if(inflictor != attacker) return;
	if ( is_valid_player( attacker ) && get_user_weapon(attacker) == CSW_XM1014 && g_HasXm[attacker] )
	{
		SetHamParamFloat(4, damage * get_pcvar_float( cvar_dmgmultiplier ) )
	}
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