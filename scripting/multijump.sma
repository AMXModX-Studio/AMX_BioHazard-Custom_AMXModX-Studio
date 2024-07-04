#include <amxmodx>
#include <amxmisc>
#include <engine>
#include <cstrike>
#include <biohazard>
#include <hamsandwich>

new jumpnum[33] = 0
new bool:dojump[33] = false
new bool:bHasIsJump[33];
new iCvarItemCost

public plugin_init()
{
	register_plugin("MultiJump","1.1","Solo[59rus]")
	register_cvar("amx_maxjumps","1")
	
	//Закоментировать это если надо стобы прыжек оставался до смерти и ниже еще.
	RegisterHam(Ham_Killed, "player", "PlayerKilled", 1)
	
	register_event("HLTV", "NewRound", "a", "1=0", "2=0")

	register_clcmd("say jump","cmdBuyJump")
	register_clcmd("say /jump","cmdBuyJump")
	register_clcmd("jump", "cmdBuyJump")
	
	//Регистрация переменных
	iCvarItemCost = register_cvar("jump_cost", "2000")
}

//Закоментировать это если надо стобы прыжек оставался до смерти.
public NewRound()
{
	for (new id = 0; id < 32; id++)
	{
		bHasIsJump[id] = false;
	}
}

public client_putinserver(id)
{
	jumpnum[id] = 0
	dojump[id] = false
	bHasIsJump[id] = false;
}

public client_disconnect(id)
{
	jumpnum[id] = 0
	dojump[id] = false
	bHasIsJump[id] = false;
}

public PlayerKilled(Victim, Attacker)
{
	bHasIsJump[Victim] = false;
}

public client_PreThink(id)
{
	if(!is_user_alive(id)) return PLUGIN_CONTINUE
	if (!bHasIsJump[id]) return PLUGIN_CONTINUE
	if (!is_user_zombie(id)) return PLUGIN_CONTINUE
	new nbut = get_user_button(id)
	new obut = get_user_oldbutton(id)
	if((nbut & IN_JUMP) && !(get_entity_flags(id) & FL_ONGROUND) && !(obut & IN_JUMP))
	{
		if(jumpnum[id] < get_cvar_num("amx_maxjumps"))
		{
			dojump[id] = true
			jumpnum[id]++
			return PLUGIN_CONTINUE
		}
	}
	if((nbut & IN_JUMP) && (get_entity_flags(id) & FL_ONGROUND))
	{
		jumpnum[id] = 0
		return PLUGIN_CONTINUE
	}
	return PLUGIN_CONTINUE
}

public client_PostThink(id)
{
	if(!is_user_alive(id)) return PLUGIN_CONTINUE
	if (!bHasIsJump[id]) return PLUGIN_CONTINUE
	if (!is_user_zombie(id)) return PLUGIN_CONTINUE
	if(dojump[id] == true)
	{
		new Float:velocity[3]	
		entity_get_vector(id,EV_VEC_velocity,velocity)
		velocity[2] = random_float(265.0,285.0)
		entity_set_vector(id,EV_VEC_velocity,velocity)
		dojump[id] = false
		return PLUGIN_CONTINUE
	}
	return PLUGIN_CONTINUE
}	

public cmdBuyJump(id)
{
	
	if ( !is_user_zombie (id) )
	{
		ChatColor ( id, "!t[!g%s!t] !yДвойной прыжок доступен только для зомби!", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
		return PLUGIN_HANDLED
	}
	
	if ( bHasIsJump[id] )
	{
		ChatColor ( id, "!t[!g%s!t] !yУ вас уже есть двойной прыжок!", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
		return PLUGIN_HANDLED
	}

	if ( cs_get_user_money ( id ) < get_pcvar_num ( iCvarItemCost ) )
	{
		ChatColor ( id, "!t[!g%s!t] !yУ вас недостаточно денег!", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
		return PLUGIN_HANDLED
	}
	

	cs_set_user_money ( id, cs_get_user_money ( id ) - get_pcvar_num ( iCvarItemCost ) )
	bHasIsJump[id] = true
	ChatColor ( id, "!t[!g%s!t] !yВы купили двойной прыжок", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
	return PLUGIN_HANDLED
}

stock ChatColor(const id, const input[], any:...)
{
	new count = 1, players[32]
	static msg[191]
	vformat(msg, 190, input, 3)
	replace_all(msg, 190, "!g", "^4") 
	replace_all(msg, 190, "!y", "^1") 
	replace_all(msg, 190, "!t", "^3")
	if (id) players[0] = id; else get_players(players, count, "ch");
	{
		for (new i = 0; i < count; i++) {
			if (is_user_connected(players[i])) {
				message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, players[i])
				write_byte(players[i]);
				write_string(msg);
				message_end();
			}
		}
	}
}