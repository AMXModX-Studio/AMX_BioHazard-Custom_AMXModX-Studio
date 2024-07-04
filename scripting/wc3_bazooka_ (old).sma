#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <engine>
#include <fun>
#include <cstrike>
#include <amxmisc>
#include <war3ft_natives.inc>

native is_user_zombie ( id )

#define TE_EXPLOSION 		3
#define TE_EXPLFLAG_NONE 	0
#define TE_SMOKE 		5
#define TE_BLOODSPRITE		115
#define TE_MODEL		106
#define TE_WORLDDECAL		116

new const g_item_name[] = {"Базука"}
new g_itemid_bazooka
new iCvarItemCost,iCvarOnOffItem

new g_sModelIndexFireball, g_sModelIndexSmoke, rocketsmoke
new bool:CanShoot[33], bool:hasBazooka[33]
new mdl_gib_flesh, mdl_gib_head, mdl_gib_legbone, mdl_gib_lung, mdl_gib_meat, mdl_gib_spine, spr_blood_drop, spr_blood_spray

public plugin_init() 
{
	register_plugin("BazookaAdvanced", "1.3", "Major Victory")

	iCvarItemCost = register_cvar("wc3_bazooka_cost", "4000");
	iCvarOnOffItem = register_cvar("wc3_bazooka_on_off", "1");
	register_concmd("amx_givebazooka", "give_bazooka", ADMIN_RCON, "<name/id>");
	
	g_itemid_bazooka = wc3_register_extra_item(g_item_name, get_pcvar_num(iCvarItemCost),iCvarOnOffItem,1)
	
	register_cvar("amx_bazooka_damageradius", "250")
	register_cvar("amx_bazooka_maxdamage", "150")
	register_cvar("amx_bazooka_reloadtime", "2.5")
	register_cvar("amx_bazooka_trailtime", "30")
	register_cvar("amx_bazooka_velocity", "700")
	
	register_event("DeathMsg", "player_die", "a")
	register_event("CurWeapon", "check_model", "be")
	register_event("TextMsg", "bomb_msg", "b", "2=#C4_Plant_At_Bomb_Spot")
	register_event("TextMsg", "ev_RoundRestart", "a", "2=#Game_will_restart_in")
	
	register_clcmd("drop", "handle_drop")
	
	register_forward(FM_SetModel, "forward_setmodel")
}

public plugin_precache() 
{
	precache_model("models/wc3_Shop/bazooka/fire_bazooka.mdl")
	//precache_model("models/wc3_Shop/bazooka/w_rpg_vechta_new.mdl")
	precache_model("models/wc3_Shop/bazooka/v_rpg_vechta_new.mdl")
	precache_model("models/wc3_Shop/bazooka/p_rpg_vechta_new.mdl")
	precache_sound("weapons/rocketfire1.wav")
	precache_sound("weapons/nuke_fly.wav")// <-- this is the only non-game sound file, make sure you have it
	precache_sound("weapons/dryfire1.wav")
	spr_blood_drop = precache_model("sprites/blood.spr")
	spr_blood_spray = precache_model("sprites/bloodspray.spr")
	mdl_gib_flesh = precache_model("models/Fleshgibs.mdl")
	mdl_gib_head = precache_model("models/GIB_Skull.mdl")
	mdl_gib_legbone = precache_model("models/GIB_Legbone.mdl")
	mdl_gib_lung = precache_model("models/GIB_Lung.mdl")
	mdl_gib_meat = precache_model("models/GIB_B_Gib.mdl")
	mdl_gib_spine = precache_model("models/GIB_B_Bone.mdl")
	g_sModelIndexFireball = precache_model("sprites/zerogxplode.spr")
	g_sModelIndexSmoke  = precache_model("sprites/steam1.spr")
	rocketsmoke = precache_model("sprites/smoke.spr")
}

public wc3_extra_item_selected(id, itemid)   
	if (itemid == g_itemid_bazooka)  
		givebazooka(id)

public givebazooka(id)
{
	give_item(id, "weapon_c4")
	cs_set_user_plant(id,0,0)
	hasBazooka[id] = true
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
			entity_set_model(RocketEnt, "models/wc3_Shop/bazooka/fire_bazooka.mdl")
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
			if (!is_user_alive(i) || !is_user_zombie ( i ) )
				continue
				
			get_user_origin(i, PlayerPos)
			
			distance = get_distance(PlayerPos, NonFloatEndOrigin)

			if (distance <= damageradius) {
				message_begin(MSG_ONE, get_user_msgid("ScreenShake"), {0,0,0}, i)  // Shake Screen
				write_short(1<<14)
				write_short(1<<14)
				write_short(1<<14)
				message_end()
				
				iTotalDamage += damage = maxdamage - floatround(floatmul(float(maxdamage), floatdiv(float(distance), float(damageradius))))

				if (damage < get_user_health(i))
					set_user_health(i, get_user_health(i) - damage)
				else {
					set_msg_block(get_user_msgid("DeathMsg"), BLOCK_SET)
					user_kill(i, 1)
					set_msg_block(get_user_msgid("DeathMsg"), BLOCK_NOT)
					
					message_begin(MSG_BROADCAST, get_user_msgid("DeathMsg"))  // Kill-Log oben rechts
					write_byte(attacker)  // Attacker
					write_byte(i)  // Victim
					write_byte(0)  // Headshot
					write_string("bazooka")
					message_end()
					if (damage > 100) { //begin gibs and effects (made by mike_cao)
						new iOrigin[3]
						get_user_origin(i,iOrigin) // Effects
						set_pev(i, pev_effects, EF_NODRAW)
						fx_gib_explode(iOrigin,3)
						fx_blood_large(iOrigin,5)
						fx_blood_small(iOrigin,15)
						iOrigin[2] = iOrigin[2]-20 // Hide body
						set_user_origin(i,iOrigin)
					} //end gibs and effects
					
					new f = get_user_frags(attacker)
					new m = cs_get_user_money(attacker)
					
					set_user_frags(attacker, f + 1)
					cs_set_user_money(attacker, m + 1000)				
				}
			}
		}
		if(iTotalDamage > 0) client_print(attacker, print_center, "Вы нанесли урона: %i", iTotalDamage)
		remove_entity(ptr)
	}
}

public client_PreThink(id) 
{
	if (is_user_alive(id)) 
	{
		new weaponid, clip, ammo
		weaponid = get_user_weapon(id, clip, ammo)
		if ((weaponid == CSW_C4) && hasBazooka[id]) {
			new attack = get_user_button(id) & IN_ATTACK
			new oldattack = get_user_oldbutton(id) & IN_ATTACK
			if (attack && !oldattack  && (cs_get_user_plant(id) != 1)) 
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
		entity_set_string(id, EV_SZ_viewmodel, "models/wc3_Shop/bazooka/v_rpg_vechta_new.mdl")
		entity_set_string(id, EV_SZ_weaponmodel, "models/wc3_Shop/bazooka/p_rpg_vechta_new.mdl")
	}
	return PLUGIN_HANDLED
}

public client_connect(id) 
{
	CanShoot[id] = true
	hasBazooka[id] = false
}

public player_die(id) 
{
	new victim
	
	victim = read_data(2)
	hasBazooka[victim] = false
	if ((cs_get_user_plant(victim) == 1)) {
		cs_set_user_plant(victim,0,0)
	}
}

public handle_drop(id)
{
	new weaponid, clip, ammo
	weaponid = get_user_weapon(id, clip, ammo)
	if (weaponid == CSW_C4 && cs_get_user_plant(id) != 1) {
		client_print(id, print_center, "Нельзя выбросить базуку")
		return PLUGIN_HANDLED
	}
	return PLUGIN_CONTINUE
}

/************************************************************
* GIB FUNCTIONS (made by mike_cao)
************************************************************/

static fx_blood_small(origin[3],num)
{
	// Blood decals
	static const blood_small[7] = {190,191,192,193,194,195,197}

	// Small splash
	for (new j = 0; j < num; j++) {
		message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
		write_byte(TE_WORLDDECAL)
		write_coord(origin[0]+random_num(-100,100))
		write_coord(origin[1]+random_num(-100,100))
		write_coord(origin[2]-36)
		write_byte(blood_small[random_num(0,6)]) // index
		message_end()
	}
}

static fx_blood_large(origin[3],num)
{
	// Blood decals
	static const blood_large[2] = {204,205}
	
	// Large splash
	for (new i = 0; i < num; i++) {
		message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
		write_byte(TE_WORLDDECAL)
		write_coord(origin[0]+random_num(-50,50))
		write_coord(origin[1]+random_num(-50,50))
		write_coord(origin[2]-36)
		write_byte(blood_large[random_num(0,1)]) // index
		message_end()
	}
}

static fx_gib_explode(origin[3],num)
{
	new flesh[3], x, y, z
	flesh[0] = mdl_gib_flesh
	flesh[1] = mdl_gib_meat
	flesh[2] = mdl_gib_legbone
	
	// Gib explosion
	// Head
	message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte(TE_MODEL)
	write_coord(origin[0])
	write_coord(origin[1])
	write_coord(origin[2])
	write_coord(random_num(-100,100))
	write_coord(random_num(-100,100))
	write_coord(random_num(100,200))
	write_angle(random_num(0,360))
	write_short(mdl_gib_head)
	write_byte(0) // bounce
	write_byte(500) // life
	message_end()
	
	// Spine
	message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
	write_byte(TE_MODEL)
	write_coord(origin[0])
	write_coord(origin[1])
	write_coord(origin[2])
	write_coord(random_num(-100,100))
	write_coord(random_num(-100,100))
	write_coord(random_num(100,200))
	write_angle(random_num(0,360))
	write_short(mdl_gib_spine)
	write_byte(0) // bounce
	write_byte(500) // life
	message_end()
	
	// Lung
	for(new i = 0; i < random_num(1,2); i++) {
		message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
		write_byte(TE_MODEL)
		write_coord(origin[0])
		write_coord(origin[1])
		write_coord(origin[2])
		write_coord(random_num(-100,100))
		write_coord(random_num(-100,100))
		write_coord(random_num(100,200))
		write_angle(random_num(0,360))
		write_short(mdl_gib_lung)
		write_byte(0) // bounce
		write_byte(500) // life
		message_end()
	}
	
	// Parts, 10 times
	for(new i = 0; i < 10; i++) {
		message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
		write_byte(TE_MODEL)
		write_coord(origin[0])
		write_coord(origin[1])
		write_coord(origin[2])
		write_coord(random_num(-100,100))
		write_coord(random_num(-100,100))
		write_coord(random_num(100,200))
		write_angle(random_num(0,360))
		write_short(flesh[random_num(0,2)])
		write_byte(0) // bounce
		write_byte(500) // life
		message_end()
	}
	
	// Blood
	for(new i = 0; i < num; i++) {
		x = random_num(-100,100)
		y = random_num(-100,100)
		z = random_num(0,100)
		for(new j = 0; j < 3; j++) {
			message_begin(MSG_BROADCAST,SVC_TEMPENTITY)
			write_byte(TE_BLOODSPRITE)
			write_coord(origin[0]+(x*j))
			write_coord(origin[1]+(y*j))
			write_coord(origin[2]+(z*j))
			write_short(spr_blood_spray)
			write_short(spr_blood_drop)
			write_byte(229) // color index
			write_byte(15) // size
			message_end()
		}
	}
}