#pragma semicolon 1
#pragma newdecls required

static int NPCId;

static const char g_SliceAttackSounds[] = "weapons/knife_swing.wav";
static const char g_SliceHitSounds[] = "npc/scanner/scanner_electric1.wav";
static const char g_HealSound[] = "items/smallmedkit1.wav";

static const char g_MeleeAttackSounds[][] = {
	"weapons/demo_sword_swing1.wav",
	"weapons/demo_sword_swing2.wav",
	"weapons/demo_sword_swing3.wav",
};

static const char g_MeleeHitSounds[][] = {
	"weapons/blade_slice_2.wav",
	"weapons/blade_slice_3.wav",
	"weapons/blade_slice_4.wav",
};

void Muhono_Follower_Setup()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Muhono");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_follower_muhono");
	strcopy(data.Icon, sizeof(data.Icon), "medic");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Hidden;
	data.Precache = ClotPrecache;
	data.Func = ClotSummon;
	NPCId = NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheSound(g_SliceAttackSounds);
	PrecacheSound(g_SliceHitSounds);
	PrecacheSound(g_HealSound);
	PrecacheModel("models/player/medic.mdl");
}


int Muhono_Follower_ID()
{
	return NPCId;
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3])
{
	return Muhono_Follower(vecPos, vecAng);
}

static Action Muhono_Follower_SpeechTimer(Handle timer, DataPack pack)
{
	pack.Reset();
	int entity = EntRefToEntIndex(pack.ReadCell());
	if(entity != -1)
	{
		char speechtext[128], endingtextscroll[10];
		pack.ReadString(speechtext, sizeof(speechtext));
		pack.ReadString(endingtextscroll, sizeof(endingtextscroll));
		view_as<Muhono_Follower>(entity).Speech(speechtext, endingtextscroll);
	}
	return Plugin_Stop;
}

methodmap Muhono_Follower < CClotBody
{
	public void SpeechTalk(int client)
	{
		if(this.m_flNextIdleSound > GetGameTime(this.index))
			return;
		
		if(GetEntityFlags(client) & FL_FROZEN)
			return;

		switch(GetURandomInt() % 4)
		{
			case 0:
			{
				this.Speech("Get me a beer son.");	
			}
			case 1:
			{
				this.Speech("Get me a beer son.");	
			}
			case 3:
			{
				this.Speech("Get me a beer son.");	
			}
			case 4:
			{
				this.Speech("Get me a beer son.");	
			}
		}
		
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(24.0, 48.0);
	}
	public void SpeechRevive()
	{
		if((this.m_flNextIdleSound + 14.0) > GetGameTime(this.index))
			return;
		
		switch(GetURandomInt() % 3)
		{
			case 0:
			{
				this.Speech("Taking a nap Princess?");	
			}
			case 1:
			{
				this.Speech("Stop whining and grab me my beer");	
			}
			case 2:
			{
				this.Speech("Don't mind me chugging down a beer while patching you up");	
			}
		}

		this.m_flNextIdleSound = GetGameTime(this.index) + 35.0;
	}
	public void SpeechDelay(float time, const char[] speechtext, const char[] endingtextscroll = "")
	{
		DataPack pack;
		CreateDataTimer(time, Muhono_Follower_SpeechTimer, pack, TIMER_FLAG_NO_MAPCHANGE);
		pack.WriteCell(EntIndexToEntRef(this.index));
		pack.WriteString(speechtext);
		pack.WriteString(endingtextscroll);
	}
	public void Speech(const char[] speechtext, const char[] endingtextscroll = "")
	{
		static int color[4] = {255, 200, 255, 255};
		NpcSpeechBubble(this.index, speechtext, 5, color, {0.0,0.0,100.0}, endingtextscroll);
	}
	public void PlaySliceSound()
	{
		EmitSoundToAll(g_SliceAttackSounds, this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_AUTO, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayMeleeHitSound() 
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_STATIC, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);

	}
	
	public Muhono_Follower(float vecPos[3], float vecAng[3])
	{
		Muhono_Follower npc = view_as<Muhono_Follower>(CClotBody(vecPos, vecAng, "models/player/medic.mdl", "1.0", "50000", TFTeam_Red, true, false));
		
		i_NpcWeight[npc.index] = 4;
		npc.SetActivity("ACT_MP_RUN_MELEE");
		KillFeed_SetKillIcon(npc.index, "short_circuit");
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;

		func_NPCDeath[npc.index] = ClotDeath;
		func_NPCThink[npc.index] = ClotThink;
		b_NpcIsInvulnerable[npc.index] = true; //Special huds for invul targets
		
		npc.m_flSpeed = 320.0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flNextMeleeAttack = 0.0;
		npc.m_flNextRangedAttack = 30.0;
		npc.m_flAttackHappens = 0.0;
		npc.Anger = false;

		SetEntPropString(npc.index, Prop_Data, "m_iName", "blue_goggles");
		
		/*
			Cosmetics
		*/

		int skin = 0;
		SetEntProp(npc.index, Prop_Send, "m_nSkin", skin);
		
		npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_uberneedle/c_uberneedle.mdl");
		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/xms2013_jacket/xms2013_jacket_medic.mdl");
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
		npc.m_iWearable3 = npc.EquipItem("head", "models/player/items/medic/hwn_medic_misc1.mdl");
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/medic/hwn2016_surgeons_sidearms/hwn2016_surgeons_sidearms.mdl");
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/medic/short2014_medic_messenger_bag/short2014_medic_messenger_bag.mdl");
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);
		npc.m_iWearable6 = npc.EquipItem("head", "models/workshop_partner/player/items/medic/shogun_geishahair/shogun_geishahair.mdl");


		SetVariantInt(3);
		AcceptEntityInput(npc.index, "SetBodyGroup");

		npc.m_flNextIdleSound = GetGameTime(npc.index) + 60.0;
		//npc.Speech("Thanks for helping me.");
		
		return npc;
	}
}

static void ClotThink(int iNPC)
{
	Muhono_Follower npc = view_as<Muhono_Follower>(iNPC);

	float gameTime = GetGameTime(npc.index);
	if(npc.m_flNextDelayTime > gameTime)
		return;
	
	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.Update();
	
	if(npc.m_flNextThinkTime > gameTime)
		return;
	
	npc.m_flNextThinkTime = gameTime + 0.1;

	int target = npc.m_iTarget;
	int ally = npc.m_iTargetWalkTo;

	if(i_Target[npc.index] != -1 && !IsValidEnemy(npc.index, target))
	{
		i_Target[npc.index] = -1;
		npc.m_flAttackHappens = 0.0;
	}
	
	if(i_Target[npc.index] == -1 || npc.m_flGetClosestTargetTime < gameTime)
	{
		target = GetClosestTarget(npc.index, _, 2000.0, true, _, _, _, true, 150.0, true, true);
		npc.m_iTarget = target;
		npc.m_flGetClosestTargetTime = gameTime + 1.0;

		ally = GetClosestAllyPlayerGreg(npc.index);
		if(!ally)
		{
			ally = GetClosestAllyPlayer(npc.index);
			npc.m_iTargetWalkTo = ally;
		}
	}

	float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
	if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		float vecTarget[3];WorldSpaceCenter(npc.m_iTarget, vecTarget);
		
		float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
		
		switch(Muhono_Follower_Work(npc, gameTime, flDistanceToTarget))
		{
			case 0:
			{
				if(npc.m_iChanged_WalkCycle != 0)
				{
					npc.StartPathing();
					npc.m_bisWalking = true;
					npc.SetActivity("ACT_MP_RUN_MELEE");
					npc.m_flSpeed = 330.0;
					npc.m_iChanged_WalkCycle = 0;
				}
				if(flDistanceToTarget < npc.GetLeadRadius())
				{
					float vPredictedPos[3]; PredictSubjectPosition(npc, npc.m_iTarget,_,_, vPredictedPos);
					npc.SetGoalVector(vPredictedPos);
				}
				else
					npc.SetGoalEntity(npc.m_iTarget);
			}
			case 1:
			{
				if(npc.m_iChanged_WalkCycle != 1)
				{
					npc.StopPathing();
					npc.m_bisWalking = false;
					npc.SetActivity("ACT_MP_STAND_MELEE");
					npc.m_flSpeed = 0.0;
					npc.m_iChanged_WalkCycle = 1;
				}
			}
		}
	}
	else
		npc.m_flGetClosestTargetTime=0.0;

	float vecSelf[3]; WorldSpaceCenter(npc.index, vecSelf);
	bool crouching;

	if(ally > 0)
	{
		float vecTarget[3]; WorldSpaceCenter(ally, vecTarget);
		float flDistanceToTarget = GetVectorDistance(vecTarget, vecSelf, true);

		if(/*b_BobsCuringHand[ally] &&*/ b_BobsCuringHand_Revived[ally] >= GREGPOINTS_REV_NEEDED && TeutonType[ally] == TEUTON_NONE && dieingstate[ally] > 0 
			&& !b_LeftForDead[ally])
		{
			//walk to client.
			if(flDistanceToTarget < 5000.0)
			{
				//slowly revive
				ReviveClientFromOrToEntity(ally, npc.index, 1);
				
				npc.SpeechRevive();
				npc.StopPathing();
				crouching = true;
			}
			else
			{
				// Run to ally target, ignore enemies
				npc.SetActivity("ACT_MP_RUN_MELEE");
				npc.SetGoalEntity(ally);
				npc.StartPathing();
				target = -1;
			}
		}
		else if(flDistanceToTarget < 25000.0)
		{
			// Close enough
			npc.StopPathing();
		}
		else
		{
			// Walk to ally target
			npc.SetGoalEntity(ally);
			npc.StartPathing();
		}

		if(target < 1)
			npc.SpeechTalk(ally);
	}
	else
	{
		// No ally target
		npc.StopPathing();
	}

	if(target > 0)
	{
		float vecTarget[3]; WorldSpaceCenter(target, vecTarget);
		
		Muhono_FollowerSelfDefense(view_as<Muhono_Follower>(npc), gameTime, target, GetVectorDistance(vecSelf, vecTarget, true));
	}
	else
	{
		npc.m_flAttackHappens = 0.0;
	}

	if(npc.m_bPathing)
	{
		npc.m_flSpeed = 320.0;
		npc.SetActivity("ACT_MP_RUN_MELEE");
	}
	else
	{
		npc.m_flSpeed = 1.0;

		if(crouching)
		{
			npc.SetActivity("ACT_MP_CROUCH_MELEE");
		}
		else
		{
			npc.SetActivity("ACT_MP_STAND_MELEE");
		}
	}
}

void Muhono_FollowerSelfDefense(Muhono_Follower npc, float gameTime, int target, float distance)
{
	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens < gameTime)
		{
			npc.m_flAttackHappens = 0.0;
			
			Handle swingTrace;
			float VecEnemy[3]; WorldSpaceCenter(npc.m_iTarget, VecEnemy);
			npc.FaceTowards(VecEnemy, 15000.0);
			if(npc.DoSwingTrace(swingTrace, npc.m_iTarget))
			{
				target = TR_GetEntityIndex(swingTrace);	
				
				float vecHit[3];
				TR_GetEndPosition(vecHit, swingTrace);
				
				if(IsValidEnemy(npc.index, target))
				{
					float damageDealt = 75.0;
					SDKHooks_TakeDamage(target, npc.index, npc.index, damageDealt, DMG_CLUB, -1, _, vecHit);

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
				npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
						
				npc.m_flAttackHappens = gameTime + 0.25;
				npc.m_flDoingAnimation = gameTime + 0.25;
				npc.m_flNextMeleeAttack = gameTime + 0.85;
			}
		}
	}
}

static void ClotDeath(int entity)
{
	Muhono_Follower npc = view_as<Muhono_Follower>(entity);

	ExpidonsaRemoveEffects(entity);
	
	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
	
	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);
	
	if(IsValidEntity(npc.m_iWearable3))
		RemoveEntity(npc.m_iWearable3);
	
	if(IsValidEntity(npc.m_iWearable4))
		RemoveEntity(npc.m_iWearable4);
	
	if(IsValidEntity(npc.m_iWearable5))
		RemoveEntity(npc.m_iWearable5);
	
	if(IsValidEntity(npc.m_iWearable6))
		RemoveEntity(npc.m_iWearable6);
}

static int Muhono_Follower_Work(Muhono_Follower npc, float gameTime, float distance)
{
	if(distance < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 8.0) || npc.m_flAttackHappenswillhappen)
	{
		if(npc.m_flNextRangedAttack < gameTime)
		{
			if(!npc.m_flAttackHappenswillhappen)
			{
				npc.AddGesture("ACT_MP_THROW");
				npc.PlaySliceSound();
				npc.m_flAttackHappens = gameTime+0.4;
				npc.m_flAttackHappens_bullshit = gameTime+0.54;
				npc.m_flAttackHappenswillhappen = true;
			}
			if(npc.m_flAttackHappens < gameTime && npc.m_flAttackHappens_bullshit >= gameTime && npc.m_flAttackHappenswillhappen)
			{
				float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
				npc.FaceTowards(vecTarget, 20000.0);
				TestAirSlice(npc.index, npc.m_iTarget, 100.0, 50.0, 125, 125, 255, 250.0, 6, 1000.0, "flaregun_trail_blue");
				npc.m_flNextRangedAttack = gameTime + 5.0;
				npc.m_flAttackHappenswillhappen = false;
			}
			else if(npc.m_flAttackHappens_bullshit < gameTime && npc.m_flAttackHappenswillhappen)
			{
				npc.m_flAttackHappenswillhappen = false;
				npc.m_flNextRangedAttack = gameTime + 5.0;
			}
		}
	}
	return ((!Can_I_See_Ally(npc.index, npc.m_iTarget) || distance > NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED*3.7) ? 0 : 1);
}
	
static void TestAirSlice(int iNpc, int target, float damage, float heal, int red, int green, int blue, float fatness,
int MaxJoints, float speed, char[] Particle, bool Vertical = false)
{
	int EntityMasterMainIndex = -1;

	for(int TryFindMasterIndex = 0; TryFindMasterIndex < MAX_SLICES_ALLOWED; TryFindMasterIndex ++)
	{
		if(!CurrentSliceIndexAviable[TryFindMasterIndex])
		{
			EntityMasterMainIndex = TryFindMasterIndex;
			CurrentSliceIndexAviable[TryFindMasterIndex] = true;
			break;
		}
	}
	if(EntityMasterMainIndex == -1)
	{
		//somehow no master index was found, cancel.
		return;
	}
	//Reset hits
	for(int Loop = 0; Loop < MAXENTITIES; Loop ++)
	{
		TargetsHitNemal[EntityMasterMainIndex][Loop] = false;
	}

	//First we get the angle between the two entities.
	float vecSelf[3]; 	WorldSpaceCenter(iNpc, vecSelf );
	float VecTarget[3]; WorldSpaceCenter(target, VecTarget );
	if(Vertical)
	{
		GetEntPropVector(iNpc, Prop_Data, "m_vecAbsOrigin", vecSelf);
		vecSelf[2] += 10.0;
		GetEntPropVector(target, Prop_Data, "m_vecAbsOrigin", VecTarget);
		VecTarget[2] = vecSelf[2];
	}
	
	float TempAng[3];
	float AngleFromSelf[3];

	MakeVectorFromPoints(vecSelf, VecTarget, TempAng);
	GetVectorAngles(TempAng, AngleFromSelf);
	int MasterEntityIndex = Wand_Projectile_Spawn(iNpc, speed, 0.0, 0.0, -1, -1, "", AngleFromSelf,_,vecSelf);
	SetEntProp(MasterEntityIndex, Prop_Send, "m_usSolidFlags", 12); 
	WandProjectile_ApplyFunctionToEntity(MasterEntityIndex, NemalSlicerTouchOverall);
	
	if(MaxJoints <= 2)
		MaxJoints = 2;

	float AddedOffsetEachLoop;
	float AddedOffsetEachLoopBack;

	float FatnessHalf = fatness / 2.0;

	AddedOffsetEachLoop = fatness / float(MaxJoints);
	AddedOffsetEachLoopBack = FatnessHalf / float(MaxJoints);
	
	float tmp[3];
	float actualBeamOffset[3];
	if(!Vertical)
	{
		tmp[0] = -(FatnessHalf / 2.0);
		tmp[1] = -(fatness / 2.0);
		tmp[1] += (AddedOffsetEachLoop / 2.0);
		tmp[2] = 0.0;
	}
	else
	{
		tmp[0] = -(FatnessHalf / 2.0);
		tmp[2] = -(fatness / 2.0);
		tmp[2] += (AddedOffsetEachLoop / 2.0);
		tmp[1] = 0.0;	
	}
	VectorRotate(tmp, AngleFromSelf, actualBeamOffset);
	actualBeamOffset[2] = 0.0;
	vecSelf[0] += actualBeamOffset[0];
	vecSelf[1] += actualBeamOffset[1];
	vecSelf[2] += actualBeamOffset[2];
	float OverridePosOfSpawned[3];
	OverridePosOfSpawned = vecSelf;

	int PreviousProjectile;
	for(int RepeatJoint = 0; RepeatJoint < MaxJoints; RepeatJoint ++)
	{
		int SitatuionCalcDo = NemalSutationSliceHelp(RepeatJoint, MaxJoints -1);
		int projectile;
		if(RepeatJoint == 0 || (RepeatJoint + 1) == MaxJoints)
			projectile= Wand_Projectile_Spawn(iNpc, speed, 0.0, damage, -1, -1, Particle, AngleFromSelf,_,OverridePosOfSpawned);
		else
			projectile= Wand_Projectile_Spawn(iNpc, speed, 0.0, damage, -1, -1, "", AngleFromSelf,_,OverridePosOfSpawned);
			
		EntityBelongsToMasterIndex[projectile] = EntityMasterMainIndex;
		fl_Charge_delay[projectile] = heal;
		
		if(!Vertical)
		{
			switch(SitatuionCalcDo)
			{
				case 3:
				{
					tmp[0] = 0.0;
				}
				case 2:
					tmp[0] = -AddedOffsetEachLoopBack; //start off half way to the other side
				case 1:
					tmp[0] = AddedOffsetEachLoopBack; //start off half way to the other side
			}
			tmp[1] = AddedOffsetEachLoop;
			tmp[2] = 0.0;
		}
		else
		{
			
			switch(SitatuionCalcDo)
			{
				case 3:
				{
					tmp[0] = 0.0;
				}
				case 2:
					tmp[0] = -AddedOffsetEachLoopBack;
				case 1:
					tmp[0] = AddedOffsetEachLoopBack;
			}
			tmp[2] = AddedOffsetEachLoop;
			tmp[1] = 0.0;
		}
		VectorRotate(tmp, AngleFromSelf, actualBeamOffset);
		if(!Vertical)
		{
			actualBeamOffset[2] = 0.0;
		}
		OverridePosOfSpawned[0] += actualBeamOffset[0];
		OverridePosOfSpawned[1] += actualBeamOffset[1];
		OverridePosOfSpawned[2] += actualBeamOffset[2];
		int laser = projectile;
		float LaserFatnessCalc;
		float LaserFatnessCalcNext;
		float DefaultFatnessLaser = 20.0;
		if(Vertical)
			DefaultFatnessLaser = 40.0;
			
		float PercentageRepeatDo;
		switch(SitatuionCalcDo)
		{
			case 1, 2:
			{
				PercentageRepeatDo = float(RepeatJoint) / (MaxJoints);
				if(PercentageRepeatDo > 0.5)
				{
					PercentageRepeatDo = float(RepeatJoint - 1) / (MaxJoints);
					PercentageRepeatDo *= -1.0;
					PercentageRepeatDo += 1.0;
				}
				LaserFatnessCalc = PercentageRepeatDo * DefaultFatnessLaser;
			}
			case 3:
			{
				PercentageRepeatDo = 0.5;
				LaserFatnessCalc = PercentageRepeatDo * DefaultFatnessLaser;
			}
		}
		SitatuionCalcDo = NemalSutationSliceHelp((RepeatJoint), (MaxJoints -1));
		switch(SitatuionCalcDo)
		{
			case 1, 2:
			{
				PercentageRepeatDo = float(RepeatJoint + 1) / (MaxJoints);
				if(PercentageRepeatDo > 0.5)
				{
					PercentageRepeatDo = float(RepeatJoint) / (MaxJoints);
					PercentageRepeatDo *= -1.0;
					PercentageRepeatDo += 1.0;
				}
				LaserFatnessCalcNext = PercentageRepeatDo * DefaultFatnessLaser;
			}
			case 3:
			{
				PercentageRepeatDo = 0.5;
				LaserFatnessCalcNext = PercentageRepeatDo * DefaultFatnessLaser;
			}
		}
		
		if(IsValidEntity(PreviousProjectile))
		{
			if(!Vertical)
				laser = ConnectWithBeam(projectile, PreviousProjectile, red, green, blue, LaserFatnessCalcNext, LaserFatnessCalc, 1.0);
			else
				laser = ConnectWithBeam(projectile, PreviousProjectile, red, green, blue, LaserFatnessCalcNext, LaserFatnessCalc, 1.5, "materials/sprites/combineball_trail_black_1.vmt");
		}
		DataPack pack = new DataPack();
		SetEntityMoveType(projectile, MOVETYPE_NOCLIP);
		PreviousProjectile = projectile;
		pack.WriteCell(EntIndexToEntRef(projectile));
		pack.WriteCell(EntIndexToEntRef(laser));
		RequestFrames(Mylnar_DeleteLaserAndParticle, 300, pack);
		
		DataPack pack2;
		CreateDataTimer(0.1, Timer_TestProjectileHitDetect, pack2, TIMER_REPEAT);
		pack2.WriteCell(EntIndexToEntRef(MasterEntityIndex));
		pack2.WriteCell(EntIndexToEntRef(laser));
		pack2.WriteCell(EntIndexToEntRef(projectile));
		pack2.WriteFloat(OverridePosOfSpawned[0]);
		pack2.WriteFloat(OverridePosOfSpawned[1]);
		pack2.WriteFloat(OverridePosOfSpawned[2]);
		pack2.WriteCell(EntityMasterMainIndex);
		
	}
}

static Action Timer_TestProjectileHitDetect(Handle timer, DataPack pack)
{
	pack.Reset();
	int MasterProjEntity = EntRefToEntIndex(pack.ReadCell());
	int LaserEntity = EntRefToEntIndex(pack.ReadCell());
	int Projectile = EntRefToEntIndex(pack.ReadCell());
	if(!IsValidEntity(MasterProjEntity))
	{
		if(IsValidEntity(LaserEntity))
			RemoveEntity(LaserEntity);

		if(IsValidEntity(Projectile))
			RemoveEntity(Projectile);
	}
	float OldPositionGet[3];
	OldPositionGet[0] = pack.ReadFloat();
	OldPositionGet[1] = pack.ReadFloat();
	OldPositionGet[2] = pack.ReadFloat();
	int EntityMasterMainIndex = pack.ReadCell();
	if(IsValidEntity(Projectile))
	{
		//Get new abs origin
		float NewPos[3]; 
		GetEntPropVector(Projectile, Prop_Data, "m_vecAbsOrigin", NewPos);
		float hullMin[3] = {-5.0,-5.0,-5.0};
		float hullMax[3] = {5.0,5.0,5.0};
		Zero(DoDamageActiveHereNemal);
		Handle trace = TR_TraceHullFilterEx(OldPositionGet, NewPos, hullMin, hullMax, 1073741824, SliceDetectTargets, Projectile);
		delete trace;
		pack.Position--;
		pack.Position--;
		pack.Position--;
		pack.Position--;
		pack.Position--;
		pack.WriteFloat(NewPos[0]);
		pack.WriteFloat(NewPos[1]);
		pack.WriteFloat(NewPos[2]);
		static float angles[3];
		GetEntPropVector(Projectile, Prop_Send, "m_angRotation", angles);
		float vecForward[3];
		GetAngleVectors(angles, vecForward, NULL_VECTOR, NULL_VECTOR);
		int OwnerEntity = EntRefToEntIndex(i_WandOwner[Projectile]);
		if(IsValidEntity(OwnerEntity))
		{
			for(int Loop = 0; Loop < MAXENTITIES; Loop ++)
			{
				if(DoDamageActiveHereNemal[Loop])
				{
					static float Entity_Position[3];
					WorldSpaceCenter(Loop, Entity_Position);
					if(IsValidAlly(OwnerEntity, Loop))
					{
						if(GetEntProp(Loop, Prop_Data, "m_iHealth") < ReturnEntityMaxHealth(Loop))
						{
							HealEntityGlobal(OwnerEntity, Loop, fl_Charge_delay[Projectile], 1.0, 1.0);
							EmitSoundToAll(g_HealSound, Loop, SNDCHAN_AUTO, 75, _, 0.8, GetRandomInt(125,135));
						}
					}
					else
					{
						float Dmg_Force[3]; CalculateDamageForce(vecForward, 10000.0, Dmg_Force);
						EmitSoundToAll(g_SliceHitSounds, Loop, SNDCHAN_AUTO, 75, _, 0.8, GetRandomInt(125,135));
						SDKHooks_TakeDamage(Loop, OwnerEntity, OwnerEntity, f_WandDamage[Projectile], DMG_CLUB, -1, Dmg_Force, Entity_Position);
					}
				}
			}
		}
		return Plugin_Continue;
	}
	CurrentSliceIndexAviable[EntityMasterMainIndex] = false;
	return Plugin_Stop; 
}

static bool SliceDetectTargets(int enemy, int contentsMask, int projectile)
{
	if(IsValidEntity(enemy))
	{
		int OwnerEntity = EntRefToEntIndex(i_WandOwner[projectile]);
		if(IsValidEnemy(OwnerEntity, enemy, true, false) || IsValidAlly(OwnerEntity, enemy))
		{
			int MasterIndex = EntityBelongsToMasterIndex[projectile];
			if(!TargetsHitNemal[MasterIndex][enemy])
			{
				DoDamageActiveHereNemal[enemy] = true;
				TargetsHitNemal[MasterIndex][enemy] = true;
			}
		}
	}
	return false;
}