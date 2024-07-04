#include <amxmodx>
#include <amxmisc>
#include <engine>
#include <xs>
#include <fakemeta>
#include <fun>
#include <hamsandwich>
#include <cstrike>
#include <war3ft_natives.inc>

forward event_antidot(id)
forward event_infect(victim, attacker)

new const g_item_name[] = {"Золотая M4A1"}
#define is_valid_player(%1) (1 <= %1 <= 32)

new M4_V_MODEL[64] = "models/wc3_Shop/golden_m4a1/v_gold_m4a1.mdl"
new M4_P_MODEL[64] = "models/wc3_Shop/golden_m4a1/p_gold_m4a1.mdl"
new M4_W_MODEL[64] = "models/wc3_Shop/golden_m4a1/w_gold_m4a1.mdl"

#define XO_WEAPON 4
#define XO_PLAYER 5
#define m_rgpPlayerItems_CWeaponBox 34
#define m_pNext				42
#define m_iId 						43
#define m_rgpPlayerItems_CBasePlayer	367

/* Pcvars */
new cvar_dmgmultiplier, cvar_goldbullets,  cvar_custommodel

new bool:g_HasAk[33], bool:g_bHasGM[33]

new bullets[ 33 ]

new g_itemid_m4;
//Переменные
new iCvarItemCost,iCvarOnOffItem;

// Sprite
new m_spriteTexture

#define WK 5123

public plugin_init()
{
	
	/* CVARS */
	cvar_dmgmultiplier = register_cvar("goldenm4_dmg_multiplier", "2")
	cvar_custommodel = register_cvar("goldenm4_custom_model", "1")
	cvar_goldbullets = register_cvar("goldenm4_gold_bullets", "0")
	iCvarItemCost = register_cvar("wc3_m4_cost", "4500");
	iCvarOnOffItem = register_cvar("wc3_m4_on_off", "1");
	register_concmd("amx_givem4", "give_m4", ADMIN_RCON, "<name/id>");
	g_itemid_m4 = wc3_register_extra_item(g_item_name,
        get_pcvar_num(iCvarItemCost),iCvarOnOffItem,1);

	// Register The Plugin
	register_plugin("Golden m4", "1.0", "AlejandroSk")
	// Death Msg
	register_event("DeathMsg", "Death", "a")
	// Weapon Pick Up
	register_event("WeapPickup","checkModel","b","1=19")
	// Current Weapon Event
	register_event("CurWeapon","checkWeapon","be","1=1", "2=22")
	register_event("CurWeapon", "make_tracer", "be", "1=1", "3>0")
	// Ham TakeDamage
	RegisterHam(Ham_TakeDamage, "player", "fw_TakeDamage")
	register_forward(FM_SetModel, "fw_SetModel")
	RegisterHam ( Ham_Item_AttachToPlayer, "weapon_m4a1", "fw_Item_AttachToPlayer" )
	register_event ( "HLTV", "ev_RoundStart", "a", "1=0", "2=0" )
}

public ev_RoundStart ()
{
	new iPlayers[32], iNum
	get_players ( iPlayers, iNum )

	for ( --iNum; iNum >= 0; --iNum )
		g_bHasGM[iPlayers[iNum]] = false
}

public client_connect(id)
{
	g_HasAk[id] = false
	g_bHasGM[id] = false
}

public client_disconnect(id)
{
	g_HasAk[id] = false
	g_bHasGM[id] = false
}

public Death()
{
	g_HasAk[read_data(2)] = false
	g_bHasGM[read_data(2)] = false
}

public event_antidot(id)
{
	if(g_bHasGM[id])
	{
		g_bHasGM[id] = false
		givem4(id)
	}
}

public event_infect(victim, attacker)
{
	if(g_HasAk[victim])
	{
		g_bHasGM[victim] = true
		g_HasAk[victim] = false
	}
}

public plugin_precache()
{
	precache_model(M4_V_MODEL)
	precache_model(M4_P_MODEL)
	precache_model(M4_W_MODEL)
}

public fw_SetModel(model_entity, model[])
{
	if(!is_valid_ent(model_entity))
		return FMRES_IGNORED

	new id; id = pev(model_entity, pev_owner)
		
	if(!equal(model, "models/w_m4a1.mdl") || !g_HasAk[id])
		return FMRES_IGNORED

	entity_set_int(find_ent_by_owner(-1, "weapon_m4a1", model_entity), EV_INT_impulse, WK)	
	entity_set_model(model_entity, M4_W_MODEL)
	
	g_HasAk[id] = false
	
	return FMRES_SUPERCEDE
}
	

public fw_Item_AttachToPlayer(entity, id)
{
	if(entity_get_int(entity, EV_INT_impulse) != WK)
		return HAM_IGNORED

	entity_set_int(entity, EV_INT_impulse, 0)
	
	g_HasAk[id] = true
	
	return HAM_HANDLED
}

public checkModel(id)
{
	if ( !g_HasAk[id] )
		return PLUGIN_HANDLED
	
	new szWeapID = read_data(2)
	
	if ( szWeapID == CSW_M4A1 && g_HasAk[id] == true && get_pcvar_num(cvar_custommodel) )
	{
		set_pev(id, pev_viewmodel2, M4_V_MODEL)
		set_pev(id, pev_weaponmodel2, M4_P_MODEL)
	}
	return PLUGIN_HANDLED
}

public wc3_extra_item_selected(id, itemid)  
{  
	if (itemid == g_itemid_m4 && is_user_alive(id))  
	{  
		givem4(id);
	}  
} 

public givem4(id)
{
	Player_DropWeapons ( id, 1 )
	g_HasAk[id] = true
	give_item(id, "weapon_m4a1")
}


public give_m4(id, level, cid)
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
	givem4(player)
	return PLUGIN_CONTINUE
}

public checkWeapon(id)
{
	if (g_HasAk[id])
		checkModel(id)

	return PLUGIN_CONTINUE
}



public fw_TakeDamage(victim, inflictor, attacker, Float:damage)
{
	if(inflictor != attacker) return;
	if ( is_valid_player( attacker ) && get_user_weapon(attacker) == CSW_M4A1 && g_HasAk[attacker] )
	{
		SetHamParamFloat(4, damage * get_pcvar_float( cvar_dmgmultiplier ) )
	}
}


public make_tracer(id)
{
	if (get_pcvar_num(cvar_goldbullets))
	{
		new clip,ammo
		new wpnid = get_user_weapon(id,clip,ammo)
		new pteam[16]
		
		get_user_team(id, pteam, 15)
		
		if ((bullets[id] > clip) && (wpnid == CSW_M4A1) && g_HasAk[id]) 
		{
			new vec1[3], vec2[3]
			get_user_origin(id, vec1, 1) // origin; your camera point.
			get_user_origin(id, vec2, 4) // termina; where your bullet goes (4 is cs-only)
			
			
			//BEAMENTPOINTS
			message_begin( MSG_BROADCAST,SVC_TEMPENTITY)
			write_byte (0)     //TE_BEAMENTPOINTS 0
			write_coord(vec1[0])
			write_coord(vec1[1])
			write_coord(vec1[2])
			write_coord(vec2[0])
			write_coord(vec2[1])
			write_coord(vec2[2])
			write_short( m_spriteTexture )
			write_byte(1) // framestart
			write_byte(5) // framerate
			write_byte(2) // life
			write_byte(10) // width
			write_byte(0) // noise
			write_byte( 255 )     // r, g, b
			write_byte( 215 )       // r, g, b
			write_byte( 0 )       // r, g, b
			write_byte(200) // brightness
			write_byte(150) // speed
			message_end()
		}
		
		bullets[id] = clip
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