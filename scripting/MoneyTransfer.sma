/* MoneyTransfer v0.3 */

#include <amxmodx>
#include <amxmisc>
#include <cstrike>

#define PLUGIN "MoneyTransfer"
#define VERSION "0.3"
#define AUTHOR "ZETA [M|E|N]"

const _ADMIN          = ADMIN_CHAT;
const MAX_MONEY       = 50000;      // Макс. кол-во денег простым игрокам 
const MAX_ADMIN_MONEY = 100000;     // Макс. кол-во денег админам

new players_menu,money_menu,players[32],num,i,iMoney
new szName[32],info[10],player,addmenu[121]
new data[32], iName[64],money,transfer[7]
new accessmenu, callback,player_money

public plugin_init() {
	register_plugin("MoneyTransfer","0.3","ZETA [M|E|N]")
	register_clcmd("say /money","func_money_transfer",ADMIN_ALL,"")
}

public func_money_transfer(id) 
{
	players_menu=menu_create("\rПередать деньги игроку^n\yСтраница","players_menu_handler")
	
	get_players(players, num, "h");
	
	for(i = 0; i < num; i++) 
	{
		if(players[i] != id)
		{	
			iMoney = cs_get_user_money(players[i]);
			
			get_user_name(players[i], szName, 31);
			num_to_str(players[i], info,9);
			
			new szBuffer[64];
			format(szBuffer, charsmax(szBuffer), "%s \y %d $ ", szName, iMoney)
			menu_additem(players_menu, szBuffer, info)
			
			menu_setprop(players_menu, MPROP_EXIT, MEXIT_ALL)
			menu_setprop(players_menu, MPROP_EXITNAME, "Выход")
		}
	}
	
	menu_display(id, players_menu, 0)
	return PLUGIN_HANDLED
}

public players_menu_handler(id,players_menu,item) 
{
	if(item == MENU_EXIT) return PLUGIN_HANDLED;
	
	menu_item_getinfo(players_menu,item,accessmenu,data,31,iName,63,callback)
	
	player=str_to_num(data)
	
	get_user_name(player,szName,31)
	money=cs_get_user_money(id)
	if(!is_user_connected(player)) return PLUGIN_HANDLED
	player_money=cs_get_user_money(player)
	format(addmenu,120,"Перевести \y%s",szName)
	transfer={0,0,0,0,0,0,0}
	
	money_menu = menu_create(addmenu,"money_menu_handler");
	if(money>=500) {
		transfer[1]=1
		menu_additem(money_menu,"\w500$")
	}
	else menu_additem(money_menu,"\d500$")
	
	if(money>=1000) {
		transfer[2]=1
		menu_additem(money_menu,"\w1000$")
	}
	else menu_additem(money_menu,"\d1000$")
	
	if(money>=3000) {
		transfer[3]=1
		menu_additem(money_menu,"\w3000$")
	}
	else menu_additem(money_menu,"\d3000$")
	
	if(money>=5000) {
		transfer[4]=1
		menu_additem(money_menu,"\w5000$")
	}
	else menu_additem(money_menu,"\d5000$")
	
	if(money>=8000) {
		transfer[5]=1
		menu_additem(money_menu,"\w8000$")
	}
	else menu_additem(money_menu,"\d8000$")
	
	if(money>=10000) {
		transfer[6]=1
		menu_additem(money_menu,"\w10000$")
	}
	else menu_additem(money_menu,"\d10000$")
	// menu_setprop(money_menu, MPROP_EXIT, MEXIT_ALL)
	// menu_setprop(money_menu, MPROP_EXITNAME, "Выход")
	// menu_setprop(money_menu,MPROP_PERPAGE,0)
	menu_setprop(money_menu, MPROP_EXIT, MEXIT_ALL)
	menu_setprop(money_menu, MPROP_EXITNAME, "Выход")
	menu_display(id,money_menu,0)
	return PLUGIN_HANDLED
}

public money_menu_handler(id,money_menu,item) {
	if (item == MENU_EXIT) {
		menu_destroy(money_menu)
		return PLUGIN_HANDLED
	}
	
	if (!is_user_connected(id))
		return PLUGIN_HANDLED
		
	static const item_to_money[6] = {500, 1000, 3000, 5000, 8000, 10000};
	static max_money, new_money, money_transferred;
	
	max_money =  (get_user_flags(player) & _ADMIN) ? MAX_ADMIN_MONEY : MAX_MONEY;
	new_money =  min (player_money + item_to_money[item], max_money);
	money_transferred = new_money - player_money;
	
	if (transfer[item + 1]) {
		cs_set_user_money(id, money - money_transferred, 1);
		cs_set_user_money(player, new_money, 1);
		
		static sName[32];
		get_user_name (id, sName, charsmax(sName));
		ChatColor(player, "!t[!gZM!t] !yИгрок !g%s !yперевел вам !g%d$", sName, money_transferred);
	}
	else {
		menu_display(id,money_menu);
	} 

	return PLUGIN_HANDLED;
}

////////////////// STOCK //////////////////////	
stock ChatColor(const id, const input[], any:...)
{
    new count = 1, players[32]
    static msg[191]
    vformat(msg, 190, input, 3)
    
    replace_all(msg, 190, "!g", "^4") // Green Color
    replace_all(msg, 190, "!y", "^1") // Default Color
    replace_all(msg, 190, "!t", "^3") // Team Color
    
    if (id) players[0] = id; else get_players(players, count, "ch")
    {
        for (new i = 0; i < count; i++)
        {
            if (is_user_connected(players[i]))
            {
                message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText"), _, players[i])
                write_byte(players[i]);
                write_string(msg);
                message_end();
            }
        }
    }
}