#include <amxmodx>
#include <amxmisc>
#include <fakemeta_util>
#include <hamsandwich>
#include <fun>
#include <WPMGPrintChatColor>
#include <biohazard>

native give_bazooka(id)

#define PLUGIN "Items"
#define VERSION "1.0"
#define AUTHOR "Psycrow"

#define is_entity_player(%1)	(1<=%1<=g_maxPlayers)
#define PRESENT_CLASSNAME	"next21_gift_new"
#define pev_lifes		pev_euser1

enum PresentData
{
	PR_Chance,
	PR_Color[3],
	PR_Model[64],
	PR_SubModel,
	PR_Skin,
	PR_Key,
	PR_Type 		// 0 - for human | 1 - for zombie | -1 - for all
}

new PresentList[][PresentData] = 
{
	{20, {0, 0, 255}, "models/biozm/items/w_backpack15.mdl", 3, 1, 1, 0},		// 100 Брони
	{60, {238, 44, 44}, "models/bio_models/w_hegrenade.mdl", 0, 0, 2, 0},		// 1 HE граната
	{60, {255, 0, 0}, "models/w_medkit.mdl", 7, 1, 3, 1},						// 1000 хп для зомби
	{90, {0, 205, 0}, "models/biozm/items/w_money_new2.mdl", 0, 0, 4, -1},		// Деньги
	{30, {0, 0, 255}, "models/biozm/items/w_backpack15.mdl", 12, 0, 5, 0},		// 50 брони
	{40, {0, 0, 205}, "models/bio_models/w_flashbang.mdl", 0, 0, 6, 0},			// 1 флэшка
	{30, {255, 0, 0}, "models/biozm/items/w_backpack15.mdl", 7, 1, 7, 1},		// 500 хп для зомби
	{30, {0, 255, 0}, "models/w_gaussammo.mdl", 7, 1, 8, 1},					// Скорость для зомби
	{5, {138, 43, 226}, "models/wc3_Shop/bazooka_new/w_at4ex.mdl", 0, 0, 9, 0}	// Базука
}
new PresentCount;


#define MAX_MONEY 		100000 // Максимальное кол-во денег у игрока

#if cellbits == 32
	#define OFFSET_CSMONEY 115
#else
	#define OFFSET_CSMONEY 140
#endif

new
	g_msgMoney,
	g_infoTarget,
	g_maxPlayers,
	g_menuId = -1, 
	bool: g_registration,
	g_totalGifts, 						//Кол-во загруженных итемов на карте
	g_get_round_times[33],					//Сколько раз игрок поднял итемов за раунд
	g_get_game_times[33],					//Сколько раз игрок поднял итемов за игру
	g_disconnections,					//Сколько игроков покинуло сервер
	bool: g_save_cpl,					//Изменения в расположении итемов
	bool: g_have_speed[33],					//Имеет ли игрок добавленную скорость
	Float: g_massage_rate[33],				//Ограничение оповещений о попытке собрать подарок ограниченному игроку

	Array:g_gift_id,					//Индексы итемов
	Array:g_gift_x,
	Array:g_gift_y,
	Array:g_gift_z,
	Array:g_plr_steamid,
	Array:g_plr_times

const PRIMARY_WEAPONS_BIT_SUM = (1<<CSW_SCOUT)|(1<<CSW_XM1014)|(1<<CSW_MAC10)|(1<<CSW_AUG)|(1<<CSW_UMP45)|(1<<CSW_SG550)|(1<<CSW_GALIL)|(1<<CSW_FAMAS)|(1<<CSW_AWP)|(1<<CSW_MP5NAVY)|(1<<CSW_M249)|(1<<CSW_M3)|(1<<CSW_M4A1)|(1<<CSW_TMP)|(1<<CSW_G3SG1)|(1<<CSW_SG552)|(1<<CSW_AK47)|(1<<CSW_P90)


public plugin_precache()
{
	PresentCount = sizeof(PresentList)
	for(new i = 0; i < PresentCount; i++) precache_model(PresentList[i][PR_Model])
	
	precache_sound("biohazard/items/ammopickup2.wav")
	precache_sound("biohazard/items/gunpickup2.wav")
	precache_sound("biohazard/items/medshot4.wav")	
	precache_sound("biohazard/items/quail1.wav")
	precache_sound("biohazard/items/smallmedkit1.wav")
}

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR)
	
	register_cvar("cv_gift_access","l") 		  // Флаг доступа к меню
	register_cvar("cv_gift_timerate","10.0") 	  // Сколько секунд до появление итема
	register_cvar("cv_gift_get_times_round","20")  // Сколько максимум можно собрать итемов за раундов. 0 - снимает ограничение
	register_cvar("cv_gift_get_times_game","0")   // Сколько максимум можно собрать итемов за игру (карту). 0 - снимает ограничение
	register_cvar("cv_gift_lifes","0") 		      // Сколько раз может появиться подарок в одном и том же месте (0 - неограниченно, 1 - 1 раз.)	
	register_cvar("cv_gift_speed","320.0") 		  // Значение скорости. 0.0 - убрать такой вид итема

	register_clcmd("say /item", "item_menu" )
	register_clcmd("say_team /item", "item_menu" )
	
	g_infoTarget = engfunc(EngFunc_AllocString, "info_target")
}


public plugin_cfg()
{
	new map[32]
	get_mapname(map, charsmax(map))
	formatex(map, charsmax(map),"%s.ini",map)
	
	new cfgDir[64], iDir, iFile[128]
	get_configsdir(cfgDir, charsmax(cfgDir))
	formatex(cfgDir, charsmax(cfgDir), "%s/next21_gifts_new", cfgDir)
	
	iDir = open_dir(cfgDir, iFile, charsmax(iFile))
	
	if(iDir)
	{
		while(next_file(iDir, iFile, charsmax(iFile)))
		{
			if (iFile[0] == '.')
				continue
				
			if(equal(map, iFile))
			{
				format(iFile, 128, "%s/%s", cfgDir, iFile)
				get_gifts(iFile)
				break
			}
		}
	}
	else server_print("[%s] Gifts was not loaded", PLUGIN)	
}

public client_putinserver(id)
{
	if(!g_registration) return
	
	if(get_cvar_num("cv_gift_get_times_game"))
	{
		new steamId[32], arraySteamId[32]
		get_user_authid(id, steamId, 31)
		
		for(new i = 0; i < g_disconnections; i++)
		{
			ArrayGetString(g_plr_steamid, i, arraySteamId, 31)
			if(equal(steamId, arraySteamId))
			{
				g_get_game_times[id] = ArrayGetCell(g_plr_times, i)
				return
			}
		}
		g_get_game_times[id] = 0
	}
}

public client_disconnect(id)
{
	if(!g_registration) return
	
	if(get_cvar_num("cv_gift_get_times_game"))
	{	
		new steamId[32], arraySteamId[32]
		get_user_authid(id, steamId, 31)
		
		for(new i = 0; i < g_disconnections; i++)
		{
			ArrayGetString(g_plr_steamid, i, arraySteamId, 31)			
			if(equal(steamId, arraySteamId))
			{				
				ArraySetCell(g_plr_times, i, g_get_game_times[id])
				return
			}
		}
		
		ArrayPushString(g_plr_steamid, steamId)
		ArrayPushCell(g_plr_times, g_get_game_times[id])
		g_disconnections++
	}
}

public fw_RoundStart()
{
	for(new i = 1; i <= g_maxPlayers; i++)
		g_get_round_times[i] = 0	
	
	new lifes = get_cvar_num("cv_gift_lifes")
	if(lifes)
	{
		new ent
		while((ent = fm_find_ent_by_class(ent, PRESENT_CLASSNAME)))
			set_pev(ent, pev_lifes, lifes)		
	}
}

public fw_PlayerSpawn(id)
{
	if(!is_user_alive(id))
		return

	// if(g_have_gravity[id])
	// {
		// set_user_gravity(id)
		// g_have_gravity[id] = false
	// }
	
	// if(g_have_sw[id])
	// {
		// set_user_footsteps(id, 0)
		// g_have_sw[id] = false
	// }
	
	g_have_speed[id] = false
}

public CurWeapon(id)
{
	if(g_have_speed[id])
		set_user_maxspeed(id, get_cvar_float("cv_gift_speed"))
}

public fw_TouchGift(ent, id)
{	
	if(!is_entity_player(id) || pev_valid(ent) != 2)
		return
			
	if(g_massage_rate[id] > get_gametime() || !is_user_alive(id) || !pev_valid(ent))
		return
		
	static className[32]
	pev(ent, pev_classname, className, 31)
	if(!equal(className, PRESENT_CLASSNAME))
		return
	
	new present_id = pev(ent, pev_flTimeStepSound)
	new is_zombie = is_user_zombie(id)

	if(PresentList[present_id][PR_Type] == 0 && is_zombie)
	{
		PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tТолько для людей!", PLUGIN)
		g_massage_rate[id] = get_gametime() + 3.0
		return;
	}
	if(PresentList[present_id][PR_Type] == 1 && !is_zombie)
	{
		PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tТолько для зомби!", PLUGIN)
		g_massage_rate[id] = get_gametime() + 3.0
		return;
	}
		
	new times = get_cvar_num("cv_gift_get_times_round")
	if(times && g_get_round_times[id] >= times)
	{
		PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы собрали максимум итемов за раунд!", PLUGIN)
		g_massage_rate[id] = get_gametime() + 3.0
		return
	}
	
	times = get_cvar_num("cv_gift_get_times_game")
	if(times && g_get_game_times[id] >= times)
	{
		PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы собрали максимум итемов за карту!", PLUGIN)
		g_massage_rate[id] = get_gametime() + 3.0
		return
	}
	
	if(give_gift(id, PresentList[present_id][PR_Key]) == 0)
	{
		PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы не можете подобрать этот подарок!", PLUGIN)
		g_massage_rate[id] = get_gametime() + 3.0
		return;
	}
	present_id = SelectRandomPresent()
	
	engfunc(EngFunc_SetModel, ent, PresentList[present_id][PR_Model])
	set_pev(ent, pev_skin, PresentList[present_id][PR_Skin])
	set_pev(ent, pev_body, PresentList[present_id][PR_SubModel])
	set_pev(ent, pev_flTimeStepSound, present_id)
			
	hide_gift(ent)
			
	if(get_cvar_num("cv_gift_get_times_game")) g_get_game_times[id]++
	if(get_cvar_num("cv_gift_get_times_round")) g_get_round_times[id]++
	if(get_cvar_num("cv_gift_lifes")) set_pev(ent, pev_lifes, pev(ent, pev_lifes) - 1)
}

public set_gift()
{
	if(!g_totalGifts) return
		
	new valid_gifts_count = 0
	new ent, lifes_active = get_cvar_num("cv_gift_lifes")
	while((ent = fm_find_ent_by_class(ent, PRESENT_CLASSNAME)))
	{		
		if(pev(ent, pev_solid) != SOLID_NOT || (lifes_active && !pev(ent, pev_lifes)))
			valid_gifts_count++
	}				
		
	if(valid_gifts_count == g_totalGifts) return
	
	new bool: check = false, id
	while(check == false)
	{
		id = random_num(0, g_totalGifts - 1)
		ent = ArrayGetCell(g_gift_id ,id)
		if(pev(ent, pev_solid) == SOLID_NOT && (!lifes_active || pev(ent, pev_lifes)))
		{
			set_pev(ent, pev_solid, SOLID_TRIGGER)			
			unhide_gift(ent)
			check = true
		}
	}
}

public item_menu(id)
{
	if(!is_user_access(id))
	{
		PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы не имеете доступа к этой команде!", PLUGIN) 
		return
	}
	
	new menu_name[90]
	format(menu_name, 89, "\rРасстановка итемов^n\dТекущий итем: %d", g_totalGifts + 1)

	g_menuId = menu_create(menu_name, "menu_handler")
	
	menu_additem(g_menuId, "\wУстановить итем", "1", 0)
	
	if(!g_totalGifts)
	{
		menu_additem(g_menuId, "\dУдалить предыдуший итем", "2", 0)
		menu_additem(g_menuId, "\dУдалить все итемы", "3", 0)
	}
	else
	{
		menu_additem(g_menuId, "\wУдалить предыдущий итем", "2", 0)
		menu_additem(g_menuId, "\wУдалить все итемы", "3", 0)
	}
		
	if(!g_save_cpl)
		menu_additem(g_menuId, "\dСохранить изменения", "4", 0)
	else menu_additem(g_menuId, "\wСохранить изменения", "4", 0)

	menu_setprop(g_menuId, MPROP_EXIT, MEXIT_ALL)
	menu_setprop(g_menuId, MPROP_EXITNAME, "\yВыход")
	menu_display(id, g_menuId, 0)
	
	new keys
	get_user_menu(id, g_menuId, keys)
	
	for(new i = 0; i < g_totalGifts; i++)
		unhide_gift(ArrayGetCell(g_gift_id, i))
}

public menu_handler(id, menu, item)
{
	if(item == MENU_EXIT)
	{
		new ent
		for(new i = 0; i < g_totalGifts; i++)
		{
			ent = ArrayGetCell(g_gift_id, i)
			if(pev(ent, pev_solid) == SOLID_NOT) hide_gift(ent)
		}
	
		menu_destroy(menu)
		return PLUGIN_HANDLED
	}
	
	switch(item)
	{
		case 0:
		{	
			new Float:fOrigin[3]
			fm_get_aim_origin(id, fOrigin)
			
			if(create_gift(fOrigin))
				g_save_cpl = true
				
			menu_destroy(menu)
			item_menu(id)
		}
		case 1:
		{
			if(!g_totalGifts)
			{
				PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tИтемы не найдены", PLUGIN) 
				menu_destroy(menu)
				item_menu(id)
				return PLUGIN_HANDLED
			}
			
			g_save_cpl = true
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tИтем удален", PLUGIN)
			
			
			g_totalGifts--
			engfunc(EngFunc_RemoveEntity, ArrayGetCell(g_gift_id, g_totalGifts))
			ArrayDeleteItem(g_gift_id, g_totalGifts)
			ArrayDeleteItem(g_gift_x, g_totalGifts)
			ArrayDeleteItem(g_gift_y, g_totalGifts)
			ArrayDeleteItem(g_gift_z, g_totalGifts)
				
			menu_destroy(menu)
			item_menu(id)
		}
		case 2:
		{
			if(!g_totalGifts)
			{
				PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tИтемы не найдены", PLUGIN) 
				menu_destroy(menu)
				item_menu(id)
				return PLUGIN_HANDLED
			}
			
			g_save_cpl = true
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tБыло удалено !g%d !tитемов", PLUGIN, g_totalGifts)
			
			new ent
			while((ent = fm_find_ent_by_class(ent, PRESENT_CLASSNAME)))
				engfunc(EngFunc_RemoveEntity, ent)
				
			g_totalGifts = 0
			
			ArrayClear(g_gift_id) 
			ArrayClear(g_gift_x) 
			ArrayClear(g_gift_y) 
			ArrayClear(g_gift_z) 
			
			menu_destroy(menu)
			item_menu(id)			

		}
		case 3:
		{
			if(!g_save_cpl)
			{
				menu_destroy(menu)
				item_menu(id)
				return PLUGIN_HANDLED
			}
			
			g_save_cpl = false
			
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !t%s", PLUGIN, save_gifts() ? "Сохранено" : "Сохранено")
			
			menu_destroy(menu)
			item_menu(id)
		}
	}
	return PLUGIN_HANDLED
}

bool: save_gifts()
{
	new map[32]
	get_mapname(map, charsmax(map))
	formatex(map, charsmax(map), "%s.ini", map)
	
	new cfgDir[64], iFile[128]
	get_configsdir(cfgDir, charsmax(cfgDir))
	formatex(cfgDir, charsmax(cfgDir), "%s/next21_gifts_new", cfgDir)
	formatex(iFile, charsmax(iFile), "%s/%s", cfgDir, map)
	
	if(!dir_exists(cfgDir))
		if(!mkdir(cfgDir))
			return false
	
	delete_file(iFile)
	
	if(!g_totalGifts)
		return true
	
	for(new i = 0; i < g_totalGifts; i++)
	{
		new text[128], Float:fOrigin[3], ent = ArrayGetCell(g_gift_id, i)
		pev(ent, pev_origin, fOrigin)
		format(text, charsmax(text),"^"%f^" ^"%f^" ^"%f^"",fOrigin[0], fOrigin[1], fOrigin[2])
		write_file(iFile, text, i) 
	}
	
	return true
}

get_gifts(const iFile[128])
{	
	new file = fopen(iFile, "rt")
	
	if(!file)
	{
		server_print("[%s] Gifts was not loaded", PLUGIN)
		return
	}
		
	while(file && !feof(file))
	{
		new sfLineData[512]
		fgets(file, sfLineData, charsmax(sfLineData))
			
		if(sfLineData[0] == ';')
			continue
			
		if(equal(sfLineData, ""))
			continue	
			
		new origins[3][32], Float: fOrigin[3]		
		parse(sfLineData, origins[0], 31, origins[1], 31, origins[2], 31)
		
		fOrigin[0] = str_to_float(origins[0])
		fOrigin[1] = str_to_float(origins[1])
		fOrigin[2] = str_to_float(origins[2])
		
		create_gift(fOrigin)
	}
	
	fclose(file)
	
	if(!g_totalGifts)
		server_print("[%s] Gifts was not loaded", PLUGIN)
	else if(g_totalGifts == 1)
		server_print("[%s] Loaded one gift", PLUGIN)
	else
		server_print("[%s] Loaded %d gifts", PLUGIN, g_totalGifts)
}

bool: create_gift(const Float: fOrigin[3])
{
	new ent = engfunc(EngFunc_CreateNamedEntity, g_infoTarget)
	if(!pev_valid(ent)) return false
	
	if(!g_registration)
	{	
		register_event("CurWeapon", "CurWeapon", "be","1=1")
		register_event("HLTV", "fw_RoundStart", "a", "1=0", "2=0")
		
		RegisterHamFromEntity(Ham_Touch, ent, "fw_TouchGift")
		RegisterHam(Ham_Spawn, "player", "fw_PlayerSpawn", 1)
		
		set_task(get_cvar_float("cv_gift_timerate"), "set_gift", _, _, _, "b")
		
		g_gift_id = ArrayCreate()
		g_gift_x = ArrayCreate()
		g_gift_y = ArrayCreate()
		g_gift_z = ArrayCreate()
				
		if(get_cvar_num("cv_gift_get_times_game"))
		{
			g_plr_steamid = ArrayCreate(32)
			g_plr_times = ArrayCreate(32)
		}
		
		g_maxPlayers = get_maxplayers()
		g_msgMoney = get_user_msgid("Money")

		g_registration = true
		
		fw_RoundStart()
	}
		
	ArrayPushCell(g_gift_id, ent)
		
	ArrayPushCell(g_gift_x, fOrigin[0])
	ArrayPushCell(g_gift_y, fOrigin[1])
	ArrayPushCell(g_gift_z, fOrigin[2])
	
	new present_id = SelectRandomPresent()
		
	engfunc(EngFunc_SetModel, ent, PresentList[present_id][PR_Model])
	set_pev(ent, pev_origin, fOrigin)
	set_pev(ent, pev_solid, SOLID_NOT)
	set_pev(ent, pev_movetype, MOVETYPE_FLY)
	set_pev(ent, pev_gravity, 1.0)
	set_pev(ent, pev_classname, PRESENT_CLASSNAME)
	set_pev(ent, pev_skin, PresentList[present_id][PR_Skin])
	set_pev(ent, pev_body, PresentList[present_id][PR_SubModel])
	set_pev(ent, pev_flTimeStepSound, present_id)
	engfunc(EngFunc_SetSize, ent, Float:{-15.0, -15.0, 0.0}, Float:{15.0, 15.0, 30.0})
				
	hide_gift(ent)
		
	g_totalGifts++
	
	return true
}

hide_gift(ent)
{
	set_pev(ent, pev_solid, SOLID_NOT)
	for(new i = 1; i <= g_maxPlayers; i++)
	{
		new mid, keys
		get_user_menu(i, mid, keys)
		if(mid == g_menuId)
		{
			fm_set_rendering(ent,  kRenderFxGlowShell, 0, 0, 0, kRenderTransAlpha, 150)
			return
		}
	}
	fm_set_rendering(ent,  kRenderFxGlowShell, 0, 0, 0, kRenderTransAlpha, 0)
}

unhide_gift(ent)
{
	if(pev(ent, pev_solid) == SOLID_NOT)
		fm_set_rendering(ent, kRenderFxGlowShell, 0, 0, 0, kRenderTransAlpha, 150)
	else
	{
		new present_id = pev(ent, pev_flTimeStepSound)
		fm_set_rendering(ent, kRenderFxGlowShell, PresentList[present_id][PR_Color][0], PresentList[present_id][PR_Color][1], PresentList[present_id][PR_Color][2], kRenderNormal, 15)
	}
}

give_gift(id, key)
{
	switch(key)
	{
		case 1:
		{
			fm_set_user_armor(id, pev(id, pev_armorvalue) + 100)
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g100 брони", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/ammopickup2.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		case 2:
		{
			if(!user_has_weapon(id, CSW_HEGRENADE))
			{
				fm_give_item(id, "weapon_hegrenade")
				cs_set_user_bpammo(id, CSW_HEGRENADE, 1)					
			} 
			else cs_set_user_bpammo(id, CSW_HEGRENADE, cs_get_user_bpammo(id, CSW_HEGRENADE) + 1)
			
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g1 HE !tгранаты", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/gunpickup2.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		case 3:
		{
			fm_set_user_health(id, pev(id, pev_health) + 1000)
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g1000 hp", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/medshot4.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		case 4:
		{
			new reward = random_num(1000, 2500)
			new curr_money = get_pdata_int(id, OFFSET_CSMONEY)
			if(curr_money + reward > MAX_MONEY)
				reward = MAX_MONEY - curr_money
				
			if(reward)
			{
				set_pdata_int(id, OFFSET_CSMONEY, curr_money + reward)
			
				message_begin(MSG_ONE, g_msgMoney, _, id)
				write_long(curr_money + reward)
				write_byte(1)
				message_end()
			
				PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g%d $", PLUGIN, reward) 
				emit_sound(id, CHAN_AUTO, "biohazard/items/quail1.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
			}
			else return 0;
		}
		case 5:
		{
			fm_set_user_armor(id, pev(id, pev_armorvalue) + 50)
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g50 брони", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/ammopickup2.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		
		case 6:
		{
			if(!user_has_weapon(id, CSW_FLASHBANG))
			{
				fm_give_item(id, "weapon_flashbang")
				cs_set_user_bpammo(id, CSW_FLASHBANG, 1)					
			} 
			else cs_set_user_bpammo(id, CSW_FLASHBANG, cs_get_user_bpammo(id, CSW_FLASHBANG) + 1)
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g1 фрост !tгранату", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/gunpickup2.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		case 7:
		{
			fm_set_user_health(id, pev(id, pev_health) + 500)
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !g500 hp", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/smallmedkit1.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		case 8:
		{	
			new Float: speed = get_cvar_float("cv_gift_speed")
			if(!g_have_speed[id] && get_user_maxspeed(id) < speed  && speed)
			{
				g_have_speed[id] = true
				set_user_maxspeed(id, speed)			
				PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !gскорость", PLUGIN)
				emit_sound(id, CHAN_AUTO, "biohazard/items/medshot4.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
			}
			else return 0;
		}
		case 9:
		{
			give_bazooka(id)
			PrintChatColor(id, PRINT_COLOR_PLAYERTEAM, "!g[%s] !tВы получаете !gБазуку", PLUGIN)
			emit_sound(id, CHAN_AUTO, "biohazard/items/gunpickup2.wav", 1.0, ATTN_NORM, 0, PITCH_NORM)
		}
		default:
		{
			log_amx("Key %d not found!", key);
		}
	}
	return 1;
}

stock SelectRandomPresent()
{
	new s;
	for(new i = 0; i < PresentCount; i++) s += PresentList[i][PR_Chance]
	new r = random_num(1, s);
	new t = PresentList[0][PR_Chance], p = 0;
	while(r > t) { p++; t +=  PresentList[p][PR_Chance]; }
	return p;
}

bool:is_user_access(id)
{		
	new flag_access[24]
	get_cvar_string("cv_gift_access", flag_access, charsmax(flag_access))
	return ( ( get_user_flags ( id ) & read_flags ( flag_access ) ) > 0 )
}


stock DropPrimaryWeapons ( id )
{
	static sWeapons[32], iNum, iWeaponId, i
	get_user_weapons ( id, sWeapons, iNum )

	for ( i = 0; i < iNum; i++ )
	{
		iWeaponId = sWeapons[i]

		if ( ( (1<<iWeaponId) & PRIMARY_WEAPONS_BIT_SUM ) )
		{
			static sWeaponName[32]
			get_weaponname ( iWeaponId, sWeaponName, charsmax ( sWeaponName ) )
			engclient_cmd ( id, "drop", sWeaponName )
		}
	}
}