#include <amxmodx>
#include <amxmisc>

#define PLUGIN "ADmins-Restore"
#define VERSION "1.0"
#define AUTHOR "Fedcomp"
#define GORELOAD "amx_reloadadmins"


public plugin_init() {
	register_plugin(PLUGIN, VERSION, AUTHOR)
}

public client_putinserver() 
{
	server_cmd(GORELOAD)	
}