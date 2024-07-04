#include <amxmodx>
#include <fakemeta>
#include <dhudmessage>

#pragma semicolon 1

#define HUD_PARAMETERS 255, 69, 0, -1.0, 0.83, 0, 0.0, 1.0, 0.0, 0.0
#define HUD_DELAY 0.9

#define MAX_CLIENTS 32
#define MAX_NAMESIZE 32

native cs_get_user_money(id);

public plugin_init()
{
    register_plugin("Spect Hud", "1.0", "Felix_Font");
    set_task(HUD_DELAY, "UpdateHud", .flags = "b");
}

public UpdateHud()
{
    static gPlayers[MAX_CLIENTS], nCount, i, 
    nClientIndex, nSpectateIndex, szSpectateName[MAX_NAMESIZE];
    get_players(gPlayers, nCount, "bch");
    
    if (!nCount) return;

    for (i = 0; i < nCount; i++)
    {
        nClientIndex = gPlayers[i]; nSpectateIndex = pev(nClientIndex, pev_iuser2);
        
        if (!nSpectateIndex) return;
        
        get_user_name(nSpectateIndex, szSpectateName, charsmax(szSpectateName));
        set_dhudmessage(HUD_PARAMETERS, false);
        
        show_dhudmessage
        (
            nClientIndex, //Message Receiver
            "%s | HP: %d | Armor: %d | %d$", //Message
            szSpectateName, get_user_health(nSpectateIndex), get_user_armor(nSpectateIndex), cs_get_user_money(nSpectateIndex) //Arguments value
        );
    }
}