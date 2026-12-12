#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] =
{
	")vo/engineer_negativevocalization01.mp3",
	")vo/engineer_negativevocalization02.mp3",
	")vo/engineer_negativevocalization03.mp3",
	")vo/engineer_negativevocalization04.mp3",
	")vo/engineer_negativevocalization05.mp3",
	")vo/engineer_negativevocalization06.mp3",
	")vo/engineer_negativevocalization07.mp3",
	")vo/engineer_negativevocalization08.mp3",
	")vo/engineer_negativevocalization09.mp3",
	")vo/engineer_negativevocalization10.mp3",
	")vo/engineer_negativevocalization11.mp3",
	")vo/engineer_negativevocalization12.mp3",
};

static const char g_HurtSounds[][] =
{
	"vo/engineer_painsharp01.mp3",
	"vo/engineer_painsharp02.mp3",
	"vo/engineer_painsharp03.mp3",
	"vo/engineer_painsharp04.mp3",
	"vo/engineer_painsharp05.mp3",
	"vo/engineer_painsharp06.mp3",
	"vo/engineer_painsharp07.mp3",
	"vo/engineer_painsharp08.mp3"
};

static const char g_IdleAlertedSounds[][] = {
	"vo/engineer_mvm_mannhattan_gate_atk01.mp3",
	"vo/engineer_mvm_mannhattan_gate_atk02.mp3",
	"vo/engineer_mvm_mannhattan_gate_atk03.mp3",
};

static const char g_RangeAttackSounds[] = "weapons/cbar_hit1.wav";

static const char g_HealSound[] = "items/ammo_pickup.wav";

void Vestan_Ammo_Supplier_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Replenisher");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_replenisher");
	strcopy(data.Icon, sizeof(data.Icon), "victoria_suppliers");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Vesta;
	data.Precache = ClotPrecache;
	data.Func = ClotSummon;
	int id = NPC_Add(data);
	Rogue_Paradox_AddWinterNPC(id);
}

static void ClotPrecache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_HurtSounds);
	PrecacheSoundArray(g_IdleAlertedSounds);
	PrecacheSound(g_RangeAttackSounds);
	PrecacheSound(g_HealSound);
	PrecacheModel("models/player/engineer.mdl");
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int ally, const char[] data)
{
	return Vestan_Ammo_Supplier(vecPos, vecAng, ally, data);
}

methodmap Vestan_Ammo_Supplier < CClotBody
{
	public void PlayIdleAlertSound() 
	{
		if(this.m_flNextIdleSound > GetGameTime(this.index))
			return;
		EmitSoundToAll(g_IdleAlertedSounds[GetRandomInt(0, sizeof(g_IdleAlertedSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(12.0, 24.0);
	}
	public void PlayHurtSound() 
	{
		if(this.m_flNextHurtSound > GetGameTime(this.index))
			return;
		EmitSoundToAll(g_HurtSounds[GetRandomInt(0, sizeof(g_HurtSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
		this.m_flNextHurtSound = GetGameTime(this.index) + 0.4;
	}
	public void PlayDeathSound() 
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayRangeSound()
	{
		EmitSoundToAll(g_RangeAttackSounds, this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayHealSound() 
	{
		EmitSoundToAll(g_HealSound, this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME - 0.1, 110);
	}
	
	property float m_flArmorToGive
	{
		public get()							{ return fl_AbilityOrAttack[this.index][0]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][0] = TempValueForProperty; }
	}
	property float m_flExtraArmorResist
	{
		public get()							{ return fl_AbilityOrAttack[this.index][1]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][1] = TempValueForProperty; }
	}
	property float m_flLootTheEnemy
	{
		public get()							{ return fl_AbilityOrAttack[this.index][2]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][2] = TempValueForProperty; }
	}
	property float m_flGetClosestTargetTimeForAlly
	{
		public get()							{ return fl_AbilityOrAttack[this.index][3]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][3] = TempValueForProperty; }
	}
	
	public Vestan_Ammo_Supplier(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		Vestan_Ammo_Supplier npc = view_as<Vestan_Ammo_Supplier>(CClotBody(vecPos, vecAng, "models/player/engineer.mdl", "1.0", "750", ally));
		
		i_NpcWeight[npc.index] = 1;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		
		int iActivity = npc.LookupActivity("ACT_MP_RUN_BUILDING");
		if(iActivity > 0) npc.StartActivity(iActivity);
		
		SetVariantInt(3);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		func_NPCDeath[npc.index] = Vestan_Ammo_Supplier_NPCDeath;
		func_NPCOnTakeDamage[npc.index] = Vestan_Ammo_Supplier_OnTakeDamage;
		func_NPCThink[npc.index] = Vestan_Ammo_Supplier_ClotThink;
		
		npc.m_flNextMeleeAttack = 0.0;
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;	
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
		
		//IDLE
		KillFeed_SetKillIcon(npc.index, "pistol");
		npc.m_iState = 0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flGetClosestTargetTimeForAlly = 0.0;
		npc.StartPathing();
		npc.m_flSpeed = 280.0;
		Is_a_Medic[npc.index] = true;
		npc.m_flArmorToGive = 25.0;
		npc.m_flExtraArmorResist = 0.75;
		npc.m_flLootTheEnemy = 0.0;
		
		//Maybe used for special waves
		static char countext[20][1024];
		int count = ExplodeString(data, ";", countext, sizeof(countext), sizeof(countext[]));
		for(int i = 0; i < count; i++)
		{
			if(i>=count)break;
			else if(StrContains(countext[i], "armor") != -1)
			{
				ReplaceString(countext[i], sizeof(countext[]), "armor", "");
				npc.m_flArmorToGive = StringToFloat(countext[i]);
			}
			else if(StrContains(countext[i], "resist") != -1)
			{
				ReplaceString(countext[i], sizeof(countext[]), "resist", "");
				npc.m_flExtraArmorResist = StringToFloat(countext[i]);
			}
		}
		
		int skin = 1;
		SetEntProp(npc.index, Prop_Send, "m_nSkin", skin);

		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_toolbox/c_toolbox.mdl");
		
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/fall2013_the_cuban_coverup/fall2013_the_cuban_coverup_engineer.mdl");

		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/engineer/sbox2014_trenchers_tunic/sbox2014_trenchers_tunic.mdl");

		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/engineer/dec19_provisions_cap/dec19_provisions_cap.mdl");

		npc.m_iWearable6 = npc.EquipItem("head", "models/workshop/player/items/engineer/sum26_standing_offer_style2/sum26_standing_offer_style2.mdl");
	
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable6, Prop_Send, "m_nSkin", skin);

		npc.m_iWearable4 = npc.EquipItemSeperate("models/buildables/dispenser_light.mdl",_,1,1.5,_,true);
		SetEntityRenderColor(npc.m_iWearable4, 100, 100, 100, 255);
		SetVariantString("!activator");
		AcceptEntityInput(npc.m_iWearable4, "SetParent", npc.index);
		SetVariantString("flag");
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
		AcceptEntityInput(npc.m_iWearable4, "SetParentAttachmentMaintainOffset"); 
		MakeObjectIntangeable(npc.m_iWearable4);
		return npc;
	}
}

void VestaAmmoEffect(int entity, float range)
{
	float ProjectileLoc[3];
	Vestan_Ammo_Supplier npc1 = view_as<Vestan_Ammo_Supplier>(entity);
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", ProjectileLoc);
	spawnRing_Vectors(ProjectileLoc, 1.0, 0.0, 0.0, 10.0, "materials/sprites/laserbeam.vmt", 125, 125, 125, 150, 1, 0.5, 5.0, 8.0, 3, range * 2.0);	
	npc1.PlayHealSound();
}

static void Vestan_Ammo_Supplier_ClotThink(int iNPC)
{
	Vestan_Ammo_Supplier npc = view_as<Vestan_Ammo_Supplier>(iNPC);
	if(npc.m_flNextRangedAttackHappening < GetGameTime(npc.index))
	{
		npc.m_flNextRangedAttackHappening = GetGameTime(npc.index) + 2.0;
		VestaAmmoEffect(npc.index, 200.0);
	}
	if(npc.m_flNextDelayTime > GetGameTime(npc.index))
	{
		return;
	}
	npc.m_flNextDelayTime = GetGameTime(npc.index) + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_MP_GESTURE_FLINCH_CHEST", false);
		npc.m_blPlayHurtAnimation = false;
		npc.PlayHurtSound();
	}
	
	if(npc.m_flNextThinkTime > GetGameTime(npc.index))
		return;
	npc.m_flNextThinkTime = GetGameTime(npc.index) + 0.1;
	
	if(GetGameTime(npc.index) > npc.m_flLootTheEnemy)
		npc.m_bAllowBackWalking = false;
	
	if(!IsValidEnemy(npc.index, npc.m_iTarget)||npc.m_flGetClosestTargetTime < GetGameTime(npc.index))
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = GetGameTime(npc.index) + GetRandomRetargetTime();
	}
	if(!IsValidAlly(npc.index, npc.m_iTargetAlly)||npc.m_flGetClosestTargetTimeForAlly < GetGameTime(npc.index))
	{
		npc.m_iTargetAlly = GetClosestAlly(npc.index);
		npc.m_flGetClosestTargetTimeForAlly = GetGameTime(npc.index) + GetRandomRetargetTime();
	}
	
	if(IsValidEnemy(npc.index, npc.m_iTarget)||IsValidAlly(npc.index, npc.m_iTargetAlly))
	{
		float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
		switch(Vestan_Ammo_Supplier_Work(npc, GetGameTime(npc.index)))
		{
			case 0:
			{
				if(npc.m_iChanged_WalkCycle != 0)
				{
					npc.StartPathing();
					npc.m_bisWalking = true;
					npc.SetActivity("ACT_MP_RUN_BUILDING");
					npc.m_flSpeed = 280.0;
					npc.m_iChanged_WalkCycle = 0;
				}
				WorldSpaceCenter(npc.m_iTargetAlly, vecTarget);
				flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
				if(flDistanceToTarget < npc.GetLeadRadius())
				{
					float vPredictedPos[3]; PredictSubjectPosition(npc, npc.m_iTargetAlly,_,_, vPredictedPos);
					npc.SetGoalVector(vPredictedPos);
				}
				else
					npc.SetGoalEntity(npc.m_iTargetAlly);
			}
			case 1:
			{
				if(npc.m_iChanged_WalkCycle != 1)
				{
					npc.StopPathing();
					npc.m_bisWalking = false;
					npc.SetActivity("ACT_MP_RUN_BUILDING");
					npc.m_flSpeed = 0.0;
					npc.m_iChanged_WalkCycle = 1;
				}
			}
			case 2:
			{
				if(npc.m_iChanged_WalkCycle != 2)
				{
					npc.StartPathing();
					npc.m_bisWalking = true;
					npc.SetActivity("ACT_MP_RUN_BUILDING");
					npc.m_flSpeed = 280.0;
					npc.m_iChanged_WalkCycle = 2;
				}
				if(flDistanceToTarget < npc.GetLeadRadius())
				{
					float vPredictedPos[3]; PredictSubjectPosition(npc, npc.m_iTarget,_,_, vPredictedPos);
					npc.SetGoalVector(vPredictedPos);
				}
				else
					npc.SetGoalEntity(npc.m_iTarget);
			}
		}
	}
	if(npc.m_flNextRangedAttack < GetGameTime(npc.index))
	{
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 2.00;
		for(int i; i < i_MaxcountNpcTotal; i++)
		{
			int entity = EntRefToEntIndexFast(i_ObjectsNpcsTotal[i]);
			if(entity != npc.index && entity != INVALID_ENT_REFERENCE && IsValidAlly(npc.index, entity))
			{
				float vecTarget2[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget2);
				float VecSelfNpc2[3]; WorldSpaceCenter(npc.index, VecSelfNpc2);
				WorldSpaceCenter(entity, vecTarget2);
				if(GetVectorDistance(vecTarget2, VecSelfNpc2, true) < 200.0 * 200.0)
					i_GunAmmo[client] += 1;
			}
		}
	}
}

static int Vestan_Ammo_Supplier_Work(Vestan_Ammo_Supplier npc, float gameTime)
{
	//Ranged units will behave differently.
	//Get the closest visible target via distance checks, not via pathing check.
	float vecTarget[3];
	float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
	int GetClosestEnemyToAttack = GetClosestTarget(npc.index, .CanSee=true);
	if(IsValidEnemy(npc.index,GetClosestEnemyToAttack))
	{
		if(gameTime > npc.m_flNextMeleeAttack)
		{
			if(npc.m_flAttackHappens)
			{
				if(npc.m_flAttackHappens < gameTime)
				{
					npc.m_flAttackHappens = 0.0;
					
					Handle swingTrace;
					float VecEnemy[3]; WorldSpaceCenter(npc.m_iTarget, VecEnemy);
					npc.FaceTowards(VecEnemy, 15000.0);
					if(npc.DoSwingTrace(swingTrace, npc.m_iTarget)) //Big range, but dont ignore buildings if somehow this doesnt count as a raid to be sure.
					{
									
						target = TR_GetEntityIndex(swingTrace);	
						
						float vecHit[3];
						TR_GetEndPosition(vecHit, swingTrace);
						
						if(IsValidEnemy(npc.index, target))
						{
							float damageDealt = 20.0;
							if(ShouldNpcDealBonusDamage(target))
								damageDealt *= 1.5;

							SDKHooks_TakeDamage(target, npc.index, npc.index, damageDealt, DMG_CLUB, -1, _, vecHit);

							// Hit sound
							npc.PlayMeleeHitSound();
						} 
					}
					delete swingTrace;
				}
			}

			if(gameTime > npc.m_flNextMeleeAttack)
			{
				if(distance < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED))
				{
					int Enemy_I_See;
										
					Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
							
					if(IsValidEnemy(npc.index, Enemy_I_See))
					{
						npc.m_iTarget = Enemy_I_See;
						npc.PlayMeleeSound();
						npc.AddGesture("ACT_MP_THROW");
								
						npc.m_flAttackHappens = gameTime + 0.15;
						npc.m_flDoingAnimation = gameTime + 0.15;
						npc.m_flNextMeleeAttack = gameTime + 1.5;
					}
				}
			}
		}
	}
	if(IsValidAlly(npc.index, npc.m_iTargetAlly))
	{
		WorldSpaceCenter(npc.m_iTargetAlly, vecTarget);
		return (GetVectorDistance(vecTarget, VecSelfNpc, true) > (68.0*68.0) ? 0 : 1);
	}
	else if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		WorldSpaceCenter(npc.m_iTarget, vecTarget);
		return (GetVectorDistance(vecTarget, VecSelfNpc, true) > (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 6.0) && Can_I_See_Enemy_Only(npc.index, npc.m_iTarget)) ? 2 : 1;
	}
	else
		return 1;
}

static Action Vestan_Ammo_Supplier_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	Vestan_Ammo_Supplier npc = view_as<Vestan_Ammo_Supplier>(victim);
	if(attacker <= 0)
		return Plugin_Continue;
		
	if (npc.m_flHeadshotCooldown < GetGameTime(npc.index))
	{
		npc.m_flHeadshotCooldown = GetGameTime(npc.index) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

static void Vestan_Ammo_Supplier_NPCDeath(int entity)
{
	Vestan_Ammo_Supplier npc = view_as<Vestan_Ammo_Supplier>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();	
	
	if(IsValidEntity(npc.m_iWearable8))
		RemoveEntity(npc.m_iWearable8);
	if(IsValidEntity(npc.m_iWearable7))
		RemoveEntity(npc.m_iWearable7);
	if(IsValidEntity(npc.m_iWearable6))
		RemoveEntity(npc.m_iWearable6);
	if(IsValidEntity(npc.m_iWearable5))
		RemoveEntity(npc.m_iWearable5);
	if(IsValidEntity(npc.m_iWearable4))
		RemoveEntity(npc.m_iWearable4);
	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);
	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
}