#include <amxmodx>
#include <amxmisc>
#include <fakemeta>

new g_Sound[33];
new g_maxplayers;

new const CUSTOMIZATION_FILE[] = "sounds.ini"

new Array:sound_round, Array:sound_round_ismp3;

public plugin_init() 
{
	register_plugin( "Starting sounds", "2.0.0", "kiryxapro" )
	register_event( "HLTV", "RounD_Start", "a", "1=0", "2=0" )
	
	register_clcmd( "say /on", "MusicOn" )
	register_clcmd( "say /off", "MusicOff" )
	
	g_maxplayers = get_maxplayers();
}

public plugin_precache()
{
	sound_round = ArrayCreate(64, 1)
	sound_round_ismp3 = ArrayCreate(1, 1)
	
	load_sound_file()
	
	new i, buffer[100]
	
	for (i = 0; i < ArraySize(sound_round); i++)
	{
		ArrayGetString(sound_round, i, buffer, charsmax(buffer))
		if (ArrayGetCell(sound_round_ismp3, i))
		{
			format(buffer, charsmax(buffer), "sound/%s", buffer)
			engfunc(EngFunc_PrecacheGeneric, buffer)
		}
		else
		{
			engfunc(EngFunc_PrecacheSound, buffer)
		}
	}
}

load_sound_file()
{
	new path[64]
	get_configsdir(path, charsmax(path))
	format(path, charsmax(path), "%s/%s", path, CUSTOMIZATION_FILE)
	
	if (!file_exists(path))
	{
		new error[100]
		formatex(error, charsmax(error), "Cannot load sound file %s!", path)
		set_fail_state(error)
		return;
	}
	
	new linedata[1024]
	
	new file = fopen(path, "rt")
	
	if (file) {
		while (file && !feof(file)) {
			fgets(file, linedata, charsmax(linedata))
			trim(linedata);
			remove_quotes(linedata);
			
			if (linedata[0] && linedata[0] != ';') {
				ArrayPushString(sound_round, linedata)
				ArrayPushCell(sound_round_ismp3, equal(linedata[strlen(linedata)-4], ".mp3") ? 1 : 0)
			}
		}
		
		fclose(file);
	}
}

public client_connect(id)
{
	g_Sound[id] = true;
}

public MusicOn(id)
{
	ChatColor(id, "!gМузыка !tвключена")
	g_Sound[id] = true;
}
	
public MusicOff(id)
{
	ChatColor(id, "!gМузыка !tотключена")
	client_cmd(id, "mp3 stop; stopsound")
	g_Sound[id] = false;
}
	
public RounD_Start()
{
	set_task(2.0, "Start_sound")
}

public Start_sound()
{
	static sound[64];
	
	ArrayGetString(sound_round, random_num(0, ArraySize(sound_round) - 1), sound, charsmax(sound))
	
	new player;
	for (player = 1; player <= g_maxplayers; player++)
	{	
		if (g_Sound[player])
			client_cmd(player, "mp3 play ^"sound/%s^"", sound) 
	}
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