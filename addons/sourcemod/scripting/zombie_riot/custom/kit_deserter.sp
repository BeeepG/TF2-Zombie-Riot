#pragma semicolon 1
#pragma newdecls required

static Handle h_TimerDeserterWeaponManagement[MAXPLAYERS] = {null, ...};

static float overheatcharge[MAXENTITIES];
static float CastleBreaker_HUDDelay[MAXPLAYERS];

static bool b_musicprecached;

public void Deserter_OnMapStart()
{
	b_musicprecached = false;
}

void DeserterMusicDo()
{
	if(!b_musicprecached)
	{
		PrecacheSoundCustom("#zombiesurvival/wave_music/bat_rglk2boss1.mp3");
	}
	b_musicprecached = true;
}

public void Enable_DeserterWeapon(int client, int weapon) // Enable management, handle weapons change but also delete the timer if the client have the max weapon
{
	if (h_TimerDeserterWeaponManagement[client] != null)
	{
		//This timer already exists.
		if(i_CustomWeaponEquipLogic[weapon] == WEAPON_KIT_DESERTER_CORE)
		{
			//Is the weapon it again?
			//Yes?
			delete h_TimerDeserterWeaponManagement[client];
			h_TimerDeserterWeaponManagement[client] = null;
			DataPack pack;
			h_TimerDeserterWeaponManagement[client] = CreateDataTimer(0.1, Timer_Management_Deserter, pack, TIMER_REPEAT);
			pack.WriteCell(client);
			pack.WriteCell(EntIndexToEntRef(weapon));
		}
	}
	else
	{
		if(i_CustomWeaponEquipLogic[weapon] == WEAPON_KIT_DESERTER_CORE)
		{
			DataPack pack;
			h_TimerDeserterWeaponManagement[client] = CreateDataTimer(0.1, Timer_Management_Deserter, pack, TIMER_REPEAT);
			pack.WriteCell(client);
			pack.WriteCell(EntIndexToEntRef(weapon));
		}
		
	}
	if(Store_IsWeaponFaction(client, weapon, Faction_Vesta))	// Vesta
	{
		for(int i = 1; i <= MaxClients; i++)
		{
			if(h_TimerDeserterWeaponManagement[i])
			{
				ApplyStatusEffect(weapon, weapon, "Castle Breaking Power", 9999999.0);
				Attributes_SetMulti(weapon, 2, 1.1);
			}
		}
	}
}


static Action Timer_Management_Deserter(Handle timer, DataPack pack)
{
	pack.Reset();
	int client = pack.ReadCell();
	int weapon = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidClient(client) || !IsClientInGame(client) || !IsPlayerAlive(client) || !IsValidEntity(weapon))
	{
		h_TimerDeserterWeaponManagement[client] = null;
		return Plugin_Stop;
	}	

	/*
	int weapon_holding = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon_holding == weapon) //Only show if the weapon is actually in your hand right now.
	{
		//CreateCastleBreakerEffect(client);
	}
	else
	{
		//DestroyCastleBreakerEffect(client);
	}
	*/

	int weapon_holding = GetEntPropEnt(client, Prop_Send, "m_hActiveWeapon");
	if(weapon_holding = 2)
	{
		DeserterHud(client, GameTime);
	}

	return Plugin_Continue;
}

static void DeserterHud(int client, float GameTime)
{
	if(CastleBreaker_HUDDelay[client]>GameTime)
		return;
	
	CastleBreaker_HUDDelay[client]=GameTime+0.5;

	char HUDText[255] = "";

	Format(HUDText, sizeof(HUDText), "%sWeapon Jam risk: [%.0f/%.0f]", HUDText, (overheatcharge[client] / 10.0), 10.0);


	PrintHintText(client, HUDText);
	
}

public void Weapon_AntiArmorRPG_M1(int client, int weapon, bool crit, int slot)
{
	if(dieingstate[client] != 0 || Ability_Check_Cooldown(client, slot) > 0.0)
	{
		ClientCommand(client, "playgamesound items/medshotno1.wav");
		SetDefaultHudPosition(client);
		SetGlobalTransTarget(client);
		ShowSyncHudText(client,  SyncHud_Notifaction, "%t", "RPG not ready", Ability_Check_Cooldown(client, slot));
		return;
	}

	//float attackspeedcustom = 1.0;
	SetEntPropFloat(weapon, Prop_Send, "m_flNextPrimaryAttack", GetGameTime(weapon)+(40.0));
	SetEntPropFloat(client, Prop_Send, "m_flNextAttack", GetGameTime(client)+(40.0));

	Rogue_OnAbilityUse(client, weapon);
	TF2_AddCondition(client, TFCond_SpeedBuffAlly, 3.0);
	Ability_Apply_Cooldown(client, slot, 40.0);
}

public void Weapon_Infismg_M1(int client, int weapon, bool crit, int slot)
{
	if(Ability_Check_Cooldown(client, slot) > 0.0)
	{
		ClientCommand(client, "playgamesound items/medshotno1.wav");
		SetDefaultHudPosition(client);
		SetGlobalTransTarget(client);
		ShowSyncHudText(client,  SyncHud_Notifaction, "%t", "Weapon Jammed!", Ability_Check_Cooldown(client, slot));
		return;
	}

	if(overheatcharge[client] < 100.0)
	{
		overheatcharge[client] += 1.0;
	}
	else
	{
		overheatcharge[client] = 100.0;
	}
	
	if(getrandom(0, 100) < RoundFloat(((float(overheatcharge[client])/100.0)*100.0)*0.1)) //for the sake of int. 
	{
		//float attackspeedcustom = 1.0;
		SetEntPropFloat(weapon, Prop_Send, "m_flNextPrimaryAttack", GetGameTime(weapon)+(2.0));
		SetEntPropFloat(client, Prop_Send, "m_flNextAttack", GetGameTime(client)+(2.0));

		Rogue_OnAbilityUse(client, weapon);
		Ability_Apply_Cooldown(client, slot, 2.0);
		overheatcharge[client] += 0.0; 

		ClientCommand(client, "playgamesound items/medshotno1.wav");
	}
}

