/** [ ' Идеи ' ] 

	// Отрубать бессмертие боссу на картах с префиксом ze_
	
*/

#include <amxmodx>
#include <engine>
#include <fakemeta>
#include <hamsandwich>
#include <xs>

#include <biohazard>	

#if AMXX_VERSION_NUM < 183
	#include <dhudmessage>
#endif

#define PLUGIN "[BH] Boss + EnergyBall"
#define VERSION "15.09.2015"
#define AUTHOR "vk.com/csplugin"

/** pId */
#define IsAlive(%1)	(bool:(is_user_alive(%1)))

/** pId */
#define IsConnected(%1) (bool:(is_user_connected(%1)))

/** pId, iFlag */
#define IsFlag(%1,%2)	(bool:(get_user_flags(%1) & %2))

/** pId */
#define IsValid(%1) (bool:(pev_valid(%1)))

/** pId */
#define IsPlayer(%1) (%1 && %1 <= g_iMaxPlayers)

/** pId */
#define IsValidPev(%1) (bool:(pev_valid(%1) == 2))

/** pId */
#define Player_GetId(%1)	get_pdata_cbase(%1, m_pPlayer, XO_PLAYER)

/** MODEL_ */
#define PRECACHE_MODEL(%0) engfunc(EngFunc_PrecacheModel, %0)

/** SOUND_ */
#define PRECACHE_SOUND(%0) engfunc(EngFunc_PrecacheSound, %0)

/** 
[ =================================================================== ]
							[ 'Cvars' ]
[ =================================================================== ]
*/

#define CVAR_TIME_COOLDOWN 			10

#define CVAR_BOSS_MODEL				"models/player/Bh_Boss/Bh_Boss.mdl"

#define CVAR_FIRE_MODEL				"sprites/3dmflared.spr"
#define CVAR_ENERGYBALL_HAND		"models/EnergyBall/v_energeball_new.mdl"

#define CVAR_ENERGYBALL_EXPLODE 	"sprites/dispexplo.spr"
#define CVAR_ENERGYBALL_TRAIL		"sprites/laserbeam.spr"

#define CVAR_SOUND_EXPLODE 			"EnergyBall/EnergyBall_Explode.wav"
#define CVAR_SOUND_FIRE				"EnergyBall/EnergyBall_Fire.wav"		
#define CVAR_SOUND_LOOP				"EnergyBall/EnergyBall_Loop.wav"
#define CVAR_SOUND_PREFIRE			"EnergyBall/EnergyBall_PreFire.wav"
#define CVAR_SOUND_WINDDOWN			"EnergyBall/EnergyBall_WindDown.wav"

#define SHIELD_CLASSNAME			"campo_grenade_forze"
#define ENERGYBALL_CLASSNAME		"energy_ball"

#define CVAR_FLAG	ADMIN_SLAY

#define KILL_REWARD 5000

#define OFFSET_CSMONEY 115
#define fm_get_user_money(%1) get_pdata_int(%1, OFFSET_CSMONEY)


const _ADMIN          = ADMIN_CHAT;
const MAX_MONEY       = 50000;      // Макс. кол-во денег у простого игрока 
const MAX_ADMIN_MONEY = 100000;     // Макс. кол-во денег у админа

const MsgId_SayText 			= 76;
const MsgId_BarTime				= 108;

const XO_PLAYER 				= 5;
const g_szModelIndexPlayer	 	= 491;

const m_pPlayer					= 41;
const m_iPlayerTeam 			= 114;

enum _:TOTAL_TEAMS 
{ 
	TEAM_T, 
	TEAM_CT 
}

new g_iScore[2];

new g_iSelectBoss;
new g_iCvarRounds;

new g_iBoss;
new g_iMaxPlayers;

new g_iBestDmg[33];

new g_iCoolDown[33];

new g_iTrailSpr, g_iExpSpr;
new g_iSyncHudMessage;

new bool:g_BossAlive = false;

enum (+= 1000)
{
	TASK_RELOAD_ENERGYBALL = 111,
	TASK_TIME_COOLDOWN	
}

enum _:TOTAL_HAM_FORWARDS
{
	HamHook:HAM_FWD_PLAYER_KILLED,
	HamHook:HAM_FWD_PLAYER_TAKEDAMAGE,
	
	HamHook:HAM_FWD_PLAYER_PRETHINK,
	HamHook:HAM_FWD_PLAYER_ITEM_DEPLOY
}

new HamHook:g_iHamHook[TOTAL_HAM_FORWARDS];
	
	/** HAM_FWD_ */
	#define HAM_FORWARD(%0) g_iHamHook[%0]

new g_szMapName[32], g_msg_money;

forward event_antidot(pId);

public plugin_init() 
{
	register_plugin(PLUGIN, VERSION, AUTHOR)

	g_iCvarRounds = register_cvar("bh_rounds_to_boss", "2");

	register_clcmd("say /boss_strelok", "ClCmd_PlayerSetBoss");

	register_event("TeamScore", "Event_TeamScore", "a");
	register_logevent("LogEvent_RoundStart", 2, "1=Round_Start");
	
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_KILLED)		= RegisterHam(Ham_Killed, "player", "HamHook_KilledPlayerPost", true));
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_TAKEDAMAGE)	= RegisterHam(Ham_TakeDamage, "player", "HamHook_TakeDamagePlayerPre"));

	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_PRETHINK) 		= RegisterHam(Ham_Player_PreThink, "player", "HamHook_PreThinkPost", true));
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_ITEM_DEPLOY) 	= RegisterHam(Ham_Item_Deploy, "weapon_knife", "HamHook_ItemDeploy_Post", true));

	register_touch(ENERGYBALL_CLASSNAME, "*", "EngineHook_EnergyBall_Touch");
	
	get_mapname(g_szMapName, charsmax(g_szMapName));
	g_iSyncHudMessage = CreateHudSyncObj();
	g_iMaxPlayers = get_maxplayers();
	g_msg_money = get_user_msgid("Money")
}

public plugin_precache()
{
	PRECACHE_MODEL(CVAR_BOSS_MODEL);

	PRECACHE_MODEL(CVAR_FIRE_MODEL);
	PRECACHE_MODEL(CVAR_ENERGYBALL_HAND);

	PRECACHE_SOUND(CVAR_SOUND_EXPLODE);
	PRECACHE_SOUND(CVAR_SOUND_FIRE);
	PRECACHE_SOUND(CVAR_SOUND_LOOP);
	PRECACHE_SOUND(CVAR_SOUND_PREFIRE);
	PRECACHE_SOUND(CVAR_SOUND_WINDDOWN);

	g_iExpSpr = PRECACHE_MODEL(CVAR_ENERGYBALL_EXPLODE);
	g_iTrailSpr = PRECACHE_MODEL(CVAR_ENERGYBALL_TRAIL);
}

public event_antidot(pId)
{
	if(g_iBoss == pId)
	{
		Player_ResetKnifeModel(pId);
	}
}

public HamHook_KilledPlayerPost(iVictim, iKiller)
{
	if((g_iBoss == 0) || (g_iBoss != iVictim)) return HAM_SUPERCEDE;

	if(iKiller == 0)
	{
		Player_BestDmg(iVictim, 0);
	}
	else
	{		
		// set_dhudmessage(240, 0, 0, -1.0, 0.6, 0, 6.0, 20.0, 0.1, 0.2);
		// show_dhudmessage(0, "Босса %s убил %s", Player_GetName(iVictim), Player_GetName(iKiller));
		
		Player_BestDmg(iVictim, iKiller);
		
		g_BossAlive = false;
	}
	Player_ClearBoss();
	
	return HAM_IGNORED;
}

public HamHook_TakeDamagePlayerPre(pIdv, iWeapon, pIda, Float:flDamage, bitsDamage)
{
	if(IsConnected(pIdv) || IsConnected(pIda) || pIdv == pIda)
		return HAM_IGNORED;
	
	if(g_iBoss == pIdv)
	{
		if(!equali(g_szMapName, "ze_", 3))
		{
			if(!IsPlayer(pIda)) return HAM_SUPERCEDE;
		}

		g_iBestDmg[pIda] += floatround(flDamage);
	}
	return HAM_IGNORED;
}

public HamHook_ItemDeploy_Post(iEnt)
{
	if(!IsValidPev(iEnt)) return HAM_IGNORED;
	
	new pId = Player_GetId(iEnt);
	
	if(!IsAlive(pId)) return HAM_IGNORED;
	
	if(g_iBoss == pId)
	{
		Player_SetKnifeModel(pId);
		
		engclient_cmd(pId, "weapon_knife");
	}
	return HAM_IGNORED;
}

public HamHook_PreThinkPost(pId)
{
	if(!IsAlive(pId)) return;
	if(g_iBoss != pId) return;
	
	static iButton; iButton = pev(pId, pev_button);
	static iOldButton; iOldButton = pev(pId, pev_oldbuttons);

	if((iButton & IN_RELOAD) && !(iOldButton & IN_RELOAD))
	{
		if(floatround(get_gametime()) - g_iCoolDown[pId] < CVAR_TIME_COOLDOWN /*Время перезарядки */) return;

		g_iCoolDown[pId] = floatround(get_gametime());

		emit_sound(pId, CHAN_ITEM, CVAR_SOUND_PREFIRE, 1.0, ATTN_NORM, 0, PITCH_NORM);

		set_task(0.1, "EnergyBall_MakeFire", pId + TASK_RELOAD_ENERGYBALL);
		set_task(0.1, "Task_Show_Cooldown", pId + TASK_TIME_COOLDOWN, .flags = "b");
	}
	
	if(iOldButton & IN_RELOAD && !(iButton & IN_RELOAD))
	{
		if(task_exists(pId + TASK_RELOAD_ENERGYBALL))
		{
			g_iCoolDown[pId] = 0;
			UTIL_SayText(pId, "\g[BH]\n Для выстрела из \gпушки\n зажмите: \g[R]")
			emit_sound(pId, CHAN_ITEM, CVAR_SOUND_WINDDOWN, 1.0, ATTN_NORM, 0, PITCH_NORM)
			
			remove_task(pId + TASK_RELOAD_ENERGYBALL);
		}
	}
}

public Task_Show_Cooldown(pId)
{
	pId -= TASK_TIME_COOLDOWN;
	if(floatround(get_gametime()) - g_iCoolDown[pId] < CVAR_TIME_COOLDOWN /*Время перезарядки */)
	{
		set_hudmessage(255, 255, 0, -1.0, -0.1, 0, 6.0, 12.0);
		ShowSyncHudMsg(pId, g_iSyncHudMessage, "Перезарядка: [%d]", CVAR_TIME_COOLDOWN /*Время перезарядки */- floatround(get_gametime() - g_iCoolDown[pId]));
	}
	else
	{
		if(task_exists(pId + TASK_TIME_COOLDOWN))
		{
			set_hudmessage(0, 255, 0, -1.0, -0.1, 0, 6.0, 12.0);
			ShowSyncHudMsg(pId, g_iSyncHudMessage, "Способность: Готова");
			remove_task(pId + TASK_TIME_COOLDOWN);
		}
	}
}

public EnergyBall_MakeFire(pId)
{
	pId -= TASK_RELOAD_ENERGYBALL;
	new Float:flOrigin[3], Float:vAngle[3], Float:flVelocity[3];
	get_user_eye_position(pId, flOrigin);
	entity_get_vector(pId, EV_VEC_v_angle, vAngle);

	UTIL_PlayWeaponAnimation(pId, 4);
	new iEnt = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, "info_target"));
	
	entity_set_string(iEnt, EV_SZ_classname, ENERGYBALL_CLASSNAME);
	entity_set_model(iEnt, CVAR_FIRE_MODEL);
	entity_set_size(iEnt, Float:{ -1.5, -1.5, -1.5 }, Float:{ 1.5, 1.5, 1.5 });
	entity_set_origin(iEnt, flOrigin);
	
	Entity_MakeVector(vAngle);
	entity_set_vector(iEnt, EV_VEC_angles, vAngle);
	
	entity_set_int(iEnt, EV_INT_solid, SOLID_BBOX);
	
	entity_set_float(iEnt, EV_FL_scale, 0.5);
	entity_set_int(iEnt, EV_INT_spawnflags, SF_SPRITE_STARTON);
	entity_set_float(iEnt, EV_FL_framerate, 25.0);
	set_rendering(iEnt, kRenderFxNone, 0, 0, 0, kRenderTransAdd, 255);
	
	entity_set_int(iEnt, EV_INT_movetype, MOVETYPE_FLY);
	entity_set_edict(iEnt, EV_ENT_owner, pId);
	
	velocity_by_aim(pId, 1000 /* Скорость шара */, flVelocity);
	entity_set_vector(iEnt, EV_VEC_velocity, flVelocity);

	message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
	write_byte(TE_BEAMFOLLOW);
	write_short(iEnt);
	write_short(g_iTrailSpr);
	write_byte(5);
	write_byte(6);
	write_byte(255); // r
	write_byte(0); // g
	write_byte(0); // b
	write_byte(255);
	message_end();
	
	emit_sound(pId, CHAN_ITEM, CVAR_SOUND_FIRE, VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
	emit_sound(iEnt, CHAN_ITEM, CVAR_SOUND_LOOP, VOL_NORM, ATTN_NORM, 0, PITCH_NORM);
}

public EngineHook_EnergyBall_Touch(iEnt, pId)
{
	if(!IsValidPev(iEnt)) return;
	
	new pIda = entity_get_edict(iEnt, EV_ENT_owner);
	
	static Float:flOrigin[3], TE_FLAG;
	pev(iEnt, pev_origin, flOrigin);
	
	TE_FLAG |= TE_EXPLFLAG_NODLIGHTS;
	TE_FLAG |= TE_EXPLFLAG_NOSOUND;
	TE_FLAG |= TE_EXPLFLAG_NOPARTICLES;
	
	message_begin(MSG_BROADCAST, SVC_TEMPENTITY);
	write_byte(TE_EXPLOSION);
	engfunc(EngFunc_WriteCoord, flOrigin[0]);
	engfunc(EngFunc_WriteCoord, flOrigin[1]);
	engfunc(EngFunc_WriteCoord, flOrigin[2]);
	write_short(g_iExpSpr);
	write_byte(7);
	write_byte(30);
	write_byte(TE_FLAG);
	message_end();
	
	Player_TakeDamage(iEnt, pIda);
	engfunc(EngFunc_RemoveEntity, iEnt);
}

public Player_TakeDamage(iEnt, pIda)
{
	if(!IsValidPev(iEnt)) return;
	
	emit_sound(iEnt, CHAN_ITEM, CVAR_SOUND_EXPLODE, VOL_NORM, ATTN_NORM, 0, PITCH_NORM);

	static Float:flOrigin[3]; pev(iEnt, pev_origin, flOrigin);
	
	new pIdv = FM_NULLENT;
	
	while((pIdv = engfunc(EngFunc_FindEntityInSphere, pIdv, flOrigin, 20.0)) != 0)
	{
		if(!IsAlive(pIdv)) continue;
		
		if(pIdv != pIda)
		{
			ExecuteHamB(Ham_TakeDamage, pIdv, iEnt, pIda, float(35) /* Урон */ / random_float(1.25, 1.5), DMG_SONIC);
		}
	}
}


public Player_BestDmg(iVictim, iAttacker)
{
	static iBest = 0, pId;
	
	new szBest[128], szAttacker[128], szAll[128], szBossName[33], szBestName[33]
	
	for(pId = 1; pId <= g_iMaxPlayers; pId++)
	{
		if(IsConnected(pId))
		{
			if(g_iBestDmg[pId] > g_iBestDmg[iBest])
			{
				iBest = pId;
			}
		}
	}
	
	
	get_user_name(iVictim, szBossName, charsmax(szBossName))
	get_user_name(iBest, szBestName, charsmax(szBestName))
	if(is_user_connected(iAttacker))
	{
		new szAttackerName[33]
		get_user_name(iAttacker, szAttackerName, charsmax(szAttackerName))
		formatex(szAttacker, charsmax(szAttacker), "Вы получаете %d$ за убийство босса %s", KILL_REWARD, szBossName)
		formatex(szBest, charsmax(szBest), "Босса %s убил %s. Вы получаете %d$ за нанесенный боссу урон.", szBossName, szAttackerName, KILL_REWARD)
		formatex(szAll, charsmax(szAll), "Босса %s убил %s", szBossName, szAttackerName)
	}
	else
	{
		formatex(szBest, charsmax(szBest), "Босс %s убит! Вы получаете %d$ за нанесенный боссу урон.", szBossName, KILL_REWARD)
		formatex(szAll, charsmax(szAll), "Босс %s убит!", szBossName)
	}
	
	set_dhudmessage(240, 0, 0, -1.0, 0.6, 0, 6.0, 20.0, 0.1, 0.2);
	
	for(pId = 1; pId <= g_iMaxPlayers; pId++)
	{
		if(IsConnected(pId))
		{
			if(pId == iAttacker)
			{
				show_dhudmessage(iAttacker, szAttacker);
				fm_set_user_money(iAttacker, KILL_REWARD);
			}
			else if((pId == iBest) && g_iBestDmg[iBest])
			{
				show_dhudmessage(iAttacker, szBest);
				fm_set_user_money(iBest, KILL_REWARD);
			}
			else
			{
				show_dhudmessage(pId, szAll);
			}
		}
	}
	
}

public LogEvent_RoundStart()
{
	if(g_iBoss)		
	{
		Player_ClearBoss(.bReset = true);
	}
	g_iSelectBoss = 0;
	g_BossAlive = false;
	if(g_iScore[TEAM_CT] >= (g_iScore[TEAM_T] + get_pcvar_num(g_iCvarRounds)))
	{
		g_iSelectBoss = 1;
	}
	
	for(new pId = 1; pId <= g_iMaxPlayers; pId++)
	{
		if(task_exists(pId + TASK_TIME_COOLDOWN)) 	remove_task(pId + TASK_TIME_COOLDOWN);
	}
}

public event_gamestart()
{
	if(g_iSelectBoss) set_task(0.5, "Player_SelectBoss");
}

public Event_TeamScore()
{
	new szTeamName[2];
	read_data(1, szTeamName, 1);
    
	new iTeam = (szTeamName[0] == 'T') ? TEAM_T : TEAM_CT; // T=0, CT=1
	new iScore = read_data(2);
	
	g_iScore[iTeam] = iScore;
}

public Player_SelectBoss()
{
	new iZombies[32], iNum;
	new i, iMaxFrags, iBoss, iFrags;
	get_players(iZombies, iNum, "ach");

	for(i = 0; i < iNum; i++) 
	{
		new pId = iZombies[i];
		if(!is_user_infected(pId)) continue;
		else
		{
			iFrags = get_user_frags(pId);
			if(iFrags >= iMaxFrags)
			{
				iMaxFrags = iFrags;
				iBoss = pId;
			}
		}
	}
	Player_SetBoss(iBoss);
	g_BossAlive = true;
}

Player_SetBoss(pId)
{
	if(!IsAlive(pId)) return;

	EnableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_KILLED));
	EnableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_TAKEDAMAGE));
	
	EnableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_PRETHINK));
	EnableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_ITEM_DEPLOY));

	g_iBoss = pId;
	set_dhudmessage(240, 0, 0, -1.0, 0.6, 0, 6.0, 20.0, 0.1, 0.2);
	show_dhudmessage(0, "%s стал Боссом!", Player_GetName(pId));
	
	set_dhudmessage(0, 255, 0, -1.0, -0.2, 0, 6.0, 12.0);
	show_dhudmessage(pId, "Для запуска шара зажмите: [R]");
	
	set_user_class(pId, 3);
	set_user_rage(pId, 1, 40);
	
	Player_SetKnifeModel(pId);
	Player_SetModel(pId, "Bh_Boss");
	
	new szCurrentTime[32]; get_time("%H:%M:%S", szCurrentTime, charsmax(szCurrentTime));
	server_print("*** [TimeBoss] %s", szCurrentTime);
}

Player_ClearBoss(bool:bReset = false)
{
	set_user_rage(g_iBoss, 0, 0);
	
	if(IsFlag(g_iBoss, CVAR_FLAG))
	{
		set_user_class(g_iBoss, 4);
	}
	else set_user_class(g_iBoss, 0);
	
	if(bReset)
	{
		cure_user(g_iBoss);
	}
	
	if(task_exists(g_iBoss + TASK_RELOAD_ENERGYBALL))
	{
		remove_task(g_iBoss + TASK_RELOAD_ENERGYBALL);
	}
	
	Player_ResetKnifeModel(g_iBoss);
	g_iBoss = 0;
	
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_KILLED));
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_TAKEDAMAGE));
	
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_PRETHINK));
	DisableHamForward(HAM_FORWARD(HAM_FWD_PLAYER_ITEM_DEPLOY));
}

Player_SetKnifeModel(pId)
{
	static iszViewModel;
	if(iszViewModel || (iszViewModel = engfunc(EngFunc_AllocString, CVAR_ENERGYBALL_HAND))) set_pev_string(pId, pev_viewmodel2, iszViewModel);
}

Player_ResetKnifeModel(pId)
{
	static iszViewModel, iszWeaponModel;
	if(iszViewModel || (iszViewModel = engfunc(EngFunc_AllocString, "models/v_knife.mdl"))) set_pev_string(pId, pev_viewmodel2, iszViewModel);
	if(iszWeaponModel || (iszWeaponModel = engfunc(EngFunc_AllocString, "models/p_knife.mdl"))) set_pev_string(pId, pev_weaponmodel2, iszWeaponModel);
}

public ClCmd_PlayerSetBoss(pId)
{
	if(!IsFlag(pId, CVAR_FLAG)) return PLUGIN_HANDLED;
	
	if(!is_user_zombie(pId))
	{
		UTIL_SayText(pId, "\gТы не \tзомби \g!");
		return PLUGIN_HANDLED;
	}
	
	if(g_iBoss)
	{
		UTIL_SayText(pId, "\gНе может быть 2 босса !");
		return PLUGIN_HANDLED;
	}
	
	Player_SetBoss(pId);
	return PLUGIN_HANDLED;
}

public plugin_natives()
{
	register_native("get_boss_index", "Native_GetBossIndex", 1)
	register_native("is_boss_alive", "Native_Boss_killed", 1)
}

public Native_GetBossIndex()
{
	return g_iBoss;
}

public Native_Boss_killed()
{
	return g_BossAlive;
}

public Player_SetModel(pId, const szModel[])
{
	engfunc(EngFunc_SetClientKeyValue, pId, engfunc(EngFunc_GetInfoKeyBuffer, pId), "model", szModel);
}

stock Player_GetName(pId)
{
	new szName[32];
	get_user_name(pId, szName, charsmax(szName));
	
	return szName;
}

stock Player_GetTeam(pId)
{
	return !IsValidPev(pId) ? 0 : get_pdata_int(pId, m_iPlayerTeam, XO_PLAYER);
}

stock get_user_eye_position(pId, Float:flOrigin[3])
{
	static Float:flViewOffs[3];
	entity_get_vector(pId, EV_VEC_view_ofs, flViewOffs);
	entity_get_vector(pId, EV_VEC_origin, flOrigin);
	xs_vec_add(flOrigin, flViewOffs, flOrigin);
}

stock Entity_MakeVector(Float:flVec[3])
{
	flVec[0] -= 30.0;
	engfunc(EngFunc_MakeVectors, flVec);
	flVec[0] = -(flVec[0] + 30.0);
}

stock UTIL_PlayWeaponAnimation(pId, const iSequence)
{
	set_pev(pId, pev_weaponanim, iSequence)

	message_begin(MSG_ONE_UNRELIABLE, SVC_WEAPONANIM, .player = pId)
	write_byte(iSequence)
	write_byte(0)
	message_end()
}

stock UTIL_SayText(pId, const szMessage[], any:...)
{
	new iPlayers[32], iCount = 1;
	new szMsg[191]; vformat(szMsg, charsmax(szMsg), szMessage, 3); 
	
	replace_all(szMsg, 190, "\g", "^4");
	replace_all(szMsg, 190, "\n", "^1");
	replace_all(szMsg, 190, "\t", "^3");

	if(pId) iPlayers[0] = pId; else get_players(iPlayers, iCount, "ch");
	{
		for(new pId = 0; pId < iCount; pId++)
		{
			if(IsConnected(iPlayers[pId]))
			{
				message_begin(MSG_ONE_UNRELIABLE, MsgId_SayText, _, iPlayers[pId]);
				write_byte(iPlayers[pId]);
				write_string(szMsg);
				message_end();
			}
		}
	}
}

stock fm_set_user_money(index, addmoney, update = 1)
{
	static new_money, max_money;
	max_money =  (get_user_flags(index) & _ADMIN) ? MAX_ADMIN_MONEY : MAX_MONEY;
	new_money =  min (fm_get_user_money(index) + addmoney, max_money);
	
	set_pdata_int(index, OFFSET_CSMONEY, new_money)
	
	if(update)
	{
		message_begin(MSG_ONE, g_msg_money, _, index)
		write_long(new_money)
		write_byte(1)
		message_end()
	}
	return 1
}
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
