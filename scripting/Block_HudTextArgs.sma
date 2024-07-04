#include <amxmodx>
 
public plugin_init()
{
    register_plugin("Block HudTextArgs", "1.0", "author") 
    set_msg_block(get_user_msgid("HudTextArgs"), BLOCK_SET);
}