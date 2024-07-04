#include <amxmodx>

new g_HudSyncMsg, g_HudSyncMsg2;

public plugin_init()
{
	register_plugin("Damager", "1.0.0", "neygomon");
	register_event("Damage", "eDamage", "b", "2!0", "3=0", "4!0");
	
	g_HudSyncMsg 	= CreateHudSyncObj();
	g_HudSyncMsg2 	= CreateHudSyncObj();
}

public eDamage(id)
{
	static attID; attID = get_user_attacker(id);
	if(!is_user_connected(attID) || !is_user_connected(id)) return;
	
	ShowHud(attID, 0, "%i^n", read_data(2));
	ShowHud(attID, 1, "%i^n", get_user_health(id));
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