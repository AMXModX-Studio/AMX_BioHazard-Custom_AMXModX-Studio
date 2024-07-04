#include <amxmodx>
#include <amxmisc>
#include <engine>
#include <cstrike>
#include <biohazard>
#include <hamsandwich>
#include <fakemeta_util>
#include <fun>

#define PLUGIN "Force Field Grenade"
#define VERSION "v1.6"
#define AUTHOR "lucas_7_94"

/** pId */
#define IsValidPev(%1) (bool:(pev_valid(%1) == 2))

#pragma tabsize 0

#define CAMPO_TASK
#define CAMPO_ROUND

#define MODEL_TASK_DELETE	64665

new const NADE_TYPE_CAMPO = 7000

new const model_grenade[] = "models/biozm/aura/v_auragren.mdl"
new const model_grenade_w[] = "models/biozm/aura/w_auragren.mdl"
new const model_grenade_p[] = "models/biozm/aura/p_auragren.mdl"
new g_bomb[33], g_had_bomb[33]
new g_raund_bomb_num[33];
new const model[] = "models/biozm/aura/aura.mdl"

new const entclas[] = "campo_grenade_forze"
new g_trailSpr
const m_pPlayer = 41;

new cvar_push,cvar_bomb_num,cvar_bomb_cost;

new g_SayText
new const sprite_grenade_trail[] = "sprites/laserbeam.spr"

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	register_clcmd("say /sf", "func_buy_sf")
	register_clcmd("say_team /sf", "func_buy_sf")
	
	RegisterHam(Ham_Think, "grenade", "fw_ThinkGrenade")
	RegisterHam(Ham_Killed, "player", "fw_PlayerKilled")
	
	register_forward(FM_SetModel, "FmHook_SetModel", 0)
	RegisterHam( Ham_Item_Deploy, "weapon_smokegrenade", "FwdHamSmokeDeploy", 1 );
	
	register_touch(entclas, "player", "entity_touch")
	// register_event("HLTV", "event_round_start", "a", "1=0", "2=0")
	register_logevent("LogEvent_RoundStart", 2, "1=Round_Start");
	
	register_event("CurWeapon","checkWeapon","be","1=1")
	
	register_concmd("amx_shieldforce", "givebomb", ADMIN_RCON, "<name/id>");
	
	g_SayText = get_user_msgid("SayText")
	register_cvar("zp_shield_creator", AUTHOR, FCVAR_SERVER)
	cvar_push = register_cvar("zm_forze_push", "6.5")
	cvar_bomb_num = register_cvar("zm_forze_bomb_num", "2")
	cvar_bomb_cost = register_cvar("zm_forze_cost", "1")
}

public LogEvent_RoundStart()
{
	#if defined CAMPO_ROUND
		remove_entity_name(entclas)
	#endif
	
	// arrayset( g_bomb, 0, 33 );
	arrayset( g_raund_bomb_num, get_pcvar_num(cvar_bomb_num), 33 );  //Ограничение бомб за раунд за раунд.
}

public plugin_precache()
{
	g_trailSpr = engfunc(EngFunc_PrecacheModel, sprite_grenade_trail)
	
	engfunc(EngFunc_PrecacheModel, model_grenade)
	engfunc(EngFunc_PrecacheModel, model)
	
	engfunc(EngFunc_PrecacheModel, model_grenade_w)
	engfunc(EngFunc_PrecacheModel, model_grenade_p)
}

public client_putinserver(id)
{
	g_bomb[id] = 0;
	g_had_bomb[id] = false;
	g_raund_bomb_num[id] = get_pcvar_num(cvar_bomb_num);
}

public client_disconnect(id)
{
	g_bomb[id] = 0;
	g_had_bomb[id] = false;
	g_raund_bomb_num[id] = get_pcvar_num(cvar_bomb_num);
}

public event_infect ( victim, attacker )
{
	if ( g_bomb [ victim ] )
	{
		g_bomb [ victim ] = 0
		g_had_bomb [ victim ] = 1
	}
}

public event_antidot(id)
{
	if(g_had_bomb[id])
	{
		g_had_bomb[ id ] = false
		give_bomb(id)
	}
}
public func_buy_sf(id)
{
	if(user_has_weapon(id, CSW_SMOKEGRENADE))
	{
		Color(id, "!t[!gShop!t] !yУ вас есть другая граната !"); return PLUGIN_HANDLED;
	}
	if ( g_bomb[id] >= 1 )
	{
		Color(id, "!t[!gShop!t] !yУ вас уже есть !gЗащитная аура")
	}
	else if(!sf_buy ( id, 0, get_pcvar_num(cvar_bomb_cost) ))
	{
		Color(id, "!t[!gShop!t] !yУ вас недостаточно средств для покупки !gЗащитной ауры")
	}
	else if(g_raund_bomb_num[id] <= 0)
	{
		Color(id, "!t[!gShop!t] !yВы купили максимум !gЗащитных аур !yза раунд ")
	}
	else if ( is_user_zombie ( id ) )
	{
		Color ( id, "!t[!gShop!t] !yВы зомби" )
		return PLUGIN_HANDLED
	}
	else 
	{
		give_bomb(id)
	}
	
	return PLUGIN_HANDLED
}


give_bomb(id)
{		
	g_bomb [ id ]++; // = true; // Для возможности покупать много гранат.
	g_raund_bomb_num[id]--;
	new clip,ammo //для работы функции.
	get_user_ammo(id,CSW_SMOKEGRENADE,clip,ammo)
	
	if(!ammo) // Если гранат небыло выдаём одну.
	{
		give_item ( id, "weapon_smokegrenade" ); engclient_cmd(id, "weapon_smokegrenade");
	}
	else //Если гранаты есть даём дополнительную.
	{
		cs_set_user_bpammo(id, CSW_SMOKEGRENADE, ammo++);
	}
		
	sf_buy ( id, 1, get_pcvar_num(cvar_bomb_cost) )
		
	#if defined CAMPO_ROUND
		Color(id, "!t[!gShop!t] !y Вы купили !gЗащитную ауру!y!")
	#else
		Color(id, "!t[!gShop!t] !y Вы получили !gЩИТ!y до смены карты.")
	#endif
}

public fw_PlayerKilled(victim, attacker, shouldgib) 
{
	g_bomb[victim] = 0
	g_had_bomb[victim] = 0
}


public givebomb(id, level, cid)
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
	// give_bomb(player)
	
	g_bomb [ player ]++; // = true; // Для возможности покупать много гранат.
	g_raund_bomb_num[player]--;
	new clip,ammo //для работы функции.
	get_user_ammo(player,CSW_SMOKEGRENADE,clip,ammo)
	
	if(!ammo) // Если гранат небыло выдаём одну.
	{
		give_item ( player, "weapon_smokegrenade" ); engclient_cmd(player, "weapon_smokegrenade");
	}
	else //Если гранаты есть даём дополнительную.
	{
		cs_set_user_bpammo(player, CSW_SMOKEGRENADE, ammo++);
	}
	
	return PLUGIN_CONTINUE
}	


public fw_ThinkGrenade(iEnt)
{   
	if(!pev_valid(iEnt)) return HAM_IGNORED;
	
	static Float:fDmgTime; pev(iEnt, pev_dmgtime, fDmgTime);

	new Float:flCurrentTime = get_gametime();
	if(fDmgTime > flCurrentTime) return HAM_IGNORED;
	
	if(pev(iEnt, pev_flTimeStepSound) == NADE_TYPE_CAMPO)
	{
		if((pev(iEnt, pev_flags) & FL_ONGROUND) && pev(iEnt, pev_maxspeed) < 10)
		{
			creat_ent(iEnt);
			
			if(is_valid_ent(iEnt))
				remove_entity(iEnt)

			return HAM_SUPERCEDE;
		}
	}
	return HAM_IGNORED;
}

public FwdHamSmokeDeploy(const iEntity) 
{
	if(pev_valid(iEntity) != 2 )
		return HAM_IGNORED
	
	new id = get_pdata_cbase(iEntity, m_pPlayer, 4)
	
	if(g_bomb[id])
	{
		set_pev( id, pev_viewmodel2, model_grenade )
	}
	
	return HAM_IGNORED;
}

public FmHook_SetModel(iEnt, const szModel[])
{	
	if(!pev_valid(iEnt)) return;
	
	static Float:fDmgTime; pev(iEnt, pev_dmgtime, fDmgTime)
	if(fDmgTime == 0.0) return;
	
	if(equal(szModel[7], "w_sm", 4))
	{		
		new owner = pev(iEnt, pev_owner)		
		
		if(is_user_alive(owner) && g_bomb[owner])
		{
			set_task(0.1, "change_model", iEnt)
			
			fm_set_rendering(iEnt, kRenderFxGlowShell, 0, 255, 255, kRenderNormal, 16)
			
			_UTIL_Create_BeamFollow(iEnt, g_trailSpr, 10, 10, 0, 255, 255, 500);

			set_pev(iEnt, pev_flTimeStepSound, NADE_TYPE_CAMPO)
		}
	}
	
}
public change_model(iEnt)
{
	if(is_valid_ent(iEnt))
	{
		engfunc( EngFunc_SetModel, iEnt, model_grenade_w );
	}
}

stock _UTIL_Create_BeamFollow(iEntity, pSptite, iLife, iWidth, iRed, iGreen, iBlue, iBrightness, iReliable = 0)
{
	message_begin(iReliable ? MSG_ALL : MSG_BROADCAST, SVC_TEMPENTITY);
	write_byte(TE_BEAMFOLLOW);
	write_short(iEntity);
	write_short(pSptite);
	write_byte(iLife); // 0.1's
	write_byte(iWidth);
	write_byte(iRed);
	write_byte(iGreen);
	write_byte(iBlue);
	write_byte(iBrightness);
	message_end();
}

public checkWeapon(id)
{
	if(!g_bomb[id])
		return PLUGIN_CONTINUE
		
	new plrClip, plrAmmo
	new plrWeapId
	
	plrWeapId = get_user_weapon(id, plrClip , plrAmmo)
	
	if (plrWeapId == CSW_SMOKEGRENADE)
	{
		set_pev(id, pev_viewmodel2, model_grenade)
		set_pev(id, pev_weaponmodel2, model_grenade_p)
	}
	else 
		return PLUGIN_CONTINUE
		
	return PLUGIN_HANDLED
}

public creat_ent(id)
{
	// set_cvar_num ( "zp_flare_grenades", 1 )
	
	// new iEntity = create_entity("info_target")
	new iEntity = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"));
	
	if(!is_valid_ent(iEntity))
		return;
	
	new Float: Origin[3] 
	entity_get_vector(id, EV_VEC_origin, Origin) 
	Origin[2] -= 0.00
	
	entity_set_string(iEntity, EV_SZ_classname, entclas)
	
	entity_set_vector(iEntity,EV_VEC_origin, Origin)
	entity_set_model(iEntity,model)
	set_pev(iEntity, pev_weaponmodel2, model_grenade_p)
	entity_set_int(iEntity, EV_INT_solid, SOLID_TRIGGER)
	entity_set_size(iEntity, Float: {-100.0, -100.0, -100.0}, Float: {100.0, 100.0, 100.0})
	entity_set_int(iEntity, EV_INT_renderfx, kRenderFxGlowShell)
	entity_set_int(iEntity, EV_INT_rendermode, kRenderTransAlpha)
	entity_set_float(iEntity, EV_FL_renderamt, 50.0)
	
	
	if(is_valid_ent(iEntity))
	{
		new Float:vColor[3]
		
		for(new i; i < 3; i++)
			vColor[i] = random_float(0.0, 255.0)
		
		entity_set_vector(iEntity, EV_VEC_rendercolor, vColor)
	}
	
	
	#if defined CAMPO_TASK
	set_task(20.0, "DeleteEntity", iEntity)
	#endif
	
	new owner; owner = pev(id, pev_owner);
	g_bomb[owner]--; //= false
}

public entity_touch(touched, toucher)
{
	if ( get_user_team ( touched ) == 1 || get_user_team ( toucher ) == 1 )
	{
		new Float:pos_ptr[3], Float:pos_ptd[3], Float:push_power = get_pcvar_float(cvar_push)
		
		pev(touched, pev_origin, pos_ptr)
		pev(toucher, pev_origin, pos_ptd)
		
		for(new i = 0; i < 2; i++)
		{
			pos_ptd[i] -= pos_ptr[i]
			pos_ptd[i] *= push_power
		}
		set_pev(toucher, pev_velocity, pos_ptd)
		set_pev(toucher, pev_impulse, pos_ptd)
	}
}

public DeleteEntity(iEntity) 
{
	new szClassName[40];

	// if(is_valid_ent(entity) && pev_valid(entity))
	if(IsValidPev(iEntity))
	{
		entity_get_string(iEntity, EV_SZ_classname, szClassName, charsmax(szClassName))
		if(equal(szClassName, entclas))
		{
			remove_entity(iEntity);
		}
	}
}

stock sf_buy ( id, type, money )
{
	new num
	switch ( type )
	{
		case 0:
		{
			if ( cs_get_user_money ( id ) >= money )
			{
				num = 1
			} else {
				num = 0
			}
		}
		case 1:
		{
			if ( cs_get_user_money ( id ) >= money )
			{
				cs_set_user_money ( id, cs_get_user_money ( id ) - money )
				num = 1
			}
		}
	}
	
	return num
}
	
stock Color(const id, const input[], any:...)
{
	static msg[191]
	vformat(msg, 190, input, 3)
	
	replace_all(msg, 190, "!g", "^4")
	replace_all(msg, 190, "!y", "^1")
	replace_all(msg, 190, "!t", "^3")
	
	message_begin(MSG_ONE_UNRELIABLE, g_SayText, _, id)
	write_byte(id)
	write_string(msg)
	message_end()
}
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
