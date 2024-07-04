#include <amxmodx>
#include <fakemeta>
// #include <fakemeta_util>
#include <hamsandwich>

#define PLUGIN_NAME	    	"Light SmokeGrenade"
#define PLUGIN_VERSION 	"1.1"
#define PLUGIN_AUTHOR 	"tuty"

// #pragma semicolon 1		// ;)
#define SMOKE_MODEL_INDEX	"models/w_smokegrenade.mdl"
#define SMOKE_START_SOUND	"items/nvg_on.wav"
#define SMOKE_STOP_SOUND	"items/nvg_off.wav"
#define SMOKE_SPR_TRAIL	"sprites/laserbeam.spr"
#define SMOKE_SPR_CIRCLE	"sprites/shockwave.spr"
#define SMOKE_SPR_SMOKE	"sprites/steam1.spr"	
#define SMOKE_ID		071192
#define EXTRAOFFSET			5
#define OFFSET_MONEY			115
#define pev_valid2(%1)	(pev(%1, pev_iuser4) == SMOKE_ID) ? 1 : 0

new const g_iColors[][] =
{
	 {255, 0, 0}, // r, g, b
	 {0, 255, 0},
	 {0, 191, 255},
	 {153, 50, 204},
	 {255, 255, 0}
};

new gSmokeLightEnable;
new gLightTime;
new gLightRadius
new gSpriteTrail;
new gSpriteCircle;
new gSpriteSmoke;
new gCylinderEnable;
new gSmokeCvar;
new gSmokeBonus;
new gSmokeAdmin
new gSmokeCost;
new Float:fOrigin[ 3 ];
new iOrigin[ 3 ];

new bool:g_HaveLight[33];

public plugin_init()
{
	register_plugin( PLUGIN_NAME, PLUGIN_VERSION, PLUGIN_AUTHOR );
	register_forward( FM_SetModel, "forward_setmodel" , 0 );
	RegisterHam(Ham_Spawn, "player", "forward_spawn", 1 );
	RegisterHam(Ham_Spawn, "player", "fw_Spawn", 1);
	RegisterHam(Ham_Think, "grenade", "fw_ThinkGrenade")
	
	gSmokeLightEnable = register_cvar( "lightsmoke_enabled", "1" );
	gLightTime = register_cvar( "lightsmoke_light_duration", "60.0" );
	gLightRadius = register_cvar("lightsmoke_radius", "30")
	gCylinderEnable = register_cvar( "lightsmoke_cylinder", "1" );
	gSmokeCvar = register_cvar( "lightsmoke_smoke", "1" );
	gSmokeBonus = register_cvar( "lightsmoke_bonus", "1" );
	gSmokeAdmin = register_cvar( "lightsmoke_giveAdmin", "1" );
	gSmokeCost = register_cvar( "lightsmoke_cost", "50" );
	
	register_clcmd("say /light", "cmd_BuyLight");
}


public plugin_precache()
{
	precache_model( SMOKE_MODEL_INDEX );
	precache_sound( SMOKE_START_SOUND );
	precache_sound( SMOKE_STOP_SOUND );
	gSpriteTrail = precache_model( SMOKE_SPR_TRAIL );
	gSpriteCircle = precache_model( SMOKE_SPR_CIRCLE );
	gSpriteSmoke = precache_model( SMOKE_SPR_SMOKE );
}

public client_putinserver(id)
{
	g_HaveLight[id] = false;
}

public cmd_BuyLight( id )
{
	if( !is_user_alive( id ) || user_has_weapon( id, CSW_SMOKEGRENADE ) )
		return PLUGIN_HANDLED;

	new iCost = get_pcvar_num( gSmokeCost );

	if( fm_get_user_money( id ) < iCost )
		return PLUGIN_HANDLED;
	
	g_HaveLight[id] = true;
	fm_set_user_money( id, fm_get_user_money( id ) - iCost );
	fm_give_item( id, "weapon_smokegrenade" );
	
	return PLUGIN_HANDLED;
}

public forward_spawn( id )
{
	if( is_user_alive( id ) && get_pcvar_num( gSmokeLightEnable ) == 1 && get_pcvar_num( gSmokeBonus ) == 1 )
	{
		g_HaveLight[id] = true;
		fm_give_item( id, "weapon_smokegrenade" );
	}
}	

public forward_setmodel( ent, const model[] )
{
	if( !pev_valid( ent ) || get_pcvar_num( gSmokeLightEnable ) == 0 || !equal( model[ 9 ], "smokegrenade.mdl" ) )
	{
		return;
	}

	new owner = pev(ent, pev_owner);	
	
	static Float:dmgtime
	pev(ent, pev_dmgtime, dmgtime)

	if (dmgtime == 0.0)
		return;

	if(!g_HaveLight[owner])
		return;
	
	engfunc( EngFunc_SetModel, ent, SMOKE_MODEL_INDEX );
	set_pev( ent, pev_iuser4, SMOKE_ID );
	
	g_HaveLight[owner] = false;
	
	new iColor = random_num(0, sizeof g_iColors - 1);
	fm_set_rendering( ent, kRenderFxGlowShell, g_iColors[iColor][0], g_iColors[iColor][1], g_iColors[iColor][2], kRenderNormal, 18 );
	set_pev( ent, pev_iuser3, iColor );
	create_trail_sprite( ent );	

	// return FMRES_SUPERCEDE;
}

public fw_ThinkGrenade(entity)
{
	if (!pev_valid(entity)) return HAM_IGNORED;

	static Float:dmgtime
	pev(entity, pev_dmgtime, dmgtime)
	
	new Float:current_time = get_gametime()
	
	if (dmgtime > current_time)
		return HAM_IGNORED;
	
	if(pev_valid2(entity))
	{
		new duration = pev(entity, pev_iuser2)
		
		if (duration > 0)
		{
			if (duration == 1)
			{
				if( get_pcvar_num( gSmokeCvar ) == 1 )
				{
					pev( entity, pev_origin, fOrigin );
					FVecIVec( fOrigin, iOrigin );
					
					new x = iOrigin[ 0 ];
					new y = iOrigin[ 1 ];
					new z = iOrigin[ 2 ];
					
					create_little_smoke( x + 50, y, z );
					create_little_smoke( x, y + 50, z );
					create_little_smoke( x - 50, y, z );
					create_little_smoke( x, y - 50, z );
					create_little_smoke( x + 35, y + 35, z );
					create_little_smoke( x + 35, y - 35, z );
					create_little_smoke( x - 35, y + 35, z );
					create_little_smoke( x - 35, y - 35, z );
				}
				
				emit_sound( entity, CHAN_ITEM, SMOKE_STOP_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM );     
				engfunc(EngFunc_RemoveEntity, entity)
				return HAM_SUPERCEDE;
			}
			
			flare_lighting(entity, duration)
			
			set_pev(entity, pev_iuser2, --duration)
			set_pev(entity, pev_dmgtime, current_time + 2.0)
		}
		else if ((pev(entity, pev_flags) & FL_ONGROUND) && pev(entity, pev_maxspeed) < 10)
		{
		        if( get_pcvar_num( gCylinderEnable ) == 1 )
		        {
		            create_blast_circle( entity );
		        }
			
		        emit_sound( entity, CHAN_ITEM, SMOKE_START_SOUND, VOL_NORM, ATTN_NORM, 0, PITCH_NORM );
			
			set_pev(entity, pev_iuser2, 1 + get_pcvar_num(gLightTime)/2)
			set_pev(entity, pev_dmgtime, current_time + 0.1)
		}
		else
		{
			set_pev(entity, pev_dmgtime, current_time + 0.5)
		}
	}
	
	return HAM_IGNORED;
}

public fw_Spawn(id)
{
	if(is_user_alive(id) && get_user_flags(id) & ADMIN_LEVEL_C  && get_pcvar_num( gSmokeAdmin ) == 1 )
	{
		g_HaveLight[id] = true;
		fm_give_item( id, "weapon_smokegrenade" );
	}
}


flare_lighting(entity, duration)
{
	static Float:origin[3]
	pev(entity, pev_origin, origin)
	new iColor = pev ( entity, pev_iuser3 )
	
	engfunc(EngFunc_MessageBegin, MSG_PAS, SVC_TEMPENTITY, origin, 0)
	write_byte(TE_DLIGHT)
	engfunc(EngFunc_WriteCoord, origin[0]) // x
	engfunc(EngFunc_WriteCoord, origin[1]) // y
	engfunc(EngFunc_WriteCoord, origin[2]) // z
	write_byte(get_pcvar_num(gLightRadius)) // radius
	write_byte(g_iColors[iColor][0]) // r
	write_byte(g_iColors[iColor][1]) // g
	write_byte(g_iColors[iColor][2]) // b
	write_byte(21) //life
	write_byte((duration < 2) ? 3 : 0) //decay rate
	message_end()
}
    
    
stock create_trail_sprite( ent )
{
	new iColor = pev ( ent, pev_iuser3 );
	message_begin( MSG_BROADCAST, SVC_TEMPENTITY );
	write_byte( TE_BEAMFOLLOW );
	write_short( ent );		
	write_short( gSpriteTrail );
	write_byte( 3 );
	write_byte( 7 );
	write_byte( g_iColors[iColor][0] );
	write_byte( g_iColors[iColor][1] );
	write_byte( g_iColors[iColor][2] );
	write_byte( 100 );
	message_end();
}

stock create_blast_circle( ent )
{
	pev( ent, pev_origin, fOrigin );
	FVecIVec( fOrigin, iOrigin );
	new iColor = pev ( ent, pev_iuser3 );

	message_begin( MSG_BROADCAST, SVC_TEMPENTITY, iOrigin ); 
	write_byte( TE_BEAMCYLINDER );
	write_coord( iOrigin[ 0 ] );
	write_coord( iOrigin[ 1 ] );
	write_coord( iOrigin[ 2 ] );
	write_coord( iOrigin[ 0 ] );
	write_coord( iOrigin[ 1 ] );
	write_coord( iOrigin[ 2 ] + 220 ) ;
	write_short( gSpriteCircle );
	write_byte( 0 );
	write_byte( 1 );
	write_byte( 6 );
	write_byte( 8 );
	write_byte( 1 );
	write_byte( g_iColors[iColor][0] );
	write_byte( g_iColors[iColor][1] );
	write_byte( g_iColors[iColor][2] );
	write_byte( 128 );
	write_byte( 5 );
	message_end();
}


stock create_little_smoke( x, y, z )
{
	message_begin( MSG_BROADCAST, SVC_TEMPENTITY );
	write_byte( TE_SMOKE );
	write_coord( x );
	write_coord( y );
	write_coord( z ); 
	write_short( gSpriteSmoke );
	write_byte( 12 );
	write_byte( 3 );
	message_end();
}
	
stock fm_get_user_money(client)
{
	return get_pdata_int(client, OFFSET_MONEY, EXTRAOFFSET);
}

stock fm_set_user_money(client, money, flash=1)
{
	set_pdata_int(client, OFFSET_MONEY, money, EXTRAOFFSET);
	
	static Money;
	if( Money || (Money = get_user_msgid("Money")) )
	{
		emessage_begin(MSG_ONE_UNRELIABLE, Money, _, client);
		ewrite_long(money);
		ewrite_byte(flash ? 1 : 0);
		emessage_end();
	}
}

stock fm_give_item(id, const szItem[])
{
	new iEntity = engfunc(EngFunc_CreateNamedEntity, engfunc(EngFunc_AllocString, szItem));
	if(!pev_valid(iEntity)) return 0;
	new Float:vecOrigin[3];
	pev(id, pev_origin, vecOrigin);
	set_pev(iEntity, pev_origin, vecOrigin);
	set_pev(iEntity, pev_spawnflags, pev(iEntity, pev_spawnflags) | SF_NORESPAWN);
	// set_pev(iEntity, pev_iuser4, SMOKE_ID);
	dllfunc(DLLFunc_Spawn, iEntity);
	new iSolid = pev(iEntity, pev_solid);
	dllfunc(DLLFunc_Touch, iEntity, id);
	if(pev(iEntity, pev_solid) == iSolid)
	{
		engfunc(EngFunc_RemoveEntity, iEntity);
		return -1;
	}
	return iEntity;
}

public fm_set_rendering(pPlayer, iRenderFx, iRed, iGreen, iBlue, iRenderMode, iRenderAmt)
{
	new Float:flRenderColor[3];
	flRenderColor[0] = float(iRed);
	flRenderColor[1] = float(iGreen);
	flRenderColor[2] = float(iBlue);
	set_pev(pPlayer, pev_renderfx, iRenderFx);
	set_pev(pPlayer, pev_rendercolor, flRenderColor);
	set_pev(pPlayer, pev_rendermode, iRenderMode);
	set_pev(pPlayer, pev_renderamt, float(iRenderAmt));
}