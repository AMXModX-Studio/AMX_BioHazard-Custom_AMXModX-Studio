#include <amxmodx>
#include <amxmisc>

new const URL[ ] = "http://biozm.myarena.ru/motd/help.html"; //ссылка на motd
new const URL1[ ] = "http://biozm.myarena.ru/motd/vip.html"; //ссылка на motd
new const URL2[ ] = "http://biozm.myarena.ru/motd/admin.html"; //ссылка на motd
new const URL3[ ] = "http://biozm.myarena.ru/motd/rules.html"; //ссылка на motd

public plugin_init( )
{
	register_clcmd( "say /help", "get_motd" );
	register_clcmd( "say help", "get_motd" );
	register_clcmd( "say /vip", "get_motd1" );
	register_clcmd( "say vip", "get_motd1" );
	register_clcmd( "say adm", "get_motd2" );	
	register_clcmd( "say /adm", "get_motd2" );	
	register_clcmd( "say /rules", "get_motd3" );	
	register_clcmd( "say /rules", "get_motd3" );	
}

public get_motd( const id )
{
    new infos[ 128 ];
    formatex( infos, charsmax( infos ), "%s", URL );
    show_motd( id, infos );
}

public get_motd1( const id )
{
    new infos[ 128 ];
    formatex( infos, charsmax( infos ), "%s", URL1 );
    show_motd( id, infos );
}

public get_motd2( const id )
{
    new infos[ 128 ];
    formatex( infos, charsmax( infos ), "%s", URL2 );
    show_motd( id, infos );
}

public get_motd3( const id )
{
    new infos[ 128 ];
    formatex( infos, charsmax( infos ), "%s", URL3 );
    show_motd( id, infos );
}