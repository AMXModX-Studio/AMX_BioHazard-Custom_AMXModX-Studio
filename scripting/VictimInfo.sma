#include <amxmodx>
#include <cstrike>

native is_user_zombie(id);

new g_msgStatusText, g_msgStatusValue

public plugin_init ()
{
	register_plugin ( "Player Status", "1.0", "QooQa" )

	register_event ( "StatusValue", "ev_ShowStatus", "b", "1=2", "2!0" )
	register_event ( "StatusValue", "ev_HideStatus", "b", "1=1", "2=0" )

	g_msgStatusValue = get_user_msgid ( "StatusValue" )
	g_msgStatusText = get_user_msgid ( "StatusText" )
}

public ev_HideStatus ( id )
{
	if ( !is_user_bot ( id ) && is_user_alive ( id ) )
	{
		message_begin ( MSG_ONE_UNRELIABLE, g_msgStatusText, .player = id )
		write_byte ( 0 )
		write_string ( "" )
		message_end ()
	}
}

public ev_ShowStatus ( id )
{
	if ( !is_user_bot ( id ) && is_user_alive ( id ) ) 
	{
		new iTarget = read_data ( 2 )
		new sMessage[190]

		if(!is_user_zombie(iTarget)) formatex ( sMessage, charsmax ( sMessage ), "%%p2 - HP: %i%%  | AP: %i | Деньги: %i$", get_user_health ( iTarget ),  get_user_armor ( iTarget ), cs_get_user_money ( iTarget ) )
		else formatex ( sMessage, charsmax ( sMessage ), "%%p2 - HP: %i%%  | Деньги: %i$", get_user_health ( iTarget ), cs_get_user_money ( iTarget ) )
	
		message_begin ( MSG_ONE_UNRELIABLE, g_msgStatusText, .player = id )
		write_byte ( 0 )
		write_string ( sMessage )
		message_end ()
			
		message_begin ( MSG_ONE_UNRELIABLE, g_msgStatusValue, .player = id )
		write_byte ( 2 )
		write_short ( iTarget )
		message_end ()
	}
}