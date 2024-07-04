#include <amxmodx>
#include <biohazard>

new mMain, mHumanShop, mGrenade, mZombiShop, mVip, mMusic, mPlayer

public plugin_init()
{
	register_plugin("Menu","1.1a","legenda");
	register_clcmd("chooseteam", "go_menu");
	register_clcmd("menu", "go_menu");
	register_clcmd("nightvision", "buy_menu")
}

public go_menu(id)
{
	menu_display(id, mMain);
	return PLUGIN_HANDLED_MAIN;
}

public plugin_cfg()
{
///создаем основное меню
	mMain = menu_create("\yМеню Zombie Biozm","main_menu");

//первая страница основное меню
	menu_additem( mMain, "\rВыбрать класс зомби", "say /class");
	menu_additem( mMain, "\yКупить випку", "say /vip");
	menu_additem( mMain, "\yМагазин людей");
	menu_additem( mMain, "\rМагазин зомби");
	menu_additem( mMain, "\yМеню Админа/Випа \d[ADM/VIP]");
	menu_additem( mMain, "\yВключить меню выбора оружия", "say /guns");
	menu_additem( mMain, "\rМеню Музыки! \y=)");	
	
//вторая страница основное меню
	menu_additem( mMain, "\yAmxmodmenu \d[ADM]", "amxmodmenu");
	menu_additem( mMain, "\yЗаткнуть игрока для себя", "say /mute");
	menu_additem( mMain, "\yПеревести деньги", "say /money");
	menu_additem( mMain, "\yНоминировать карту", "say maps");
	menu_additem( mMain, "\yГолосовать за смену карты", "say /rtv");
	menu_additem( mMain, "\yВремя до смены карты", "say timeleft");	
	menu_additem( mMain, "\yМеню настроек игрока");
	
	menu_setprop( mMain, MPROP_NEXTNAME, "Дальше");
	menu_setprop( mMain, MPROP_BACKNAME, "Назад");
	menu_setprop( mMain, MPROP_EXITNAME, "Выход");
	

//////создаем меню магазин людей
	mHumanShop = menu_create("\yМагазин для людей","HumanShop_menu");
	menu_additem( mHumanShop, "\yОружие", "say /shopmenu")
	menu_additem( mHumanShop, "\yГранаты" )
	menu_additem( mHumanShop, "\yБроня \r(2500$)", "say /antiinfect")
	menu_additem( mHumanShop, "\yРаспрыжка ( на всю карту ) \r(3500$)", "say /bhop")
	menu_additem( mHumanShop, "\yДвойной прыжок ( на 1 раунд! )\r(4000$)", "say /jump")
	menu_additem( mHumanShop, "\yНеуязвимость! ( 10 сек. ) \r(3000$)", "say /inv")	
	menu_additem( mHumanShop, "\yЗащитная Аура ( 20 сек. ) \r(3500$)", "say /sf")
	menu_additem( mHumanShop, "\yВозродиться!", "say /respawn")
	
	menu_setprop( mHumanShop, MPROP_EXITNAME, "Выход");

/////////создаем меню гранат
	mGrenade = menu_create("\yГранаты","grenade_menu");
	menu_additem( mGrenade, "\yКупить напалм гранату \r(500$)", "say /napalm")
	menu_additem( mGrenade, "\yКупить фрост гранату \r(1000$)", "say /fn")
	menu_additem( mGrenade, "\yКупить гранату фонарик \r(300$)", "say /light")
	menu_setprop( mGrenade, MPROP_EXITNAME, "Выход");

//////создаем меню магазин зомби
	mZombiShop = menu_create("\yМагазин для зомби","ZombiShop_menu");
	menu_additem( mZombiShop, "\yАнтидот \r(5000$)", "say /buy_antidote")
	menu_additem( mZombiShop, "\yВосстановить Хп \r(2500$)", "say /buy_hp")
	menu_additem( mZombiShop, "\yРаспрыжка ( на всю карту ) \r(4000$)", "say /bhop")
	menu_additem( mZombiShop, "\yДвойной прыжок ( на 1 раунд! )\r(4000$)", "say /jump")
	menu_additem( mZombiShop, "\yЯрость! ( 15 сек. )\r(3000$)", "say /rage")
	menu_additem( mZombiShop, "\yЗрение зомби \r[Вкл/Выкл]", "say /night")	
	menu_additem( mZombiShop, "\yВозродиться!", "say /respawn")
	
	menu_setprop( mZombiShop, MPROP_EXITNAME, "Выход");

//////создаем меню Админа/випа	
	mVip = menu_create("\yМеню Админа/Випа","Vip_menu");
	menu_additem( mVip, "\yAmxmodmenu \d[ADM]", "amxmodmenu");
	menu_additem( mVip, "\yОффлайн бан \d[ADM]", "fb_offban");
	menu_additem( mVip, "\yРазбанить ( свои баны ) \d[ADM]", "fb_unban");
	menu_additem( mVip, "\yЗаткнуть игрока \d[ADM]", "amx_gagmenu");
	menu_additem( mVip, "\yОдеть шапку", "say /hats");
	menu_additem( mVip, "\yВзять нож", "say /knife");
	menu_additem( mVip, "\yКупить базуку \r(4500$)", "say /baz");
	menu_setprop( mVip, MPROP_EXITNAME, "Выход");
	
	
//// меню настроек игрока
	mPlayer = menu_create("\yМеню настроек","player_menu");
	menu_additem( mPlayer, "\yОбнулить счет", "say /rs")
	menu_additem( mPlayer, "\yВкл. музыку в начале раунда", "say /on")
	menu_additem( mPlayer, "\yВыкл. музыку в начале раунда", "say /off")
	menu_additem( mPlayer, "\yВключить русский чат", "say /rus")
	menu_additem( mPlayer, "\yВключить английский чат", "say /eng")
	menu_additem( mPlayer, "\yПомощь по игре", "say /help")
	menu_setprop( mPlayer, MPROP_EXITNAME, "Выход");
	
	
///// Меню музыки
	mMusic = menu_create("\yМеню Музыки","Music_menu");
	menu_additem( mMusic, "\yNervo – Hold On", "mp3 play sound/zmm/music/1.mp3");	
	menu_additem( mMusic, "\yOutasight – Now Or Never", "mp3 play sound/zmm/music/2.mp3");
	menu_additem( mMusic, "\yAggro Santos - Candy", "mp3 play sound/zmm/music/3.mp3");	
	menu_additem( mMusic, "\yMike Candys – Sunshine", "mp3 play sound/zmm/music/4.mp3");	
	menu_additem( mMusic, "\ySimple Plan – You Suck At Love", "mp3 play sound/zmm/music/5.mp3");
	menu_additem( mMusic, "\yBeautiful Lies – Total Science", "mp3 play sound/zmm/music/6.mp3");
	menu_additem( mMusic, "\yApocalyptica – Path vol.2", "mp3 play sound/zmm/music/7.mp3");
	menu_additem( mMusic, "\yThousand Foot Krutch – Take It Out On Me", "mp3 play sound/zmm/music/8.mp3");
	menu_additem( mMusic, "\yRise Against – Under The Knife", "mp3 play sound/zmm/music/9.mp3");
	menu_additem( mMusic, "\yHollywood Undead – Undead", "mp3 play sound/zmm/music/10.mp3");	
	menu_additem( mMusic, "\yHollywood Undead – Hear Me Now", "mp3 play sound/zmm/music/11.mp3");
	menu_additem( mMusic, "\yStory Of The Year – The Antidote", "mp3 play sound/zmm/music/12.mp3");
	menu_additem( mMusic, "\yРазбуди Соседей Ночью – №2", "mp3 play sound/zmm/music/13.mp3");
	menu_additem( mMusic, "\yThe Wanted – Chasing The Sun", "mp3 play sound/zmm/music/14.mp3");
	menu_additem( mMusic, "\yCalvin Harris – Under Control", "mp3 play sound/zmm/music/15.mp3");
	menu_additem( mMusic, "\yNicelback – How You Remind Me", "mp3 play sound/zmm/music/16.mp3");
	menu_additem( mMusic, "\yFor The Taking – Time Is Running Out", "mp3 play sound/zmm/music/17.mp3");
	menu_additem( mMusic, "\yLinkin Park - New Divide", "mp3 play sound/zmm/music/18.mp3");
	menu_additem( mMusic, "\yLovex – Ordinary Day", "mp3 play sound/zmm/music/19.mp3");
	menu_additem( mMusic, "\yLovex – Watch Out", "mp3 play sound/zmm/music/20.mp3");
	menu_additem( mMusic, "\yTony Igy – ASTRONOMIA", "mp3 play sound/zmm/music/21.mp3");
	menu_additem( mMusic, "\yThe offspring – You're Gonna Go Far", "mp3 play sound/zmm/music/22.mp3");
	menu_additem( mMusic, "\yFeint – Snake Eyes", "mp3 play sound/zmm/music/23.mp3");
	menu_additem( mMusic, "\yHollywood Undead – Hear Me Now", "mp3 play sound/zmm/music/24.mp3");
	menu_additem( mMusic, "\yInna – Sun is Up", "mp3 play sound/zmm/music/25.mp3");
	menu_additem( mMusic, "\ySamantha Jade – Firestarter", "mp3 play sound/zmm/music/26.mp3");
	menu_additem( mMusic, "\yBen Gold – All Or Nothing ", "mp3 play sound/zmm/music/27.mp3");
	menu_additem( mMusic, "\yStephan F – Party Everyday", "mp3 play sound/zmm/music/28.mp3");
	menu_additem( mMusic, "\yKadebostany – Castle In The Snow", "mp3 play sound/zmm/music/29.mp3");
	
	menu_setprop( mMusic, MPROP_NEXTNAME, "Дальше");
	menu_setprop( mMusic, MPROP_BACKNAME, "Назад");
	menu_setprop( mMusic, MPROP_EXITNAME, "Выход");
}


public buy_menu(id)
{
if(is_user_zombie(id))
		menu_display(id, mZombiShop)
	else
		menu_display(id, mHumanShop)
return PLUGIN_HANDLED
}


///обработчик основное меню
public main_menu(id, menu, item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[20], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		case 2: menu_display(id, mHumanShop); //показываем меню магазин людей
		case 3: menu_display(id, mZombiShop); //показываем меню магазин зомби
		case 4: menu_display(id, mVip); //показываем меню Vip
		case 6: menu_display(id, mMusic); //показываем меню Музыки
		case 13: menu_display(id, mPlayer); //показываем меню настроек
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}
//////обработчик магазин людей
public HumanShop_menu(id,menu,item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[20], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		case 1: menu_display(id, mGrenade); //показываем меню гранат
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}

/////////обработчик меню гранат
public grenade_menu(id,menu,item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[20], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}

//////обработчик магазин зомби
public ZombiShop_menu(id,menu,item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[20], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}

//////обработчик Меню Админа/Випа
public Vip_menu(id,menu,item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[20], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}


//////обработчик Меню настроек игрока
public player_menu(id,menu,item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[32], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}


//////обработчик Меню музыки
public Music_menu(id,menu,item)
{
	if(item == MENU_EXIT)
		return PLUGIN_HANDLED;

	static _access, item_data[32], callback;
	menu_item_getinfo(menu, item, _access, item_data, charsmax(item_data), _, _, callback);

	switch (item)
	{
		default: client_cmd(id, "%s",item_data);
	}

	return PLUGIN_HANDLED;
}