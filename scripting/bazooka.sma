#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <engine>
#include <fun>
#include <cstrike>
#include <xs>
#include <hamsandwich>
#include <biohazard>

#define ADMIN_LEVEL ADMIN_LEVEL_D

#define KNOCK_MULTIPLIER 10.0
#define KNOCK_RANGE 300.0

#define TE_EXPLOSION 		3
#define TE_EXPLFLAG_NONE 	0
#define TE_SMOKE 		5
#define TE_BLOODSPRITE		115
#define TE_MODEL		106
#define TE_WORLDDECAL		116

#define OFFSET_ACTIVE_ITEM 373
#define PDATA_SAFE 2

new iCvarItemCost

new g_sModelIndexFireball, g_sModelIndexSmoke, rocketsmoke
new bool:CanShoot[33], bool:hasBazooka[33], bool:hadBazooka[33]
new MsgIndexWeaponList

public plugin_init() 
{
	register_plugin("BazookaAdvanced", "1.3", "Major Victory")

	iCvarItemCost = register_cvar("wc3_bazooka_cost", "4000");
	register_concmd("amx_givebazooka", "give_bazooka", ADMIN_RCON, "<name/id>");
	
	register_cvar("amx_bazooka_damageradius", "250")
	register_cvar("amx_bazooka_maxdamage", "150")
	register_cvar("amx_bazooka_reloadtime", "2.5")
	register_cvar("amx_bazooka_trailtime", "30")
	register_cvar("amx_bazooka_velocity", "700")
	
	register_event("DeathMsg", "player_die", "a")
	register_event("CurWeapon", "check_model", "be")
	register_event("TextMsg", "bomb_msg", "b", "2=#C4_Plant_At_Bomb_Spot")
	register_event("TextMsg", "ev_RoundRestart", "a", "2=#Game_will_restart_in")
	// register_event("HLTV", "event_new_round", "a", "1=0", "2=0")   Раскоментить, чтобы базука в новом раунде удалялась
	
	register_clcmd("drop", "handle_drop")
	register_clcmd("weapon_at4cs", "switch_to_c4")
	
	register_forward(FM_SetModel, "forward_setmodel")
	register_clcmd("say baz","cmdBuyBaz")
	register_clcmd("say /baz","cmdBuyBaz")
	register_clcmd("baz", "cmdBuyBaz")
	RegisterHam( Ham_Item_AddToPlayer, "weapon_c4", "OnAddToPlayerBazooka", .Post = true );
	RegisterHam(Ham_AddPlayerItem, "player", "Ham_AddPlayerItem_Pre", 0);
	RegisterHam(Ham_Killed, "player", "Ham_Killed_Post", 1) 
	MsgIndexWeaponList = get_user_msgid( "WeaponList" );
}

public plugin_precache() 
{
	precache_model("models/wc3_Shop/bazooka_new/s_rocket.mdl")
	precache_model("models/wc3_Shop/bazooka_new/w_at4ex.mdl")
	precache_model("models/wc3_Shop/bazooka_new/v_at4ex.mdl")
	precache_model("models/wc3_Shop/bazooka_new/p_at4ex_fix.mdl")
	precache_sound("weapons/rocketfire1.wav")
	precache_sound("weapons/nuke_fly.wav")// <-- this is the only non-game sound file, make sure you have it
	precache_sound("weapons/dryfire1.wav")
	g_sModelIndexFireball = precache_model("sprites/zerogxplode.spr")
	g_sModelIndexSmoke  = precache_model("sprites/steam1.spr")
	rocketsmoke = precache_model("sprites/smoke.spr")
	precache_generic( "sprites/weapon_at4cs.txt" )
	precache_generic( "sprites/at4cs.spr" )
}
public plugin_natives()
{
	register_native("give_bazooka", "givebazooka", 1)
}
public switch_to_c4(id)
{
	engclient_cmd(id, "weapon_c4")
}
public event_new_round()
{
	remove_entity_by_classname("rpg_temp")
}

public Ham_Killed_Post(victim, attacker, corpse)
{
	if(!is_user_connected(attacker) || !hasBazooka[attacker])
		return HAM_IGNORED
		
	set_user_frags(attacker, get_user_frags(attacker) + 1)
	cs_set_user_money(attacker, cs_get_user_money(attacker) + 1000)	
	SetHamParamInteger(3, 2)
	return HAM_IGNORED
}


public Ham_AddPlayerItem_Pre(id,iWeapon)
{  
	if(cs_get_weapon_id(iWeapon) == CSW_C4 && !hasBazooka[id])
	{
		cs_set_user_plant(id,0,0);
		set_pev(id,pev_body,0);
		SetHamReturnInteger(false);
		return HAM_SUPERCEDE;
        }
	
	return HAM_IGNORED
}
public OnAddToPlayerBazooka( const item, const player )
{
    if( pev_valid( item ) && is_user_alive( player ) ) // just for safety.
    {
        message_begin( MSG_ONE, MsgIndexWeaponList, .player = player );
        {
            write_string("weapon_at4cs");    // WeaponName
            write_byte( 14 );                   // PrimaryAmmoID
            write_byte( 1 );                   // PrimaryAmmoMaxAmount
            write_byte( -1 );                   // SecondaryAmmoID
            write_byte( -1 );                   // SecondaryAmmoMaxAmount
            write_byte( 4 );                    // SlotID (0...N)
            write_byte( 1 );                    // NumberInSlot (1...N)
            write_byte( CSW_C4 );            // WeaponID
            write_byte( 0 );                    // Flags
        }
        message_end();
    }
}


public cmdBuyBaz(id)
{

	if (!(get_user_flags(id) & ADMIN_LEVEL))
	{
		print_col_chat(id, "^3[^4Shop^3] ^1Базука только для ^4Админов ^1и ^4Випов^1!")
		return PLUGIN_HANDLED
	}

	if(!is_user_alive(id))
	{
		print_col_chat(id, "^3[^4Shop^3] ^1Вы мертвы!")
		return PLUGIN_HANDLED
	}
	
	if(is_user_zombie(id))
	{
		print_col_chat(id, "^3[^4Shop^3] ^1Только для людей!")
		return PLUGIN_HANDLED
	}
	

	if ( cs_get_user_money ( id ) < get_pcvar_num ( iCvarItemCost ) )
	{
		print_col_chat(id, "^3[^4Shop^3] ^1У вас недостаточно денег!")
		return PLUGIN_HANDLED
	}

	cs_set_user_money ( id, cs_get_user_money ( id ) - get_pcvar_num ( iCvarItemCost ) )
	givebazooka(id)
	print_col_chat(id, "^3[^4Shop^3] ^1Вы купили базуку!")
	
	return PLUGIN_HANDLED
}
	

public givebazooka(id)
{
	if(hasBazooka[id] == true) return;
	hasBazooka[id] = true
	give_item(id, "weapon_c4")
	cs_set_user_plant(id,0,0)
}

public give_bazooka(id, level, cid)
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
	givebazooka(player)
	return PLUGIN_CONTINUE
}	

public bomb_msg(id)
	if (cs_get_user_plant(id) != 1)
		client_print(id,print_center,"")

public ev_RoundRestart ()
{
	static iMaxPlayers

	if ( iMaxPlayers || ( iMaxPlayers = get_maxplayers () ) )
	{
		for ( new i = 1; i <= iMaxPlayers; i++ )
		{
			if ( !is_user_connected ( i ) )
				continue

			hasBazooka[i] = false
			if (cs_get_user_plant(i) == 1)
				cs_set_user_plant(i,0,0)
		}
	}
}

public fire_rocket(id) {
	CanShoot[id] = false
	
	new data[1]
	data[0] = id
	new rtime = get_cvar_num("amx_bazooka_reloadtime")
	if (cs_get_user_plant(id) != 1)
	{
			set_weapon_anim(id, 2)
			set_task((rtime + 0.0), "rpg_reload", id+9477, data, 1)
			new Float:StartOrigin[3], Float:Angle[3]
			
			new PlayerOrigin[3]
			get_user_origin(id, PlayerOrigin, 1)
			
			StartOrigin[0] = float(PlayerOrigin[0])
			StartOrigin[1] = float(PlayerOrigin[1])
			StartOrigin[2] = float(PlayerOrigin[2])
			
			entity_get_vector(id, EV_VEC_v_angle, Angle)
			Angle[0] = Angle[0] * -1.0
			new RocketEnt = create_entity("info_target")
			entity_set_string(RocketEnt, EV_SZ_classname, "rpgrocket")
			entity_set_model(RocketEnt, "models/wc3_Shop/bazooka_new/s_rocket.mdl")
			entity_set_origin(RocketEnt, StartOrigin)
			entity_set_vector(RocketEnt, EV_VEC_angles, Angle)
			
			new Float:MinBox[3] = {-1.0, -1.0, -1.0}
			new Float:MaxBox[3] = {1.0, 1.0, 1.0}
			entity_set_vector(RocketEnt, EV_VEC_mins, MinBox)
			entity_set_vector(RocketEnt, EV_VEC_maxs, MaxBox)
			
			entity_set_int(RocketEnt, EV_INT_solid, 2)
			entity_set_int(RocketEnt, EV_INT_movetype, 5)
			entity_set_edict(RocketEnt, EV_ENT_owner, id)
			
			new Float:Velocity[3]
			new myvelocity = get_cvar_num("amx_bazooka_velocity")
			VelocityByAim(id, myvelocity, Velocity)
			entity_set_vector(RocketEnt, EV_VEC_velocity, Velocity)
			
			emit_sound(RocketEnt, CHAN_WEAPON, "weapons/rocketfire1.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
			emit_sound(RocketEnt, CHAN_VOICE, "weapons/nuke_fly.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
		
			new CsTeams:iTeam =cs_get_user_team(id)
			new trailtime = get_cvar_num("amx_bazooka_trailtime")
			switch(iTeam) {
					case CS_TEAM_T: { //if team T color=red
						message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
						write_byte(22)
						write_short(RocketEnt)
						write_short(rocketsmoke)
						write_byte(trailtime)
						write_byte(3)
						write_byte(255)
						write_byte(0)
						write_byte(0)
						write_byte(255)
						message_end() 
					}
					case CS_TEAM_CT: { // if team CT color=blue
						message_begin(MSG_BROADCAST, SVC_TEMPENTITY)
						write_byte(22)
						write_short(RocketEnt)
						write_short(rocketsmoke)
						write_byte(trailtime)
						write_byte(3)
						write_byte(0)
						write_byte(0)
						write_byte(255)
						write_byte(255)
						message_end()
					}
			}	
			return PLUGIN_HANDLED
	}
	return PLUGIN_HANDLED
}

public rpg_reload(data[])
	CanShoot[data[0]] = true
	
set_entity_knockback( iEnt, Float:flOrigin[ 3 ], Float:flTargetOrigin[ 3 ], Float:flRadius )
{
	static Float:flDistance, Float:flVelocity[ 3 ];
	
	flDistance = vector_distance( flOrigin, flTargetOrigin );

	new Float:flKnockback;
	
	flKnockback = KNOCK_MULTIPLIER
	flOrigin[ 2 ] -= 20.0;
	
	if(pev(iEnt, pev_movetype) == MOVETYPE_WALK) //���� ����� �� ��������, �������� ��� ������
		set_pev(iEnt, pev_movetype, MOVETYPE_NONE)
		
	xs_vec_sub( flTargetOrigin, flOrigin, flVelocity );
	xs_vec_mul_scalar( flVelocity, flKnockback * ( flRadius / flDistance ) / 5, flVelocity );
	flVelocity[2]=0.0;
	set_pev( iEnt, pev_velocity, flVelocity );	
}

public pfn_touch(ptr, ptd) {
	new ClassName[32], ClassNameptd[32]
	
	if ((ptr > 0) && is_valid_ent(ptr)) {
		entity_get_string(ptr, EV_SZ_classname, ClassName, 31)
	}
	
	if ((ptd > 0) && is_valid_ent(ptd)) {
		entity_get_string(ptd, EV_SZ_classname, ClassNameptd, 31)
	}
	
	if (equal(ClassName, "rpgrocket")) 
	{
		if (equal(ClassNameptd, "func_breakable")) 
		{
			force_use(ptr,ptd)
			remove_task(ptr)
		}
		
		remove_task(ptr)
		new Float:EndOrigin[3]
		entity_get_vector(ptr, EV_VEC_origin, EndOrigin)
		
		message_begin( MSG_BROADCAST, SVC_TEMPENTITY)  // Explosion
		write_byte(TE_EXPLOSION)
		write_coord(floatround(EndOrigin[0]))
		write_coord(floatround(EndOrigin[1]))
		write_coord(floatround(EndOrigin[2])+5)
		write_short(g_sModelIndexFireball)
		write_byte(random_num(0,20) + 20)
		write_byte(12) // framerate
		write_byte(TE_EXPLFLAG_NONE)
		message_end()
		
		message_begin(MSG_BROADCAST, SVC_TEMPENTITY)  // Smoke
		write_byte(TE_SMOKE)
		write_coord(floatround(EndOrigin[0]))
		write_coord(floatround(EndOrigin[1]))
		write_coord(floatround(EndOrigin[2])+15)
		write_short(g_sModelIndexSmoke)
		write_byte(60)
		write_byte(10)
		message_end()
		
		new maxdamage = get_cvar_num("amx_bazooka_maxdamage")
		new damageradius = get_cvar_num("amx_bazooka_damageradius")
		new NonFloatEndOrigin[3]
		new PlayerPos[3], distance, damage, attacker = entity_get_edict(ptr, EV_ENT_owner)
		
		NonFloatEndOrigin[0] = floatround(EndOrigin[0])
		NonFloatEndOrigin[1] = floatround(EndOrigin[1])
		NonFloatEndOrigin[2] = floatround(EndOrigin[2])
		new iTotalDamage		
		for (new i = 1; i < 32; i++) 
		{
			if (!is_user_alive(i) || !is_user_zombie(i))
				continue
				
			get_user_origin(i, PlayerPos)
			
			distance = get_distance(PlayerPos, NonFloatEndOrigin)

			if (distance <= damageradius) {
				message_begin(MSG_ONE, get_user_msgid("ScreenShake"), {0,0,0}, i)  // Shake Screen
				write_short(1<<14)
				write_short(1<<14)
				write_short(1<<14)
				message_end()
				new Float:target_origin[3]
				pev(i, pev_origin, target_origin)
				set_entity_knockback( i, EndOrigin, target_origin, KNOCK_RANGE )
				
				iTotalDamage += damage = maxdamage - floatround(floatmul(float(maxdamage), floatdiv(float(distance), float(damageradius))))
				

				ExecuteHamB(Ham_TakeDamage, i, ptr, attacker, float(damage), DMG_BULLET);
			}
		}
		if(iTotalDamage > 0) client_print(attacker, print_center, "Вы нанесли урона: %i", iTotalDamage)
		remove_entity(ptr)
	}
	else if (equal(ClassName, "rpg") || equal(ClassName, "rpg_temp")) {
		new Picker[32]
		if ((ptd > 0) && is_valid_ent(ptd)) {
			entity_get_string(ptd, EV_SZ_classname, Picker, 31)
		} 
		if (equal(Picker, "player")) {
			if(!user_has_weapon(ptd, CSW_C4) && !is_user_zombie(ptd))
			{
				givebazooka(ptd)
				print_col_chat(ptd, "^3[^4Shop^3] ^1Вы подобрали базуку!")
	
				emit_sound(ptd, CHAN_WEAPON, "items/gunpickup2.wav", VOL_NORM, ATTN_NORM, 0, PITCH_NORM)
				remove_entity(ptr)
			}
		}
	}
}

public client_PreThink(id) 
{
	if (is_user_alive(id)) 
	{
		new weaponid, clip, ammo
		weaponid = get_user_weapon(id, clip, ammo)
		if ((weaponid == CSW_C4) && hasBazooka[id] && cs_get_user_plant(id) != 1) 
		{
			new button = get_user_button(id)
			new oldbutton = get_user_oldbutton(id)
			
			new attack = button & IN_ATTACK
			new oldattack = oldbutton & IN_ATTACK
			if (attack && !oldattack) 
			{
				if (CanShoot[id])
					fire_rocket(id)
			}
		}	
	}	

	return FMRES_IGNORED
}

public forward_setmodel(entity, model[]) {
	if (!is_valid_ent(entity))
		return FMRES_IGNORED
		
	if (equal(model, "models/w_backpack.mdl")) 
	{
		client_print(0, print_center, "")
		new ClassName[32]
		entity_get_string(entity, EV_SZ_classname, ClassName, 31)
		
		if (equal(ClassName, "weaponbox")) 
		{		
			remove_entity(entity)
			
			return FMRES_SUPERCEDE
		}
	}
	return FMRES_IGNORED
}

public check_model(id) 
{
	new weaponid, clip, ammo
	
	weaponid = get_user_weapon(id, clip, ammo)
	if ((weaponid == CSW_C4) && (cs_get_user_plant(id) != 1)) {
		entity_set_string(id, EV_SZ_viewmodel, "models/wc3_Shop/bazooka_new/v_at4ex.mdl")
		entity_set_string(id, EV_SZ_weaponmodel, "models/wc3_Shop/bazooka_new/p_at4ex_fix.mdl")
		entity_set_string(id, EV_SZ_model, "models/wc3_Shop/bazooka_new/w_at4ex.mdl")
	}
	return PLUGIN_HANDLED
}

public client_connect(id) 
{
	CanShoot[id] = true
	hasBazooka[id] = false
	hadBazooka[id] = false
}

public player_die(id) 
{
	new victim
	
	victim = read_data(2)
	if(hasBazooka[victim])
	{
		drop_rpg(victim)
		hadBazooka[victim] = false
	}
	if ((cs_get_user_plant(victim) == 1)) {
		cs_set_user_plant(victim,0,0)
	}
}

public handle_drop(id)
{
	new weaponid, clip, ammo
	weaponid = get_user_weapon(id, clip, ammo)
	if (weaponid == CSW_C4 && cs_get_user_plant(id) != 1) {
		//client_print(id, print_center, "Нельзя выбросить базуку")
		drop_rpg (id)
	}
	return PLUGIN_CONTINUE
}

public drop_rpg(id) {
	if(cs_get_user_plant(id))
		return PLUGIN_HANDLED
	new Float:PlayerOrigin[3], Float:End[3], Float:Return[3], Float:TraceDirection[3], Float:Angles[3]
	entity_get_vector(id, EV_VEC_origin, PlayerOrigin)
	entity_get_vector(id, EV_VEC_angles, Angles)
	VelocityByAim(id, 200, TraceDirection)
	
	End[0] = TraceDirection[0] + PlayerOrigin[0]
	End[1] = TraceDirection[1] + PlayerOrigin[1]
	End[2] = TraceDirection[2] + PlayerOrigin[2]
	
	trace_line(id, PlayerOrigin, End, Return)
	Return[2] = PlayerOrigin[2]
	hasBazooka[id] = false
	
	new RPG = create_entity("info_target")
	entity_set_string(RPG, EV_SZ_classname, "rpg_temp")
	entity_set_model(RPG, "models/wc3_Shop/bazooka_new/w_at4ex.mdl")
	entity_set_origin(RPG, Return)
	
	Angles[0] = 0.0
	Angles[2] = 0.0
	
	entity_set_vector(RPG, EV_VEC_angles, Angles)
	
	new Float:MinBox[3] = {-16.0, -16.0, 0.0}
	new Float:MaxBox[3] = {16.0, 16.0, 16.0}
	entity_set_vector(RPG, EV_VEC_mins, MinBox)
	entity_set_vector(RPG, EV_VEC_maxs, MaxBox)
	
	entity_set_int(RPG, EV_INT_solid, 1)
	entity_set_int(RPG, EV_INT_movetype, 6)
	
	
	return PLUGIN_HANDLED
}

public event_infect(victim, attacker)
{
	if(hasBazooka[victim])
	{
		hasBazooka[victim] = false
		hadBazooka[victim] = true
	}
}

public event_antidot(id)
{
	if(hadBazooka[id])
	{
		hadBazooka[id] = false
		givebazooka(id)
	}
}
/************************************************************
* GIB FUNCTIONS (made by mike_cao)
************************************************************/


stock print_col_chat(const id, const input[], any:...) 
{ 
    new count = 1, players[32]; 
    static msg[191]; 
    vformat(msg, 190, input, 3); 
    replace_all(msg, 190, "!g", "^4"); 
    replace_all(msg, 190, "!y", "^1");  
    replace_all(msg, 190, "!team", "^3"); 
    if (id) players[0] = id; else get_players(players, count, "ch"); 
    { 
        for ( new i = 0; i < count; i++ ) 
        { 
            if ( is_user_connected(players[i]) ) 
            { 
                message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText") , _, players[i]); 
                write_byte(players[i]); 
                write_string(msg); 
                message_end(); 
            } 
        } 
    } 
}  

stock set_weapon_anim(id, anim)
{
	set_pev(id, pev_weaponanim, anim)
	message_begin(MSG_ONE_UNRELIABLE, SVC_WEAPONANIM, _, id)
	write_byte(anim)
	write_byte(pev(id, pev_body))
	message_end()
}

stock remove_entity_by_classname(const classname[])
{
	new ent = -1
	while((ent = engfunc(EngFunc_FindEntityByString, ent, "classname", classname)))
	{
		//if(pev(ent, pev_spawnflags) == 1)
		//changed this line...this will work now
		if(pev(ent, pev_spawnflags) != 1)
		{
			engfunc(EngFunc_RemoveEntity, ent)
		}
	}
}

stock ham_strip_weapon(id,weapon[])
{
    if(!equal(weapon,"weapon_",7)) return 0
 
    new wId = get_weaponid(weapon)
    if(!wId) return 0
 
    new wEnt
    while((wEnt = engfunc(EngFunc_FindEntityByString,wEnt,"classname",weapon)) && pev(wEnt,pev_owner) != id) {}
    if(!wEnt) return 0
 
    if(get_user_weapon(id) == wId) ExecuteHamB(Ham_Weapon_RetireWeapon,wEnt)
 
    if(!ExecuteHamB(Ham_RemovePlayerItem,id,wEnt)) return 0
    ExecuteHamB(Ham_Item_Kill,wEnt);
 
    set_pev(id,pev_weapons,pev(id,pev_weapons) & ~(1<<wId))
     
    return 1
}
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
