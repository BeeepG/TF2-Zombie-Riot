#pragma semicolon 1
#pragma newdecls required

static Handle h_TimerDeserterWeaponManagement[MAXPLAYERS] = {null, ...};
static int i_Deserter_GunType[MAXPLAYERS];
static int i_Deserter_GunTypeNextPredict[MAXPLAYERS];
static float overheatcharge[MAXENTITIES];
static float Deserter_HUDDelay[MAXPLAYERS];

static bool b_musicprecached;

public void Deserter_OnMapStart()
{
	b_musicprecached = false;
	for (int i = 0; i <= MaxClients; i++)
	{
		i_Deserter_GunType[i] = 1;
		i_Deserter_GunTypeNextPredict[i] = 1;
	}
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
		DeserterHud(client, GameTime); // we only want hud to appear on rifles
	}

	return Plugin_Continue;
}

public void Deserter_RKey(int client, int weapon, bool crit, int slot)//按下r键(press R)
{
	//Deserter_GUN_Selector_Function(client);
	EmitSoundToAll(WEAPON_SELECTSOUND, client, SNDCHAN_STATIC, SNDLEVEL_NORMAL, _, 1.0, 100);
	Deserter_GUN_Swap_Select(client);//开始切换(Start switch)

	//update hud instantly
	Deserter_HUDDelay[client] = 0.0;
	DeserterHud(client);
}

static void Deserter_GUN_Swap_Select(int client, bool CheckIfValid = false)//切换选择的武器(Switch the weapon)
{
	//int weapon_new = -1;
	//float Time = GetGameTime(client);
	//bool WeaponSwap = false;
	int MaxLoopDo = i_Deserter_WeaponPap[client] + 1;

	if(MaxLoopDo >= 4)
		MaxLoopDo = 4;

	if(!CheckIfValid)
		i_Deserter_GunType[client]++;//按下r键后切换选择下一把(press r to next one)
	if(i_Deserter_GunType[client] > MaxLoopDo)//从1-4循环(loop from 1-4)
	{
		i_Deserter_GunType[client] = 1;
	}

	//pretend we go 1 further
	if(!CheckIfValid)
	{
		i_Deserter_GunTypeNextPredict[client] = i_Deserter_GunType[client];
		i_Deserter_GunTypeNextPredict[client]++;
	}
	if(i_Deserter_GunTypeNextPredict[client] > MaxLoopDo)//从1-4循环(loop from 1-4)
	{
		i_Deserter_GunTypeNextPredict[client] = 1;
	}
}

public void Deserter_Rifle_M2(int client, int weapon, bool crit, int slot)
{
	if(Ability_Check_Cooldown(client, slot) > 0.0)
	{
		ClientCommand(client, "playgamesound items/medshotno1.wav");
		SetDefaultHudPosition(client);
		SetGlobalTransTarget(client);
		ShowSyncHudText(client,  SyncHud_Notifaction, "%t", "Stimulant not ready!", Ability_Check_Cooldown(client, slot));
		return;
	}
	Ability_Apply_Cooldown(client, slot, 40.0, _, true);
}

static void DeserterHud(int client)
{
	char weapon_hint[50];
	char weapon_hintNext[50];
	if(Deserter_HUDDelay[client] < GetGameTime())
	{
		Deserter_GUN_Swap_Select(client, true);
   		switch(i_Deserter_GunType[client])
		{
			case 1:
			{
				weapon_hint = "GaussPistol";
			}
			case 2:
			{
				weapon_hint = "Shotgun";
			}
			case 3:
			{
				weapon_hint = "AR2";
			}
			case 4:
			{
				weapon_hint = "RapidRPG";
			}
		}
   		switch(i_Deserter_GunTypeNextPredict[client])
		{
			case 1:
			{
				weapon_hintNext = "GaussPistol";
			}
			case 2:
			{
				weapon_hintNext = "Shotgun";
			}
			case 3:
			{
				weapon_hintNext = "AR2";
			}
			case 4:
			{
				weapon_hintNext = "RapidRPG";
			}
		}
		PrintHintText(client,"Jam rate:%.1f\n[%s] -> [%s]", overheatcharge[client], weapon_hint, weapon_hintNext);
		Deserter_HUDDelay[client] = GetGameTime() + 0.5;
	}
}

public void Weapon_AntiArmorRPG_M1(int client, int weapon, bool crit, int slot)
{
	if(Ability_Check_Cooldown(client, slot) > 0.0)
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
		overheatcharge[client] = 0.0; 

		ClientCommand(client, "playgamesound items/medshotno1.wav");
	}
}

public void Deserter_NPCTakeDamage_Melee(int attacker, int victim, float &damage, int damagetype)
{
	if(!(damagetype & (DMG_CLUB | DMG_TRUEDAMAGE)))
		return;
	
	if(TF2_IsPlayerInCondition(attacker, TFCond_Milked))
	{
		damage *= 2.0;
		SensalCauseKnockback(attacker, victim, 0.3, false);
	}
	
}
