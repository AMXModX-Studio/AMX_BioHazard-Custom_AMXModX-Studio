#include <amxmodx>
#include <fakemeta>
#include <biohazard>

#define PLUGIN	"[Bio] Ultimate Skins"
#define VERSION	"2.0"
#define AUTHOR	"CSPlugin"

#define SetBit(%0,%1) ((%0) |= (1 << (%1 & 31)))
#define ClearBit(%0,%1) ((%0) &= ~(1 << (%1 & 31)))
#define IsSetBit(%0,%1) ((%0) & (1 << (%1 & 31)))

#define SetUserModeled(%1)			g_iBitUserModeled |= 1<<(%1 & 31)
#define SetUserNotModeled(%1)		g_iBitUserModeled &= ~(1<<(%1 & 31))
#define IsUserModeled(%1)			(g_iBitUserModeled &  1<<(%1 & 31))

#define SetUserConnected(%1)		g_iBitUserConnected |= 1<<(%1 & 31)
#define SetUserNotConnected(%1)		g_iBitUserConnected &= ~(1<<(%1 & 31))
#define IsUserConnected(%1)			(g_iBitUserConnected &  1<<(%1 & 31))

#define PRECACHE_MODEL(%0) engfunc(EngFunc_PrecacheModel, %0)

enum _:TOTAL_INFO
{
	USER_INFO_IP[16],
	USER_INFO_NAME[32],
	USER_INFO_AUTHID[64]
}

new g_szUserInfo[33][TOTAL_INFO];

new g_szCurrentModel[33][32], g_iBitUserModeled;

enum _:TOTAL_TEAMS
{
	TEAM_NULL,
	TEAM_T,
	TEAM_CT
}

const m_iTeam = 114;
const MsgId_ClCorpse = 122;

new Trie:g_tTeamModels[2];
new Trie:g_tDefaultModels, Trie:g_tModelIndexes

new g_pChangeModel[33];

new g_iBitUserConnected, g_iBitUserHasAccess;

public plugin_init()
{
	register_plugin(PLUGIN, VERSION, AUTHOR);
	
	register_forward(FM_SetClientKeyValue, "FakeMeta_SetClientKeyValue");
	register_message(MsgId_ClCorpse, "Message_ClCorpse");
}

public plugin_precache()
{
	new szCfgDir[64], szCfgFile[128];
	get_localinfo("amxx_configsdir", szCfgDir, charsmax(szCfgDir));
	formatex(szCfgFile, charsmax(szCfgFile), "%s/bio-models.ini", szCfgDir);

	new szBuffer[64], iLine, iLen;
	
	new szKey[36], szModelTt[32],  szModelCt[32];
	new szModelBuffer[36];
	
	new const szDefaultModels[][] = 
	{	
		"", "urban", "terror", "leet", "arctic", "gsg9", 
		"gign", "sas", "guerilla", "vip", "militia", "spetsnaz" 
	};
	
	g_tDefaultModels = TrieCreate();
	for(new i = 1; i < sizeof(szDefaultModels); i++)
	{
		TrieSetCell(g_tDefaultModels, szDefaultModels[i], i);
	}
	
	g_tModelIndexes = TrieCreate();
	
	g_tTeamModels[0] = TrieCreate();
	g_tTeamModels[1] = TrieCreate();
	
	while(read_file(szCfgFile, iLine++, szBuffer, charsmax(szBuffer), iLen))
	{
		trim(szBuffer);
		
		if(!iLen || iLen > 128 || !szBuffer[0] || szBuffer[0] == ';' || szBuffer[0] == '#' || (szBuffer[0] == '/' && szBuffer[1] == '/')) continue;
		if(szBuffer[0] == '"')
		{
			parse(szBuffer, szKey, charsmax(szKey), szModelTt, charsmax(szModelTt),  szModelCt, charsmax(szModelCt));
			
			if(TrieKeyExists(g_tDefaultModels, szKey))
			{
				if(szModelTt[0] && !equal(szModelTt, szKey) && PrecachePlayerModel(szModelTt))
				{
					TrieSetString(g_tDefaultModels, szKey, szModelTt);
				}
			}

			parse(szModelBuffer, szModelTt, charsmax(szModelTt), szModelCt, charsmax(szModelCt));
			if(szModelTt[0] && PrecachePlayerModel(szModelTt))
			{
				TrieSetString(g_tTeamModels[1], szKey, szModelTt);
				server_print("^n[*] Load Models Tt: %s", szModelTt);
			}
			if(szModelCt[0] && PrecachePlayerModel(szModelCt))
			{
				TrieSetString(g_tTeamModels[0], szKey, szModelCt);
				server_print("[*] Load Models Ct: %s", szModelCt);
			}
		}
	}
}

PrecachePlayerModel(const szModel[])
{
	if(TrieKeyExists(g_tModelIndexes, szModel)) return true;

	new szFileToPrecache[64];
	formatex(szFileToPrecache, charsmax(szFileToPrecache), "models/player/%s/%s.mdl", szModel, szModel);
	if(!file_exists(szFileToPrecache) && !TrieKeyExists(g_tDefaultModels, szModel)) return false;
	
	TrieSetCell(g_tModelIndexes, szModel, PRECACHE_MODEL(szFileToPrecache));

	formatex(szFileToPrecache, charsmax(szFileToPrecache), "models/player/%s/%st.mdl", szModel, szModel);
	if(file_exists(szFileToPrecache))
	{
		PRECACHE_MODEL(szFileToPrecache);
		return true;
	}
	formatex(szFileToPrecache, charsmax(szFileToPrecache), "models/player/%s/%sT.mdl", szModel, szModel);
	if(file_exists(szFileToPrecache))
	{
		PRECACHE_MODEL(szFileToPrecache);
		return true;
	}
	return true;
}

public plugin_end()
{
	TrieDestroy(g_tModelIndexes);
	TrieDestroy(g_tDefaultModels);
	TrieDestroy(g_tTeamModels[0]);
	TrieDestroy(g_tTeamModels[1]);
}

public client_authorized(pId)
{
	get_user_ip(pId, g_szUserInfo[pId][USER_INFO_IP], charsmax(g_szUserInfo[]), 1);
	get_user_name(pId, g_szUserInfo[pId][USER_INFO_NAME], charsmax(g_szUserInfo[]));
	get_user_authid(pId, g_szUserInfo[pId][USER_INFO_AUTHID], charsmax(g_szUserInfo[]));
	
	// server_print("Name: %s | IP: %s | AUTHID: %s", g_szUserInfo[pId][USER_INFO_NAME], g_szUserInfo[pId][USER_INFO_IP], g_szUserInfo[pId][USER_INFO_AUTHID]);
	
	for(new iTeam = 1; iTeam <= 2; iTeam++)
	{
		// new sflags[32], szTemp[2];
		// get_flags(get_user_flags(pId), sflags, charsmax(sflags))

		// for(new i = 0; i <= charsmax(sflags); i++)
		// {
			// formatex(szTemp, charsmax(szTemp), "%c", sflags[i])

			// if(TrieKeyExists(g_tTeamModels[2-iTeam], szTemp))
			// {
				// SetBit(g_iBitUserHasAccess, pId);
			// }
		// }
		
		if
		(
			TrieKeyExists(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_NAME]) 
			|| TrieKeyExists(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_AUTHID]) 
			|| TrieKeyExists(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_IP])
		)
		{			
			g_pChangeModel[pId] |= iTeam;
		}
		else
		{
			g_pChangeModel[pId] &= ~iTeam;
		}
	}
}

public client_putinserver(pId) if(!is_user_hltv(pId)) SetUserConnected(pId);

public client_disconnect(pId)
{
	SetUserNotConnected(pId);
	SetUserNotModeled(pId);
	if(IsSetBit(g_iBitUserHasAccess, pId)) ClearBit(g_iBitUserHasAccess, pId);
}

public FakeMeta_SetClientKeyValue(pId, const szInfoBuffer[], const szKey[], const szValue[])
{
	if(is_user_zombie(pId))
		return FMRES_IGNORED;

	if(equal(szKey, "model") && IsUserConnected(pId))
	{
		new iTeam = get_pdata_int(pId, m_iTeam);
		if(1 <= iTeam <= 2)
		{
			new szPlayerModeled[36];
			
			new sflags[32], szTemp[2];
			get_flags(get_user_flags(pId), sflags, charsmax(sflags))

			for(new i = 0; i <= charsmax(sflags); i++)
			{
				formatex(szTemp, charsmax(szTemp), "%c", sflags[i])

				if(TrieKeyExists(g_tTeamModels[2-iTeam], szTemp))
				{
					TrieGetString(g_tTeamModels[2-iTeam], szTemp, szPlayerModeled, charsmax(szPlayerModeled));
				}
				// else
				// {
					// TrieGetString(g_tDefaultModels, szValue, szPlayerModeled, charsmax(szPlayerModeled));
				// }
			}
			
			if(g_pChangeModel[pId] & iTeam)
			{
				if(TrieKeyExists(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_NAME]))
				{
					TrieGetString(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_NAME], szPlayerModeled, charsmax(szPlayerModeled));
				}
				
				if(TrieKeyExists(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_AUTHID]))
				{
					TrieGetString(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_AUTHID], szPlayerModeled, charsmax(szPlayerModeled));
				}
				
				if(TrieKeyExists(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_IP]))
				{
					TrieGetString(g_tTeamModels[2-iTeam], g_szUserInfo[pId][USER_INFO_IP], szPlayerModeled, charsmax(szPlayerModeled));
				}
			}
			else
			{
				TrieGetString(g_tDefaultModels, szValue, szPlayerModeled, charsmax(szPlayerModeled));
			}

			if(szPlayerModeled[0])
			{
				if(!IsUserModeled(pId) || !equal(g_szCurrentModel[pId], szPlayerModeled) || !equal(szValue, szPlayerModeled))
				{
					copy(g_szCurrentModel[pId], 31, szPlayerModeled);
					SetUserModeled(pId);
					// set_user_info(pId, "model", szPlayerModeled);
					engfunc(EngFunc_SetClientKeyValue, pId, engfunc(EngFunc_GetInfoKeyBuffer, pId), "model", szPlayerModeled);

					return FMRES_SUPERCEDE;
				}
			}

			if(IsUserModeled(pId))
			{
				SetUserNotModeled(pId);
				g_szCurrentModel[pId][0] = 0;
			}
		}
	}
	return FMRES_IGNORED;
}

const ClCorpse_PlayerID = 12;
const ClCorpse_ModelName = 1;

public Message_ClCorpse()
{
	new pId = get_msg_arg_int(ClCorpse_PlayerID);
	if(IsUserModeled(pId))
	{
		set_msg_arg_string(ClCorpse_ModelName, g_szCurrentModel[pId]);
	}
}