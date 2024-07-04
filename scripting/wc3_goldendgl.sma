#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <fun>
#include <hamsandwich>
//#include <war3ft_natives.inc>
native wc3_register_extra_item(const name[], cost,onoff,messagebuy);
native wc3_buy_extra_item(idUser, idItem);
forward event_antidot(id)
forward event_infect(victim, attacker)

new const g_item_name[] = {"Золотой Deagle"}
#define is_valid_player(%1) (1 <= %1 <= 32)

new DGL_V_MODEL[] = "models/wc3_Shop/golden_deagle/v_golden_deagle.mdl"
new DGL_P_MODEL[] = "models/wc3_Shop/golden_deagle/p_golden_deagle.mdl"
new DGL_W_MODEL[] = "models/wc3_Shop/golden_deagle/w_golden_deagle.mdl"

#define XO_WEAPON 4
#define XO_PLAYER 5
#define m_rgpPlayerItems_CWeaponBox 34
#define m_pNext				42
#define m_iId 						43
#define m_rgpPlayerItems_CBasePlayer	367

new cvar_dmgmultiplier

new bool:g_HasDGL[33], bool:g_bHasGD[33]

new g_itemid_deagle
new iCvarItemCost,iCvarOnOffItem

#define WK 4444

public plugin_precache()
{
	precache_model(DGL_V_MODEL);
	precache_model(DGL_P_MODEL);
	precache_model(DGL_W_MODEL);
}	

public plugin_init()
{
	cvar_dmgmultiplier = register_cvar("goldendg_dmg_multiplier", "2")
	iCvarItemCost = register_cvar("wc3_deagle_cost", "1500");
	iCvarOnOffItem = register_cvar("wc3_deagle_on_off", "1");
	g_itemid_deagle = wc3_register_extra_item(g_item_name,get_pcvar_num(iCvarItemCost),iCvarOnOffItem,1);
	register_concmd("amx_givedeagle", "give_deagle", ADMIN_RCON, "<name/id>");

	register_plugin("Golden Deagle", "1.1", "AlejandroSk / di.alyabev")
	register_event("DeathMsg", "Death", "a")
	register_event("WeapPickup","checkModel","b","1=19")
	register_event("CurWeapon","checkWeapon","be","1=1")

	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage")
	RegisterHam(Ham_Spawn, "player", "fw_Spawn", 1);
	register_forward(FM_SetModel, "fw_SetModel")
	RegisterHam ( Ham_Item_AttachToPlayer, "weapon_deagle", "fw_Item_AttachToPlayer" )
	register_event ( "HLTV", "ev_RoundStart", "a", "1=0", "2=0" )
}

public ev_RoundStart ()
{
	new iPlayers[32], iNum
	get_players ( iPlayers, iNum )

	for ( --iNum; iNum >= 0; --iNum )
		g_bHasGD[iPlayers[iNum]] = false
}

public plugin_natives ()
	register_native ( "buy_ak", "native_buy_ak" )

public native_buy_ak ( plugin_id, num_params )
{
	new id = get_param ( 1 )

	if ( !is_user_connected ( id ) )
		return false
		
	givedeagle(id)
	return true
}

public client_connect(id)
{
	g_HasDGL[id] = false
	g_bHasGD[id] = false
}

public client_disconnect(id)
{
	g_HasDGL[id] = false
	g_bHasGD[id] = false
}

public fw_Spawn(id)
{
	if(is_user_alive(id) && get_user_flags(id) & ADMIN_LEVEL_C)
	{
		givedeagle(id);
	}
}

public Death()
{
	g_HasDGL[read_data(2)] = false
	g_bHasGD[read_data(2)] = false
}

public event_antidot(id)
{
	if(g_bHasGD[id])
	{
		g_bHasGD[id] = false
		givedeagle(id)
	}
}

public event_infect(victim, attacker)
{
	if(g_HasDGL[victim])
	{
		g_bHasGD[victim] = true
		g_HasDGL[victim] = false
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
			g_HasDGL[id] = false
			engfunc ( EngFunc_SetModel, ent, DGL_W_MODEL )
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
		g_HasDGL[id] = true

	return HAM_IGNORED
}

public checkModel(id)
{
	if ( !g_HasDGL[id] )
		return PLUGIN_HANDLED
	
	new szWeapID = read_data(2)
	
	if ( szWeapID == CSW_DEAGLE && g_HasDGL[id] == true )
	{
		set_pev(id, pev_viewmodel2, DGL_V_MODEL)
		set_pev(id, pev_weaponmodel2, DGL_P_MODEL)
	}
	return PLUGIN_HANDLED
}

public wc3_extra_item_selected(id, itemid)
	if (itemid == g_itemid_deagle && is_user_alive(id))
		givedeagle(id)

public givedeagle(id)
{
	Player_DropWeapons ( id, 2 )
	new iWeapon = give_item(id, "weapon_deagle")
	set_pev(iWeapon, pev_impulse, WK)
	g_HasDGL[id] = true
}

public give_deagle(id, level, cid)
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
	givedeagle(player)
	return PLUGIN_CONTINUE
}	

public checkWeapon(id)
{
	new plrClip, plrAmmo
	new plrWeapId
	
	plrWeapId = get_user_weapon(id, plrClip , plrAmmo)
	
	if (plrWeapId == CSW_DEAGLE && g_HasDGL[id])
		checkModel(id)
	else 
		return PLUGIN_CONTINUE
		
	return PLUGIN_HANDLED
}

public fw_TakeDamage(victim, inflictor, attacker, Float:damage)
{
	if(inflictor != attacker) return;
	if ( is_valid_player( attacker ) && get_user_weapon(attacker) == CSW_DEAGLE && g_HasDGL[attacker] )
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
