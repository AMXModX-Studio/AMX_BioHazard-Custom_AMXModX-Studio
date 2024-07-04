#include <amxmodx>
#include <amxmisc>
  
#define ND "Zombie_Biozm"
  
public plugin_init()
{
        register_plugin("Demorecoder", "1.0", "sector")
}
  
public client_putinserver(i)
{
        set_task(10.0, "nice_demo", i)
}
  
public nice_demo(i)
{
        new Name[33]
        get_user_name(i, Name, 32)
        client_cmd(i, "stop; record ^"%s^"",  ND)
        ChatColor(i, "^1[^4Zm^1] Внимание ^3%s^1!", Name);
        ChatColor(i, "^1[^4Zm^1] Идёт Запись демо ^"^4%s.dem^"", ND)
}
  
public client_disconnect(i)
{
        if(task_exists(i))
                remove_task(i)
}
  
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