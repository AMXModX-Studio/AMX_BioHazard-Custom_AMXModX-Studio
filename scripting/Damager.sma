#include <amxmodx>
#include <hamsandwich>

new g_HudSyncMsg, g_HudSyncMsg2;

new g_iMaxPlayers;
public plugin_init()
{
	register_plugin("Damager", "1.0.0", "neygomon");
	
	RegisterHam( Ham_TakeDamage , "player" , "fw_HamTakeDamage" );
	
	g_iMaxPlayers = get_maxplayers();
	
	g_HudSyncMsg 	= CreateHudSyncObj();
	g_HudSyncMsg2 	= CreateHudSyncObj();
}
public fw_HamTakeDamage( iVictim , iInflictor , iAttacker , Float:fDamage , iBitDamage ) 
{   
	if(get_user_team(iAttacker) == 1 && PlayersCount() != 1)
		return HAM_IGNORED;
	
	if(!is_user_connected(iAttacker) || !is_user_connected(iVictim) || iAttacker == iVictim)
		return HAM_IGNORED;
	
	if(get_user_team(iVictim) == get_user_team(iAttacker))
		return HAM_IGNORED;
	
	if(floatround(fDamage,floatround_ceil) < 1)
		return HAM_IGNORED;
	
	ShowHud(iAttacker , 0, "%i^n", floatround(fDamage,floatround_ceil));
	ShowHud(iAttacker , 1, "%i^n", get_user_health(iVictim));
	
	return HAM_IGNORED;
}

public PlayersCount(){
	new iCount = 0;
	for(new iPlayer = 1; iPlayer <= g_iMaxPlayers; iPlayer++)
		if(is_user_alive(iPlayer) && get_user_team(iPlayer) == 2)
			iCount++;
	
	return iCount;
}

ShowHud(id, Type, Msg[], any:...)
{
	static szText[10]; vformat(szText, charsmax(szText), Msg, 4);
	switch(Type)
	{
		case 0: set_hudmessage(0, 0, 200, 0.55, 0.49, 2, 0.1, 4.0, 0.02, 0.02, -1);
		case 1: set_hudmessage(0, 200, 0, -1.0, 0.55, 2, 0.1, 4.0, 0.02, 0.02, -1);
	}
	ShowSyncHudMsg(id, Type == 0 ? g_HudSyncMsg : g_HudSyncMsg2, szText);
}
