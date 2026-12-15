#pragma semicolon 1
#pragma newdecls required

static const char g_IdleAlertedSounds[][] = {
	")vo/medic_sf12_badmagic05.mp3",
	")vo/medic_sf12_badmagic06.mp3",
	")vo/medic_sf12_badmagic07.mp3",
	")vo/medic_sf12_badmagic08.mp3",
	")vo/medic_sf12_badmagic09.mp3",
	")vo/medic_sf12_badmagic12.mp3",
};

static const char g_ChargeReadySounds[][] = {
	"vo/medic_autochargeready01.mp3",
	"vo/medic_autochargeready02.mp3",
	"vo/medic_autochargeready03.mp3",
};

static const char g_MeleeAttackSounds[][] = {
	"weapons/knife_swing.wav"
};

static const char g_MeleeHitSounds[][] = {
	"weapons/ubersaw_hit1.wav",
	"weapons/ubersaw_hit2.wav",
	"weapons/ubersaw_hit3.wav",
	"weapons/ubersaw_hit4.wav",
};

void Vestan_Unlicensed_Doctor_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Unlicensed Doctor");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_unlicensed_doctor");
	strcopy(data.Icon, sizeof(data.Icon), "victoria_teslars"); 
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Vesta;
	data.Precache = ClotPrecache;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheSoundArray(g_DefaultMedic_DeathSounds);
	PrecacheSoundArray(g_DefaultMedic_HurtSounds);
	PrecacheSoundArray(g_IdleAlertedSounds);
	PrecacheSoundArray(g_MeleeHitSounds);
	PrecacheSoundArray(g_ChargeReadySounds);
	PrecacheSoundArray(g_MeleeAttackSounds);
	PrecacheModel("models/player/medic.mdl");
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int ally, const char[] data)
{
	return Vestan_Unlicensed_Doctor(vecPos, vecAng, ally, data);
}

methodmap Vestan_Unlicensed_Doctor < CClotBody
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
		EmitSoundToAll(g_DefaultMedic_HurtSounds[GetRandomInt(0, sizeof(g_DefaultMedic_HurtSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
		this.m_flNextHurtSound = GetGameTime(this.index) + 0.4;
	}
	public void PlayDeathSound() 
	{
		EmitSoundToAll(g_DefaultMedic_DeathSounds[GetRandomInt(0, sizeof(g_DefaultMedic_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeHitSound() 
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayAbilityReadySound() 
	{
		EmitSoundToAll(g_ChargeReadySounds[GetRandomInt(0, sizeof(g_ChargeReadySounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	property int i_Mode
	{
		public get()							{ return i_TimesSummoned[this.index]; }
		public set(int TempValueForProperty) 	{ i_TimesSummoned[this.index] = TempValueForProperty; }
	}
	
	public Vestan_Unlicensed_Doctor(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		Vestan_Unlicensed_Doctor npc = view_as<Vestan_Unlicensed_Doctor>(CClotBody(vecPos, vecAng, "models/player/medic.mdl", "1.0", "1000", ally));
		
		i_NpcWeight[npc.index] = 1;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		
		int iActivity = npc.LookupActivity("ACT_MP_RUN_MELEE_ALLCLASS");
		if(iActivity > 0) npc.StartActivity(iActivity);
		
		SetVariantInt(1);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;	
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
		
		func_NPCDeath[npc.index] = Vestan_Unlicensed_Doctor_NPCDeath;
		func_NPCOnTakeDamage[npc.index] = Vestan_Unlicensed_Doctor_OnTakeDamage;
		func_NPCThink[npc.index] = Vestan_Unlicensed_Doctor_ClotThink;
		
		//IDLE
		KillFeed_SetKillIcon(npc.index, "batsaber");
		npc.m_iState = 0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_flNextMeleeAttack = 0.0;
		npc.m_flAttackHappens = 0.0;
		npc.m_flAttackHappens_bullshit = 0.0;
		npc.m_flAttackHappenswillhappen = false;
		npc.m_flSpeed = 280.0;
		npc.StartPathing();

		npc.Anger = false;
		npc.m_iMaxAmmo = 1;

		if(StrContains(data, "maxclip") != -1)
		{
			char buffers[3][64];
			ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
			ReplaceString(buffers[0], 64, "maxclip", "");
			npc.m_iMaxAmmo = StringToInt(buffers[0]);
		}
		npc.m_iAmmo = npc.m_iMaxAmmo;
		ApplyStatusEffect(npc.index, npc.index, "Ammo_TM Visualization", 999.0);

		int skin = 1;
		SetEntProp(npc.index, Prop_Send, "m_nSkin", skin);

		if(StrContains(data, "doctor_sweet") != -1)
		{
			strcopy(c_NpcName[npc.index], sizeof(c_NpcName[]), "Doctor Sweet");
			npc.i_Mode = 2;

			npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_candy_cane/c_candy_cane.mdl");
			npc.m_iWearable2 = npc.EquipItem("head", "models/player/items/medic/hwn_medic_misc1.mdl");
			npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/medic/jul13_emergency_supplies/jul13_emergency_supplies.mdl");
			npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/medic/dec2014_surgeons_shako/dec2014_surgeons_shako.mdl");
			npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/medic/dec25_scrub_stompers/dec25_scrub_stompers.mdl");
			npc.m_iWearable6 = npc.EquipItem("head", "models/workshop/player/items/medic/hawaiian_shirt_s3/hawaiian_shirt_s3.mdl");
			
			SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable6, Prop_Send, "m_nSkin", skin);

			NpcColourCosmetic_ViaPaint(npc.m_iWearable6, 8289918);
			NpcColourCosmetic_ViaPaint(npc.m_iWearable4, 8289918);
		}
		else if(StrContains(data, "pocket_medicine") != -1)
		{
			strcopy(c_NpcName[npc.index], sizeof(c_NpcName[]), "Pocket Medicine");
			npc.i_Mode = 1;

			npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_uberneedle/c_uberneedle.mdl");
			npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/xms2013_soviet_stache/xms2013_soviet_stache_medic.mdl");
			npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/medic/sbox2014_fashionable_megalomaniac/sbox2014_fashionable_megalomaniac.mdl");
			npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/medic/hwn2016_surgeons_sidearms/hwn2016_surgeons_sidearms.mdl");
			npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/all_class/dec23_dapper_dickens_style2/dec23_dapper_dickens_style2_medic.mdl");
			npc.m_iWearable6 = npc.EquipItem("head", "models/workshop/player/items/medic/dec24_consiglieres_coverup_style2/dec24_consiglieres_coverup_style2.mdl");
			
			SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable6, Prop_Send, "m_nSkin", skin);

			NpcColourCosmetic_ViaPaint(npc.m_iWearable5, 8289918);
			NpcColourCosmetic_ViaPaint(npc.m_iWearable4, 8289918);
		}
		else
		{
			npc.i_Mode = 0;

			npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_uberneedle/c_uberneedle.mdl");
			npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/medic/sbox2014_medic_apron/sbox2014_medic_apron.mdl");
			npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/medic/dec18_misers_muttonchops/dec18_misers_muttonchops.mdl");
			npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/medic/dec24_checkered_past/dec24_checkered_past.mdl");
			npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/medic/dec2014_medic_unknown_mann/dec2014_medic_unknown_mann.mdl");
			
			
			SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);

			NpcColourCosmetic_ViaPaint(npc.m_iWearable3, 6901050);
			NpcColourCosmetic_ViaPaint(npc.m_iWearable4, 8289918);
		}

		return npc;
	}
}

static void Vestan_Unlicensed_Doctor_ClotThink(int iNPC)
{
	Vestan_Unlicensed_Doctor npc = view_as<Vestan_Unlicensed_Doctor>(iNPC);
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
	
	if(npc.Anger && npc.m_iAmmo > 0)
	{
		npc.PlayAbilityReadySound();
		npc.AddGesture("ACT_MP_GESTURE_VC_FISTPUMP_MELEE");
		npc.Anger = false;
	}
	
	if(npc.m_flNextThinkTime > GetGameTime(npc.index))
	{
		return;
	}
	npc.m_flNextThinkTime = GetGameTime(npc.index) + 0.1;

	if(npc.m_flGetClosestTargetTime < GetGameTime(npc.index))
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = GetGameTime(npc.index) + GetRandomRetargetTime();
	}
	
	if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget );
	
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
		if(flDistanceToTarget < npc.GetLeadRadius()) 
		{
			float vPredictedPos[3];
			PredictSubjectPosition(npc, npc.m_iTarget,_,_, vPredictedPos);
			npc.SetGoalVector(vPredictedPos);
		}
		else 
		{
			npc.SetGoalEntity(npc.m_iTarget);
		}
		Vestan_Unlicensed_Doctor_SelfDefense(npc,GetGameTime(npc.index), flDistanceToTarget); 
	}
	else
	{
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_iTarget = GetClosestTarget(npc.index);
	}
	npc.PlayIdleAlertSound();
}

static Action Vestan_Unlicensed_Doctor_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	Vestan_Unlicensed_Doctor npc = view_as<Vestan_Unlicensed_Doctor>(victim);
		
	if(attacker <= 0)
		return Plugin_Continue;
		
	if (npc.m_flHeadshotCooldown < GetGameTime(npc.index))
	{
		npc.m_flHeadshotCooldown = GetGameTime(npc.index) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	
	return Plugin_Changed;
}

static void Vestan_Unlicensed_Doctor_NPCDeath(int entity)
{
	Vestan_Unlicensed_Doctor npc = view_as<Vestan_Unlicensed_Doctor>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();	
	ExpidonsaRemoveEffects(entity);
	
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

static void Vestan_Unlicensed_Doctor_SelfDefense(Vestan_Unlicensed_Doctor npc, float gameTime, float distance)
{
	if(distance < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED || npc.m_flAttackHappenswillhappen)
	{
		if(npc.m_flNextMeleeAttack < gameTime)
		{
			if(!npc.m_flAttackHappenswillhappen)
			{
				npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE_ALLCLASS");
				npc.PlayMeleeSound();
				npc.m_flAttackHappens = gameTime+0.25;
				npc.m_flAttackHappens_bullshit = gameTime+0.39;
				npc.m_flAttackHappenswillhappen = true;
			}
			if(npc.m_flAttackHappens < gameTime && npc.m_flAttackHappens_bullshit >= gameTime && npc.m_flAttackHappenswillhappen)
			{
				Handle swingTrace;
				float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
				npc.FaceTowards(vecTarget, 20000.0);
				if(npc.DoSwingTrace(swingTrace, npc.m_iTarget))
				{
					int target = TR_GetEntityIndex(swingTrace);	
					
					float vecHit[3];
					TR_GetEndPosition(vecHit, swingTrace);
					
					if(IsValidEnemy(npc.index, target))
					{
						float damageDealt = 25.0;
						if(ShouldNpcDealBonusDamage(target))
							damageDealt*=2.0;
						SDKHooks_TakeDamage(target, npc.index, npc.index, damageDealt, DMG_CLUB, -1, _, vecHit);
						npc.PlayMeleeHitSound();
						if(npc.m_iAmmo >0)
						{
							float Healamount = 500.0;
							Healamount *= fl_Extra_Damage[npc.index];
							switch(npc.i_Mode)
							{
								case 0:
								{
									ExpidonsaGroupHeal(npc.index, 200.0, 3, Healamount * 0.75, 1.25, false);
								}
								case 1:
								{
									ExpidonsaGroupHeal(npc.index, 200.0, 4, Healamount, 1.25, false);
									HealEntityGlobal(npc.index, target, 4.0 * 5, 5.0); //heal the target and bleed them
									StartBleedingTimer(target, npc.index, 4.0, 5, -1, DMG_TRUEDAMAGE, 0);
								}
								case 2:
								{
									ExpidonsaGroupHeal(npc.index, 200.0, 5, Healamount * 1.25, 1.25, false, Doctor_Give_Buff);
								}
							}
							npc.m_iAmmo--;
							npc.Anger = true;
							DesertYadeamDoHealEffect(npc.index, 200.0);
						}
					} 
				}
				delete swingTrace;
				npc.m_flNextMeleeAttack = gameTime + 1.2;
				npc.m_flAttackHappenswillhappen = false;
			}
			else if(npc.m_flAttackHappens_bullshit < gameTime && npc.m_flAttackHappenswillhappen)
			{
				npc.m_flAttackHappenswillhappen = false;
				npc.m_flNextMeleeAttack = gameTime + 1.2;
			}
		}
	}
}


static void Doctor_Give_Buff(int entity, int victim)
{
	if(i_NpcIsABuilding[victim])
		return;
	ApplyStatusEffect(entity, victim, "Sugar Rush", 3.0);
}