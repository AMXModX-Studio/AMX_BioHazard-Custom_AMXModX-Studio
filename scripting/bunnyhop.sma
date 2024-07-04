#include <amxmodx>
#include <cstrike>
// #include <engine>
#include <fakemeta>
#include <hamsandwich>
#include <biohazard>

new bool:bHasIsBhop[33];
new iCvarItemCost

public plugin_init()
{
	register_plugin("Bhop buy", "1.0", "KTO-TO");

	RegisterHam(Ham_Player_Jump, "player", "HamHook_PlayerJump", false);
	
	//Команды
	register_clcmd("say bhop","cmdBuyBhop")
	register_clcmd("say /bhop","cmdBuyBhop")
	register_clcmd("bhop", "cmdBuyBhop")
	
	//Регистрация переменных
	iCvarItemCost = register_cvar("bhop_cost", "1500")
}

public client_putinserver(idUser)
{
	bHasIsBhop[idUser] = false;
}

public HamHook_PlayerJump(idUser)
{
	if(!is_user_alive(idUser)) return;
		
	if(bHasIsBhop[idUser] || get_user_flags(idUser) & ADMIN_SLAY)
	{
		if(~pev(idUser, pev_oldbuttons) & IN_JUMP)
		{
			new iFlags = pev(idUser, pev_flags);
			if(iFlags & (FL_ONGROUND|FL_CONVEYOR))
			{
				new Float:vecVelocity[3];
				pev(idUser, pev_velocity, vecVelocity);
				vecVelocity[2] = 270.0;
				set_pev(idUser, pev_velocity, vecVelocity);
			}
		}
		else if(pev(idUser, pev_flags) & (FL_ONGROUND|FL_CONVEYOR))
		{
			new Float:vecVelocity[3]; 
			pev(idUser, pev_velocity, vecVelocity);
			
			if(!is_user_zombie(idUser))
			{
				vecVelocity[2] = 250.0;
			}
			else vecVelocity[2] = 270.0;
			
			set_pev(idUser, pev_velocity, vecVelocity);
			set_pev(idUser, pev_gaitsequence, 6);
		}
	}
}

//Команда покупки предмета
public cmdBuyBhop(id)
{
	if ( get_user_flags( id ) & ADMIN_SLAY )
	{
		ChatColor ( id, "!t[!g%s!t] !yВы админ, у вас уже есть распрыжка!", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
		return PLUGIN_HANDLED
	}
	
	if ( bHasIsBhop[id] )
	{
		ChatColor ( id, "!t[!g%s!t] !yУ вас уже есть распрыжка!", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
		return PLUGIN_HANDLED
	}

	if ( cs_get_user_money ( id ) < get_pcvar_num ( iCvarItemCost ) )
	{
		ChatColor ( id, "!t[!g%s!t] !yУ вас недостаточно денег!", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
		return PLUGIN_HANDLED
	}

	cs_set_user_money ( id, cs_get_user_money ( id ) - get_pcvar_num ( iCvarItemCost ) )
	bHasIsBhop[id] = true
	ChatColor ( id, "!t[!g%s!t] !yВы купили распрыжку", is_user_zombie ( id ) ? "Zm Shop" : "Shop" )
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
