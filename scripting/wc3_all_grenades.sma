#include <amxmodx>
#include <amxmisc>
#include <fun>
#include <war3ft_natives.inc>

new const g_item_name[] = {"Все гранаты"};

new g_itemid_humandodge,iCvarItemCost,iCvarOnOffItem

public plugin_init()
{
	register_plugin("CSSB [WC3] All Grenades", "1.2", "CSSB")
	
	iCvarItemCost = register_cvar("wc3_allgrenades_cost", "1200")
	iCvarOnOffItem = register_cvar("wc3_allgrenades_on_off", "1")
	register_concmd("amx_giveAllGrenades", "give_AllGrenades", ADMIN_RCON, "<name/id>");
	
	g_itemid_humandodge = wc3_register_extra_item(g_item_name, get_pcvar_num(iCvarItemCost),iCvarOnOffItem,1)
}

public wc3_extra_item_selected(id, itemid)   
	if (itemid == g_itemid_humandodge)  
		giveAllGrenades(id);

public giveAllGrenades(id)
{
	give_item(id,"weapon_hegrenade")
	give_item(id,"weapon_flashbang")
	give_item(id,"weapon_flashbang")
	give_item(id,"weapon_smokegrenade")
	
	return PLUGIN_CONTINUE;
}

public give_AllGrenades(id, level, cid)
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
	giveAllGrenades(player)
	return PLUGIN_CONTINUE
}	
