#include <amxmodx>
#include <cstrike>
#include <nvault>

new g_Vault, g_AuthID[33][35]
new bool: Loaded[33];

public plugin_init() {
	register_plugin("Money Saved", "0.1", "Alienware")
}

public plugin_cfg() 
{
	g_Vault = nvault_open("saved_money")
}

public plugin_end()
	nvault_close(g_Vault)

public client_disconnect(id)
{
	if(!is_user_connected(id)) return;
	
	if(Loaded[id])
		SaveMoney(id);
	else log_to_file("addons/amxmodx/logs/Money.log", "Money is Not Saved, because is not loaded. [%s]", g_AuthID[id]);
}
	
public client_putinserver(id)
{
	Loaded[id] = false;
	GiveSavedMoney(id)
	
	set_task(6.0, "ChangeBool", id);
}

public ChangeBool(id)
{
	if(is_user_connected(id)) Loaded[id] = true;
}

public SaveMoney(id) 
{
	new g_Money[7], g_Key[40]
	
	if(is_user_connected(id)) 
	{
		formatex(g_Key, charsmax(g_Key), "%s_MONEY", g_AuthID[id])
		formatex(g_Money, charsmax(g_Money), "%d", cs_get_user_money(id))
	}
	
	nvault_set(g_Vault, g_Key, g_Money)
	log_to_file("addons/amxmodx/logs/Money.log", "Money is Saved, amount: %d. [%s]", cs_get_user_money(id), g_AuthID[id]);
}

public GiveSavedMoney(id) {

	get_user_authid(id, g_AuthID[id], charsmax(g_AuthID[]));

	new g_Key[40]
	formatex(g_Key, charsmax(g_Key), "%s_MONEY", g_AuthID[id])
	new g_Money = nvault_get(g_Vault, g_Key)
	
	if(g_Money) 
	{
		cs_set_user_money(id, g_Money, 1)
		//Loaded[id] = true;
		log_to_file("addons/amxmodx/logs/Money.log", "Money is Loaded, amount %d [%s]", g_Money, g_AuthID[id]);
	}
	else 	log_to_file("addons/amxmodx/logs/Money.log", "Money is not Loaded, because not founded [%s]", g_AuthID[id]);
}
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
