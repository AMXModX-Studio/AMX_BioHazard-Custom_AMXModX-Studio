#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <csdm>
#include <colorchat>

new bool:g_StopRespawn[33]
new CsTeams:g_TeamRespawn[33]

public csdm_Init(const version[])
{
    if (version[0] == 0)
    {
        set_fail_state("CSDM failed to load.")
        return
    }
}

public plugin_init()
{
	register_plugin("CSDM Spec", "1.0", "miRror")
	register_clcmd("say /spec", "teamchange", ADMIN_IMMUNITY)
	register_clcmd("spec", "teamchange", ADMIN_IMMUNITY)
	set_msg_block( get_user_msgid( "ClCorpse" ), BLOCK_SET )
}

public csdm_PostDeath(killer, victim, headshot, const weapon[])
{
    if(g_StopRespawn[victim])
        return PLUGIN_HANDLED

    return PLUGIN_CONTINUE
}

public client_connect(id)
{
	g_StopRespawn[id] = false
}

public teamchange(id, level)
{
	if (!is_user_connected(id))
		return PLUGIN_HANDLED
		
	if(!(get_user_flags(id) & level))
	{
		ColorChat(id,GREEN,"^4[^1Инфомация^4] ^1Команда доступна только админам!" )
		return PLUGIN_HANDLED
	}
	
	new CsTeams:Team = cs_get_user_team(id)
	
	if(Team == CS_TEAM_T || Team == CS_TEAM_CT)
	{
		g_StopRespawn[id] = true
		user_silentkill(id)
		g_TeamRespawn[id] = Team
		cs_set_user_team(id, CS_TEAM_SPECTATOR)
		ColorChat(id,GREEN,"^4[^1Действие^4] ^1Вы перешли в наблюдателей!" )
	} else {
		g_StopRespawn[id] = false
		cs_set_user_team(id, g_TeamRespawn[id])
		csdm_respawn(id)
		ColorChat(id,GREEN,"^4[^1Действие^4] ^1Вы вернулись в игру!" )
	}
	return PLUGIN_CONTINUE
}