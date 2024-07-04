#include <amxmodx>
#include <amxmisc>
#include <fakemeta>
#include <fun>
#include <hamsandwich>
#include <biohazard>

#define PLUGIN "BIOKnife"
#define VERSION "1.5"
#define AUTHOR "ViniPux"

#define KNIFE_KNOCK 13.5
#define KNIFE_KNOCK2 22.5

#define DMG_HEGRENADE	(1<<24)

new usknife[33]
new g_cvar_mapze

new cvar_knock_enable
public plugin_init() 
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	register_clcmd("say /knife","cmdMenuKnife")
	register_clcmd("say knife","cmdMenuKnife")
	register_clcmd("knife","cmdMenuKnife")
	register_forward(FM_EmitSound, "fw_EmitSound")
	RegisterHam(Ham_TakeDamage, "player", "Player_TakeDamage")
	register_event("CurWeapon", "Event_CurWeapon", "be", "1=1")	
	g_cvar_mapze = register_cvar("ze_mapblock", "1")
	
	cvar_knock_enable = register_cvar("zm_knock_enable", "1")
}
public client_putinserver(id)
{
	usknife[id] = 3
	if(get_pcvar_num(g_cvar_mapze))
	{
		new mapname[32]
		get_mapname(mapname, charsmax(mapname))
	       
		if(equali(mapname,"ze_",3))
			usknife[id] = 0
	}
}
public Event_CurWeapon(player)
{
	if(is_user_zombie(player))
	return PLUGIN_CONTINUE

	if(!usknife[player])
		return PLUGIN_CONTINUE
	
	if(!(get_user_flags(player) & ADMIN_RESERVATION) || !is_user_alive(player))
		return PLUGIN_CONTINUE

	if(read_data(2) != CSW_KNIFE)
		set_user_gravity(player,1.0)
	
	if(read_data(2) == CSW_KNIFE && usknife[player] == 3)
	{
		set_pev(player, pev_viewmodel2, "models/bioknife/v_stik.mdl")
		set_pev(player, pev_weaponmodel2, "models/bioknife/p_stik.mdl")
		set_user_gravity(player,1.0)
		set_user_maxspeed(player,300.0)
	}
	
	if(read_data(2) == CSW_KNIFE  && usknife[player] == 2)
	{
		set_pev(player, pev_viewmodel2, "models/bioknife/v_moto.mdl")
		set_pev(player, pev_weaponmodel2, "models/bioknife/p_moto.mdl")
		set_user_gravity(player,1.0)
		set_user_maxspeed(player,255.0)
	}
	
	if(read_data(2) == CSW_KNIFE && usknife[player] == 1)
	{
		set_pev(player, pev_viewmodel2, "models/bioknife/v_hammer.mdl")
		set_pev(player, pev_weaponmodel2, "models/bioknife/p_hammer.mdl")
		set_user_gravity(player,1.0)
		set_user_maxspeed(player,255.0)
	}
	
	return PLUGIN_CONTINUE
}
public plugin_precache()
{
	precache_model("models/bioknife/v_moto.mdl") 
	precache_model("models/bioknife/v_hammer.mdl") 
	precache_model("models/bioknife/v_stik.mdl")
	precache_model("models/v_knife.mdl")
	precache_model("models/bioknife/p_moto.mdl")
	precache_model("models/bioknife/p_hammer.mdl")
	precache_model("models/bioknife/p_stik.mdl")
	precache_model("models/p_knife.mdl")
	
	precache_sound( "bioknife/strong/knife_slash1.wav" )
	precache_sound( "bioknife/strong/knife_hit1.wav" )
	precache_sound( "bioknife/strong/knife_hit2.wav" )
	precache_sound( "bioknife/strong/knife_stab.wav" )
	precache_sound( "bioknife/strong/knife_deploy1.wav" )
	precache_sound( "bioknife/strong/frostnova.wav" )
	
	precache_sound( "bioknife/moto/MTSlash.wav" )	
	precache_sound( "bioknife/moto/MTHitWall.wav" )
	precache_sound( "bioknife/moto/MTStab.wav" ) 
	precache_sound( "bioknife/moto/MTConvoca.wav" )
	precache_sound( "bioknife/moto/MTHit2.wav" )
	
	precache_sound( "bioknife/hammer/knife_slash1_off.wav" )
	precache_sound( "bioknife/hammer/hit2.wav" )
	precache_sound( "bioknife/hammer/hit1.wav" )
	precache_sound( "bioknife/hammer/knifedeploy.wav" )
	precache_sound( "bioknife/hammer/knife_stab123.wav" )
}
public Player_TakeDamage(victim, inflictor, attacker, Float:damage, bitsDamage)
{
	if(!get_pcvar_num(cvar_knock_enable))
	{
		if(!is_user_zombie(victim))
			return;
	}
	if(inflictor != attacker) return;
	//if(get_user_weapon(attacker) != CSW_KNIFE) return;
	
	if(is_user_alive(attacker)
	&& is_user_alive(victim)
	&& !is_user_zombie(attacker)
	&& get_user_flags(attacker) & ADMIN_RESERVATION
	&& get_user_weapon(attacker) == CSW_KNIFE
	&& bitsDamage & ~DMG_HEGRENADE)
	{
		switch(usknife[attacker])
		{
			case 1:
			{
				new bsButton = pev(attacker, pev_button)
				new Float:fKnock
				
				if(bsButton & IN_ATTACK) 
				{
					fKnock = KNIFE_KNOCK
					SetHamParamFloat(4, 100.0)
				}
				else if(bsButton & IN_ATTACK2)
				{
					fKnock = KNIFE_KNOCK2
					SetHamParamFloat(4, 200.0)
				}
				
				new Float:fVelocity[3], Float:fNewVelocity[3]
				pev(victim, pev_velocity, fVelocity)
				
				new Float:fVictimOrigin[3], Float:fAttackerOrigin[3]
				pev(victim, pev_origin, fVictimOrigin)
				pev(attacker, pev_origin, fAttackerOrigin)
				
				fNewVelocity[0] = fVictimOrigin[0] - fAttackerOrigin[0]
				fNewVelocity[1] = fVictimOrigin[1] - fAttackerOrigin[1]
				
				new Float:fLargestNum = 0.0
				
				if(0 <= floatcmp(floatabs(fNewVelocity[0]), floatabs(fNewVelocity[1])) <= 1)
				{
					if(floatabs(fNewVelocity[0]) > 0)
						fLargestNum = floatabs(fNewVelocity[0])
				}
				else
				{
					if(floatabs(fNewVelocity[1]) > 0)
						fLargestNum = floatabs(fNewVelocity[1])
				}
				
				fNewVelocity[0] /= fLargestNum
				fNewVelocity[1] /= fLargestNum
				
				fVelocity[0] = fNewVelocity[0] * fKnock * 3000 / get_distance_f(fVictimOrigin, fAttackerOrigin)
				fVelocity[1] = fNewVelocity[1] * fKnock * 3000 / get_distance_f(fVictimOrigin, fAttackerOrigin)
				
				if(fNewVelocity[0] <= 20.0 || fNewVelocity[1] <= 20.0)
					fNewVelocity[2] = random_float(200.0 , 275.0)

				fNewVelocity[0] += fVelocity[0]
				fNewVelocity[1] += fVelocity[1]
				set_pev(victim, pev_velocity, fNewVelocity)
			}
			case 2:
			{
				if(get_user_team(attacker) != get_user_team(victim))
				{
					new bsButton = pev(attacker, pev_button)
					
					if(bsButton & IN_ATTACK)
						SetHamParamFloat(4, 400.0)
					else if(bsButton & IN_ATTACK2)
						SetHamParamFloat(4, 700.0)
				}
			}
			case 3:
			{
				if(get_user_team(attacker) != get_user_team(victim))
				{
					new bsButton = pev(attacker, pev_button)
					
					if(bsButton & IN_ATTACK)
						SetHamParamFloat(4, 50.0)
					else if(bsButton & IN_ATTACK2)
						SetHamParamFloat(4, 80.0)
				}
			}
		}
	}
}

public fw_EmitSound(id, channel, const sample[], Float:volume, Float:attn, flags, pitch)
{
	if(!is_user_connected(id))
		return FMRES_IGNORED;
	
	if(!(get_user_flags(id) & ADMIN_RESERVATION))
		return FMRES_IGNORED;

	if(is_user_zombie(id))
	return FMRES_IGNORED;
	
	
	if (usknife[id] == 1 &&equal(sample[8], "kni", 3))
	{
		volume = 0.6;
		
		if (equal(sample[14], "sla", 3))
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/hammer/knife_slash1_off.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
		if(equal(sample,"weapons/knife_deploy1.wav"))
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/hammer/knifedeploy.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
		if (equal(sample[14], "hit", 3))
		{
			if (sample[17] == 'w') 
			{
				engfunc(EngFunc_EmitSound, id, channel,"bioknife/hammer/hit1.wav", volume, attn, flags, pitch);
				return FMRES_SUPERCEDE;
			}
			else 
			{
				engfunc(EngFunc_EmitSound, id, channel, "bioknife/hammer/hit2.wav", volume, attn, flags, pitch);
				return FMRES_SUPERCEDE;
			}
		}
		if (equal(sample[14], "sta", 3)) 
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/hammer/knife_stab123.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
	}	
	if (usknife[id] == 2 &&equal(sample[8], "kni", 3))
	{
		volume = 0.6;
		
		if (equal(sample[14], "sla", 3))
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/moto/MTSlash.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
		if(equal(sample,"weapons/knife_deploy1.wav"))
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/moto/MTConvoca.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
		if (equal(sample[14], "hit", 3))
		{
			if (sample[17] == 'w') 
			{
				engfunc(EngFunc_EmitSound, id, channel,"bioknife/moto/MTHitWall.wav", volume, attn, flags, pitch);
				return FMRES_SUPERCEDE;
			}
			else 
			{
				engfunc(EngFunc_EmitSound, id, channel, "bioknife/moto/MTHit2.wav", volume, attn, flags, pitch);
				return FMRES_SUPERCEDE;
			}
		}
		if (equal(sample[14], "sta", 3)) 
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/moto/MTStab.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
	}
	
	if (usknife[id] == 3 &&equal(sample[8], "kni", 3))
	{
		volume = 0.6;
		
		if (equal(sample[14], "sla", 3))
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/strong/knife_slash1.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
		if(equal(sample,"weapons/knife_deploy1.wav"))
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/strong/knife_deploy1.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
		if (equal(sample[14], "hit", 3))
		{
			if (sample[17] == 'w') 
			{
				engfunc(EngFunc_EmitSound, id, channel,"bioknife/strong/knife_hit1.wav", volume, attn, flags, pitch);
				return FMRES_SUPERCEDE;
			}
			else 
			{
				engfunc(EngFunc_EmitSound, id, channel, "bioknife/strong/knife_hit2.wav", volume, attn, flags, pitch);
				return FMRES_SUPERCEDE;
			}
		}
		if (equal(sample[14], "sta", 3)) 
		{
			engfunc(EngFunc_EmitSound, id, channel, "bioknife/strong/knife_stab.wav", volume, attn, flags, pitch);
			return FMRES_SUPERCEDE;
		}
	}
	return FMRES_IGNORED;
}

public cmdMenuKnife(id)
{
	if(!(get_user_flags(id) & ADMIN_RESERVATION))
	{
		client_printcolor(id,"/ctr[/gZM/ctr] /yНожи только для /gАдминов /yи /gВипов/y!")
		return PLUGIN_HANDLED
	}
	
	if(is_user_zombie(id))
	{
		client_printcolor(id,"/ctr[/gZM/ctr] /yНожи только для людей")
		return PLUGIN_HANDLED
	}
	
	if(get_user_team(id) == 3 || !is_user_alive(id))
	{
		client_printcolor(id,"/ctr[/gZM/ctr] /yНожи только для живых игроков")
		return PLUGIN_HANDLED
	}
	
	new menu = menu_create("\r Меню ножей", "menu_knfe")
	
	menu_additem(menu, "\yStick \w(\dскорость\w)","1")
	menu_additem(menu, "\yPilla \w(\dурон\w)","2")
	menu_additem(menu, "\yHammer \w(\dотскок\w)","3")
	menu_setprop(menu, MPROP_EXITNAME, "Выход")
	menu_setprop(menu, MPROP_EXIT,MEXIT_ALL)
		
	menu_display(id,menu,0)
	
	return PLUGIN_HANDLED
}
public menu_knfe(id, menu, item) 
{
	if(item == MENU_EXIT) 
	{
		menu_destroy(menu)
		return PLUGIN_HANDLED
	}
	
	if(is_user_zombie(id))
		return PLUGIN_CONTINUE

	new data[6], iName[64], access, callback
	menu_item_getinfo(menu, item, access, data, 5, iName, 63, callback)
	new name[32]
	get_user_name(id,name,31)
	
	new key = str_to_num(data)
	
	switch(key) 
	{
		case 1:{
			if(get_pcvar_num(g_cvar_mapze))
			{
				new mapname[32]
				get_mapname(mapname, charsmax(mapname))
	       
				if(equali(mapname,"ze_",3))
				{
					usknife[id] = 0
					engclient_cmd(id, "weapon_knife")
					set_pev(id, pev_viewmodel2, "models/v_knife.mdl")
					set_pev(id, pev_weaponmodel2, "models/p_knife.mdl")
					client_printcolor(id,"/ctr[/gZM/ctr] /yНа этой карте нож скорости отключен!")
					return PLUGIN_HANDLED
				}
			}
			engclient_cmd(id, "weapon_knife")
			usknife[id]=3
			set_pev(id, pev_viewmodel2, "models/bioknife/v_stik.mdl")
			set_pev(id, pev_weaponmodel2, "models/bioknife/p_stik.mdl") 
			set_user_gravity(id,1.0)
			set_user_maxspeed(id,315.0)
			client_printcolor(id,"/ctr* /yТы взял /gStik",name)
		}
		case 2:{
			engclient_cmd(id, "weapon_knife")
			usknife[id]=2
			set_pev(id, pev_viewmodel2, "models/bioknife/v_moto.mdl")
			set_pev(id, pev_weaponmodel2, "models/bioknife/p_moto.mdl")  
			set_user_gravity(id,1.0)
			set_user_maxspeed(id,255.0)
			client_printcolor(id,"/ctr* /yТы взял /gPilLy",name)
		}
		case 3:{
			engclient_cmd(id, "weapon_knife")
			usknife[id]=1
			set_pev(id, pev_viewmodel2, "models/bioknife/v_hammer.mdl")
			set_pev(id, pev_weaponmodel2, "models/bioknife/p_hammer.mdl") 
			set_user_gravity(id,1.0)
			set_user_maxspeed(id,255.0)
			client_printcolor(id,"/ctr* /yТы взял /gHammer",name)
		}	
	}
	return PLUGIN_HANDLED
}
stock client_printcolor(const id, const input[], any:...)
{
	new count = 1, players[32];
	static msg[191];
	vformat(msg,190,input,3);
	replace_all(msg,190,"/g","^4");// green txt
	replace_all(msg,190,"/y","^1");// orange txt
	replace_all(msg,190,"/ctr","^3");// team txt
	replace_all(msg,190,"/w","^0");// team txt
	if (id) players[0] = id; else get_players(players,count,"ch");
	for (new i = 0; i < count; i++)
		if (is_user_connected(players[i]))
	{
		message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, players[i]);
		write_byte(players[i]);
		write_string(msg);
		message_end();
	}
}
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
