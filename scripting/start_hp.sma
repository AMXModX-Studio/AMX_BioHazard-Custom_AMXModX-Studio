#include <amxmodx>
#include <fun>
#include <hamsandwich>

#define PLUGIN "Round HP"
#define VERSION "1.0"
#define AUTHOR "Rejiser"

public plugin_init()
{
    register_plugin(PLUGIN, VERSION, AUTHOR)
    RegisterHam(Ham_Spawn, "player", "player_spawn", 1)
}

public player_spawn(id)
{
    if (is_user_alive(id) && get_user_flags(id) & ADMIN_KICK)
    {
        set_user_health(id, 200)
    }
    return PLUGIN_CONTINUE
} 