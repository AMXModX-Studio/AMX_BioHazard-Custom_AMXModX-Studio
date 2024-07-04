#include <amxmodx>
#include <amxmisc>
#include <cstrike>
#include <hamsandwich>
#include <fakemeta>
#include <biohazard>

native item_salamnder_count()
native item_plasma_count()

#define SALAMANDER_ITEM_ON
#define PLASMA_ITEM_ON
// #pragma semicolon 1

#define PLUGIN "CSSB [WC3] Shopmenu3"
#define VERSION "1.3"
#define AUTHOR "CSSB"

#define DISC_FLAG ADMIN_CHAT
#define DISC_SIZE 20 //%

new Array:arrStringNamesItems; // Название предметов
new Array:arrIntItemCost; // Стоимость предмета
new Array:arrIntItemOnOff; // Включить/выключить предмет
new Array:arrIntItemOnOffCvars; // Включить/выключить предмет Cvars
new Array:arrIntItemMessageBuy; // Вывод сообщения о покупке предмета

new iExtraItemCounter; // Счетчик предметов

// Временные переменные для сопоставления с текущими
new Array:arrStringItemRealNameAux,
Array:arrStringItemNameAux,
Array:arrIntCostAux,
Array:arrIntItemNewFlagAux;

// Ключи меню
//const KEYSMENU = MENU_KEY_1|MENU_KEY_2|MENU_KEY_3|MENU_KEY_4|MENU_KEY_5|MENU_KEY_6|MENU_KEY_7|MENU_KEY_8|MENU_KEY_9|MENU_KEY_0;

// Хендлы для форвародов
new hExtraItemSelected,hDummyResult;

new bool:bIsAlivePlayer[33]; // Когда игрок мертв

//static iPosMenuBase = 0; 
//new szMenuData[512];
new g_msg_say_text, g_maxplayers

//=============================================================================
//=============================================================================
//=============================================================================

//--------------------Встроенные функции--------------------BEGIN
public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR);

	//Команды
	register_clcmd( "say shopmenu","cssbCommandShopmenu3", -1 );
	register_clcmd( "say /shopmenu","cssbCommandShopmenu3", -1 );
	register_clcmd( "shopmenu", "cssbCommandShopmenu3", -1 ); 

	//Словарик
	register_dictionary( "cssbWC3Shopmenu.txt");

	//HAM Форварды
	RegisterHam(Ham_Spawn, "player", "fwPlayerSpawnPost", 1);
	RegisterHam(Ham_Killed, "player", "fwPlayerKilled");

	//FM Форварды
	register_forward(FM_ClientDisconnect, "fwClientDisconnect");

	hExtraItemSelected = CreateMultiForward("wc3_extra_item_selected", ET_CONTINUE, FP_CELL, FP_CELL); 

	//Название главного меню
	//iPosMenuBase += formatex(szMenuData[iPosMenuBase], charsmax(szMenuData)-iPosMenuBase, "\y%L^n^n", LANG_PLAYER, "WC3_SHOPMENU3_NAME");
	//new idMenu = register_menuid(szMenuData);
	//register_menucmd(idMenu, KEYSMENU, "cssbMenuItems")

	g_msg_say_text = get_user_msgid("SayText")
	g_maxplayers = get_maxplayers()
}

public plugin_precache()
{
	//Создание массивов
	arrStringNamesItems = ArrayCreate(64, 1)
	arrIntItemCost = ArrayCreate(1, 1)
	arrStringItemRealNameAux = ArrayCreate(32, 1)
	arrStringItemNameAux= ArrayCreate(32, 1)
	arrIntCostAux = ArrayCreate(1, 1)
	arrIntItemNewFlagAux = ArrayCreate(1, 1)
	arrIntItemOnOff = ArrayCreate(1, 1)
	arrIntItemMessageBuy = ArrayCreate(1, 1)
	arrIntItemOnOffCvars = ArrayCreate(1, 1)
}
public plugin_natives()
{
	//Регистрация нового предмета
	register_native("wc3_register_extra_item", "native_register_extra_item", 1);
	register_native("wc3_buy_extra_item", "native_buy_extra_item", 1); 
}
//--------------------Встроенные функции--------------------END
//--------------------Команды плагина--------------------BEGIN
//Команда открытия меню "say /shopmenu3"

public cssbCommandShopmenu3(idUser)
{
	cssbShowMenuShopmenu3(idUser);
}

//--------------------Команды плагина--------------------END
//--------------------Функции для меню--------------------BEGIN
// Отображение меню с предметами
cssbShowMenuShopmenu3(idUser)
{
	// Мертвые и наблюдатели не могут открыть меню
	if(!is_user_alive(idUser))
	{
		cssbColoredPrint(idUser, "^x01%L^x03%L^x01%L ^x04%L", LANG_PLAYER, "WC3SHM_BRACKET_LEFT", LANG_PLAYER, "WC3SHM_MODCLIENT", LANG_PLAYER, "WC3SHM_BRACKET_RIGHT", LANG_PLAYER, "WC3SHM_ISALIVEPLAYER")
		return
	}

	if(is_user_zombie(idUser))
	{
		cssbColoredPrint(idUser, "^x01[^x03Shop^x01] ^x04Вы зомби!")
		return
	}

	new szBuffer[64], disc, menu;
	static temp[128], szDisc[16];
	
	if(get_user_flags(idUser) & DISC_FLAG)
	{
		disc = true;
		formatex(szDisc, charsmax(szDisc), "%d%", DISC_SIZE)
	}
	else
	{
		disc = false;
		formatex(szDisc, charsmax(szDisc), "%L", LANG_PLAYER, "WC3_SHOPMENU_NO")
	}
	
	formatex(temp, charsmax(temp), "\y%L^n^n", LANG_PLAYER, "WC3_SHOPMENU3_NAME", szDisc);
	menu = menu_create(temp, "cssbMenuItems")
	
	formatex(szDisc, charsmax(szDisc), "%L", LANG_PLAYER, "WC3_MENU_BACK")
	menu_setprop(menu, MPROP_BACKNAME, szDisc)
	
	formatex(szDisc, charsmax(szDisc), "%L", LANG_PLAYER, "WC3_MENU_NEXT")
	menu_setprop(menu, MPROP_NEXTNAME, szDisc)
	
	formatex(szDisc, charsmax(szDisc), "%L", LANG_PLAYER, "WC3_MENU_EXIT")
	menu_setprop(menu, MPROP_EXITNAME, szDisc)
	
	menu_setprop(menu, MPROP_NUMBER_COLOR, "\w")
	
	// Список предметов
	for(new item = 0; item < iExtraItemCounter; item++)
	{
		//if(ArrayGetCell(arrIntItemOnOff, item) == 0)
			//continue
		
		ArrayGetString(arrStringNamesItems, item, szBuffer, charsmax(szBuffer));
		new bal, iItemPrice = ArrayGetCell(arrIntItemCost, item)
		if(disc)
		{
			iItemPrice = (iItemPrice/100)*(100-DISC_SIZE)
			if(iItemPrice > 100) bal = iItemPrice % 100
			iItemPrice = iItemPrice - bal + 100
		}
		
		formatex(szDisc, charsmax(szDisc), "%d", item+1)
		formatex(temp, charsmax(temp), "\r%s \y%d$", szBuffer, iItemPrice)		
		
		
		#if defined SALAMANDER_ITEM_ON
		if (equal(szBuffer,"Огнемет"))
			formatex(temp, charsmax(temp), "\r%s \y%d$ [%d/\r%d \y Online]", szBuffer, iItemPrice, item_salamnder_count(),get_cvar_num("wc3_max_salamandra_item"))
		#endif
		
		#if defined PLASMA_ITEM_ON
		if (equal(szBuffer,"Плазма"))
			formatex(temp, charsmax(temp), "\r%s \y%d$ [%d/\r%d \y Online]", szBuffer, iItemPrice, item_plasma_count(), get_cvar_num("wc3_max_plasma_item"))
		#endif
		
		
		menu_additem(menu, temp, szDisc)
		//else pos += formatex(szMenuData[pos], charsmax(szMenuData)-pos, "\w%d. \r%s \y%d %L \w(\r*\w)^n",item+1,szBuffer, iItemPrice, LANG_PLAYER, "WC3_SHOPMENU_DOLLAR")
	//Пункты меню (назад - следующий - выход)
	}
	
	menu_display(idUser, menu, 0)
}
// Меню с предметами
public cssbMenuItems(id,menu, item)
{
	//client_print(idUser,print_chat,"idItemKey: %d | arr: %d",idItemKey,ArraySize(arrStringNamesItems));

	// Меню будет закрыто
	if (item == MENU_EXIT)
	{
		// Уничтожение меню
		menu_destroy(menu)  
		return PLUGIN_HANDLED
	}

	// Мертвые не могут закупаться
	if(!is_user_alive(id))
	{
		cssbColoredPrint(id, "^x01%L^x03%L^x01%L ^x04%L",LANG_PLAYER,"WC3SHM_BRACKET_LEFT",LANG_PLAYER,"WC3SHM_MODCLIENT",LANG_PLAYER,"WC3SHM_BRACKET_RIGHT",LANG_PLAYER,"WC3SHM_ISALIVEPLAYER")
		return PLUGIN_HANDLED;
	}

	if(is_user_zombie(id))
	{
		cssbColoredPrint(id, "^x01[^x03SM^x01] ^x04Вы зомби!")
		return PLUGIN_HANDLED;
	}
	
	new s_Data[6], s_Name[64], i_Access, i_Callback
	menu_item_getinfo(menu, item, i_Access, s_Data, charsmax(s_Data), s_Name, charsmax(s_Name), i_Callback)
	new i_Key = str_to_num(s_Data)
	
	native_buy_extra_item(id, i_Key-1)
	
	menu_destroy(menu) // закомментировать чтоб меню не закрывалось после покупки
	
	return PLUGIN_HANDLED
}

//--------------------Функции для меню--------------------END
//--------------------Forwards--------------------BEGIN
// Игрок снова появляется в игре (респаунится)
public fwPlayerSpawnPost(idUser)
{
	// Игрок ожил
	bIsAlivePlayer[idUser] = true;
}
// Игрок был убит
public fwPlayerKilled(idVictim, idAttacker, shouldgib)
{
	// Игрока убили
	bIsAlivePlayer[idVictim] = false;

}
// Игрок выходит из игры
public fwClientDisconnect(idUser)
{
	bIsAlivePlayer[idUser] = false;

}
//--------------------Forwards--------------------END
//--------------------Natives--------------------BEGIN
// Native: wc3_buy_extra_item
// Покупка предмета
public native_buy_extra_item(idUser, idItem)
{
	//Включен ли предмет
	if(ArrayGetCell(arrIntItemOnOff, idItem) == 0)
	{
		cssbColoredPrint(idUser, "^x01%L^x03%L^x01%L ^x04%L",LANG_PLAYER,"WC3SHM_BRACKET_LEFT",LANG_PLAYER,"WC3SHM_MODCLIENT",LANG_PLAYER,"WC3SHM_BRACKET_RIGHT",LANG_PLAYER,"WC3SHM_BLOCK_ITEM_MAP")
		cssbShowMenuShopmenu3(idUser)
		return
	}
	new iUserMoney = cs_get_user_money(idUser);
	new bal, iItemPrice = ArrayGetCell(arrIntItemCost, idItem)
	if(get_user_flags(idUser) & DISC_FLAG)
	{
		iItemPrice = floatround(iItemPrice*0.8)
		if(iItemPrice > 100)
		bal = iItemPrice % 100
		iItemPrice = iItemPrice - bal + 100
	}
	//Хватает ли денег на покупку предмета
	if (iUserMoney < iItemPrice)
	{
		cssbColoredPrint(idUser, "^x01%L^x03%L^x01%L ^x04%L",LANG_PLAYER,"WC3SHM_BRACKET_LEFT",LANG_PLAYER,"WC3SHM_MODCLIENT",LANG_PLAYER,"WC3SHM_BRACKET_RIGHT",LANG_PLAYER,"WC3SHM_NOT_ENOUGH_MONEY")
		return
	}
	//Вывод сообщения о покупке
	new iItemMessageBuyAux;
	iItemMessageBuyAux = ArrayGetCell(arrIntItemMessageBuy, idItem);
	
	new szNameItemAux[64]; ArrayGetString(arrStringNamesItems, idItem, szNameItemAux, charsmax(szNameItemAux));
	
	#if defined SALAMANDER_ITEM_ON
	if(equal(szNameItemAux,"Огнемет"))
	{
		if (item_salamnder_count() >= get_cvar_num("wc3_max_salamandra_item"))
		{
			print_col_chat(idUser, "^1[^3Shop^1] ^1Лимит огнёмета -	^3[%d]^1!", get_cvar_num("wc3_max_salamandra_item"));
			return;
		}		
	}
	#endif
	
	#if defined PLASMA_ITEM_ON
	if(equal(szNameItemAux,"Плазма"))
	{
		if (item_plasma_count() >= get_cvar_num("wc3_max_plasma_item"))
		{
			print_col_chat(idUser, "^1[^3Shop^1] ^1Лимит плазмы -	^3[%d]^1!", get_cvar_num("wc3_max_plasma_item"));
			return;
		}		
	}
	#endif
	
	if(iItemMessageBuyAux != 0)
	{
		cssbColoredPrint(idUser, "^x01%L^x03%L^x01%L ^x04%L ^x03^"%s^" ^x04%L ^x03%d%L ^x04!",
		LANG_PLAYER,"WC3SHM_BRACKET_LEFT",LANG_PLAYER,"WC3SHM_MODCLIENT",LANG_PLAYER,"WC3SHM_BRACKET_RIGHT",
		LANG_PLAYER,"WC3SHM_HAS_BOUGHT_ITEM",szNameItemAux,LANG_PLAYER,"WC3SHM_FOR",iItemPrice,LANG_PLAYER,"WC3SHM_DOLLAR")
	}
	
	cs_set_user_money(idUser,iUserMoney - iItemPrice)
	// Форвард для выбора предмета
	ExecuteForward(hExtraItemSelected, hDummyResult, idUser, idItem);

}
// Native: wc3_register_extra_item
public native_register_extra_item(const szItemName[], iItemCost,iItemOnOff,iItemMessageBuy)
{
	param_convert(1) // Перевод строки в нужный формат передачи
	ArrayPushString(arrStringNamesItems, szItemName) // Добавление в массив предмета
	ArrayPushCell(arrIntItemCost, iItemCost)
	ArrayPushCell(arrIntItemOnOff, get_pcvar_num(iItemOnOff)) //Значения
	ArrayPushCell(arrIntItemOnOffCvars, iItemOnOff) //Сама переменная
	ArrayPushCell(arrIntItemMessageBuy, iItemMessageBuy) 
	ArrayPushCell(arrIntItemNewFlagAux, 1) // Установка временного ключа для предмете

	new i, buffer[64], size = ArraySize(arrStringItemRealNameAux);
	for(i = 0; i < size; i++)
	{
		ArrayGetString(arrStringItemRealNameAux, i, buffer, charsmax(buffer));
		if(!equal(szItemName, buffer)) continue
		// Удаление временного ключа для предмете
		ArraySetCell(arrIntItemNewFlagAux, iExtraItemCounter, 0);
		// Замена названий
		ArrayGetString(arrStringItemNameAux, i, buffer, charsmax(buffer));
		ArraySetString(arrStringNamesItems, iExtraItemCounter, buffer);
		// Замена цен
		buffer[0] = ArrayGetCell(arrIntCostAux, i);
		ArraySetCell(arrIntItemCost, iExtraItemCounter, buffer[0]);
	}
	// Прибавление нового предмета
	iExtraItemCounter++
	// Возврат если предмет не зарегистрирован
	return iExtraItemCounter-1
}
//--------------------Natives--------------------END------------------------------------------

public fSetCvarsNew()
{
	new iLengthStringNameItem = ArraySize(arrIntItemCost)
	new iItemOnOffValueAux
	for(new i = 0; i < iLengthStringNameItem; i++)
	{
		iItemOnOffValueAux = get_pcvar_num(ArrayGetCell(arrIntItemOnOffCvars, i))
		ArraySetCell(arrIntItemOnOff,i,iItemOnOffValueAux);
	} 
}

stock print_col_chat(const id, const input[], any:...) 
{ 
    new count = 1, players[32]; 
    static msg[191]; 
    vformat(msg, 190, input, 3); 
    replace_all(msg, 190, "!g", "^4"); 
    replace_all(msg, 190, "!y", "^1");  
    replace_all(msg, 190, "!team", "^3"); 
    if (id) players[0] = id; else get_players(players, count, "ch"); 
    { 
        for ( new i = 0; i < count; i++ ) 
        { 
            if ( is_user_connected(players[i]) ) 
            { 
                message_begin(MSG_ONE_UNRELIABLE, get_user_msgid("SayText") , _, players[i]); 
                write_byte(players[i]); 
                write_string(msg); 
                message_end(); 
            } 
        } 
    } 
}  

stock cssbColoredPrint(id, message[], any:...)
{
	new buffer[512]; vformat(buffer, 511, message, 3)

	if(id)
	{
		if(is_user_connected(id) && !is_user_bot(id))
		{
			message_begin(MSG_ONE, g_msg_say_text, _, id)
			write_byte(id)
			write_string(buffer)
			message_end()
		}
	}
	else
	{
		for(new player = 1; player <= g_maxplayers; player++)
		{
			if(is_user_connected(player) && !is_user_bot(player))
			{
				message_begin(MSG_ONE, g_msg_say_text, _, player)
				write_byte(player)
				write_string(buffer)
				message_end()
			}
		}
	}
}
/* AMXX-Studio Notes - DO NOT MODIFY BELOW HERE
*{\\ rtf1\\ ansi\\ deff0{\\ fonttbl{\\ f0\\ fnil Tahoma;}}\n\\ viewkind4\\ uc1\\ pard\\ lang1049\\ f0\\ fs16 \n\\ par }
*/
