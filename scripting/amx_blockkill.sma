/*
	Block Kill 1.2
	Author: leonard19941

	Cvar's:
	
	amx_bkenabled: ( Default: 1 )
	0 - Disabled Block Kill.
	1 - Enable Block Kill.
	
	amx_bkteam: ( Default: 0 )
	0 - Enable Block Kill for all Teams.
	1 - Enable Block Kill only Terrorists.
	2 - Enable Block Kill only Counter-Terrorists.
*/

#include <amxmodx>
#include <cstrike>
#include <fakemeta>
#include <biohazard>

#define VERSION "1.2"

new g_pCvarBKEnabled, g_pCvarBKTeam;

public plugin_init( )
{
	register_plugin( "Block Kill", VERSION, "leonard19941" );
	
	g_pCvarBKEnabled = register_cvar( "amx_bkenabled", "1" );
	g_pCvarBKTeam = register_cvar( "amx_bkteam", "0" );
	
	register_forward( FM_ClientKill, "Fw_ClientKill" );
}

public Fw_ClientKill( const id )
{
	if( !is_user_alive( id ) && is_user_connected( id ) && is_user_zombie( id ))  
		return FMRES_IGNORED;
	
	if( get_pcvar_num( g_pCvarBKEnabled ) && ( get_pcvar_num( g_pCvarBKTeam ) & ( _:cs_get_user_team( id ) ) ) )
	{
		if( cs_get_user_team( id ) == CS_TEAM_T )
		{
			client_print( id, print_center, "The Terrorists cannot Suicide!" );
			return FMRES_SUPERCEDE;
		}
		else
		{
			client_print( id, print_center, "The Counter-Terrorists cannot Suicide!" );
			return FMRES_SUPERCEDE;
		}
	}
	else if( get_pcvar_num( g_pCvarBKTeam ) == 0 )
	{
		client_print( id, print_center, "Эта команда запрещена! =)" );
		client_print( id, print_console, "You can't kill yourself!" ); 
		return FMRES_SUPERCEDE;
	}
	
	return FMRES_IGNORED;
}