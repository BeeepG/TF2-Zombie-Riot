#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] = {
	"vo/demoman_negativevocalization01.mp3",
	"vo/demoman_negativevocalization02.mp3",
	"vo/demoman_negativevocalization03.mp3",
	"vo/demoman_negativevocalization04.mp3",
	"vo/demoman_negativevocalization05.mp3",
	"vo/demoman_negativevocalization06.mp3",
};

static const char g_HurtSounds[][] = {
	"vo/demoman_gibberish01.mp3",
	"vo/demoman_gibberish02.mp3",
	"vo/demoman_gibberish03.mp3",
	"vo/demoman_gibberish04.mp3",
	"vo/demoman_gibberish05.mp3",
	"vo/demoman_gibberish06.mp3",
	"vo/demoman_gibberish07.mp3",
	"vo/demoman_gibberish08.mp3",
	"vo/demoman_gibberish09.mp3",
	"vo/demoman_gibberish10.mp3",
	"vo/demoman_gibberish11.mp3",
	"vo/demoman_gibberish12.mp3",
	"vo/demoman_gibberish13.mp3",
};

static const char g_IdleAlertedSounds[][] = {
	"vo/demoman_gibberish01.mp3",
	"vo/demoman_gibberish02.mp3",
	"vo/demoman_gibberish03.mp3",
	"vo/demoman_gibberish04.mp3",
	"vo/demoman_gibberish05.mp3",
	"vo/demoman_gibberish06.mp3",
	"vo/demoman_gibberish07.mp3",
	"vo/demoman_gibberish08.mp3",
	"vo/demoman_gibberish09.mp3",
	"vo/demoman_gibberish10.mp3",
	"vo/demoman_gibberish11.mp3",
	"vo/demoman_gibberish12.mp3",
	"vo/demoman_gibberish13.mp3",
};

static const char g_MeleeAttackSounds[][] = {
	"weapons/pickaxe_swing1.wav",
	"weapons/pickaxe_swing2.wav",
	"weapons/pickaxe_swing3.wav"
};

static const char g_ChugSounds[][] = {
	"vo/taunts/engy/eng_guzzle_02.mp3",
};

static const char g_LaughSounds[][] = {
	"vo/demoman_laughhappy01.mp3",
	"vo/demoman_laughhappy02.mp3",
};

static const char g_MeleeHitSounds[][] = {
	"weapons/cbar_hit1.wav",
	"weapons/cbar_hit2.wav"
};

void Vestan_Alcoholic_OnMapStart_NPC()
{
	for (int i = 0; i < (sizeof(g_DeathSounds));	   i++) { PrecacheSound(g_DeathSounds[i]);	   }
	for (int i = 0; i < (sizeof(g_HurtSounds));		i++) { PrecacheSound(g_HurtSounds[i]);		}
	for (int i = 0; i < (sizeof(g_ChugSounds));		i++) { PrecacheSound(g_ChugSounds[i]);		}
	for (int i = 0; i < (sizeof(g_LaughSounds));		i++) { PrecacheSound(g_LaughSounds[i]);		}
	for (int i = 0; i < (sizeof(g_IdleAlertedSounds)); i++) { PrecacheSound(g_IdleAlertedSounds[i]); }
	for (int i = 0; i < (sizeof(g_MeleeAttackSounds)); i++) { PrecacheSound(g_MeleeAttackSounds[i]); }
	for (int i = 0; i < (sizeof(g_MeleeHitSounds)); i++) { PrecacheSound(g_MeleeHitSounds[i]); }
	PrecacheModel("models/player/demo.mdl");
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Alcoholic");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_alcoholic");
	strcopy(data.Icon, sizeof(data.Icon), "demo");
	data.IconCustom = false;
	data.Flags = 0;
	data.Category = Type_Vesta;
	data.Func = ClotSummon;
	NPC_Add(data);
}


static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team,  const char[] data)
{
	return Vestan_Alcoholic(vecPos, vecAng, team, data);
}
methodmap Vestan_Alcoholic < CClotBody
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
			
		this.m_flNextHurtSound = GetGameTime(this.index) + 0.4;
		
		EmitSoundToAll(g_HurtSounds[GetRandomInt(0, sizeof(g_HurtSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
		
	}
	
	public void PlayDeathSound() 
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	public void PlayMeleeHitSound() 
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);

	}

	public void PlayDrinkSound() 
	{
		EmitSoundToAll(g_ChugSounds[GetRandomInt(0, sizeof(g_ChugSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 125);
	}
	public void PlayLaughSound() 
	{
		EmitSoundToAll(g_LaughSounds[GetRandomInt(0, sizeof(g_LaughSounds) - 1)], this.index, SNDCHAN_STATIC, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	property float m_flAbilityDuration
	{
		public get()							{ return fl_AbilityOrAttack[this.index][6]; }
		public set(float TempValueForProperty) 	{ fl_AbilityOrAttack[this.index][6] = TempValueForProperty; }
	}
	
	public Vestan_Alcoholic(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		Vestan_Alcoholic npc = view_as<Vestan_Alcoholic>(CClotBody(vecPos, vecAng, "models/player/demo.mdl", "1.0", "5000", ally));
		
		i_NpcWeight[npc.index] = 1;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		
		int iActivity = npc.LookupActivity("ACT_MP_RUN_MELEE");
		if(iActivity > 0) npc.StartActivity(iActivity);
		
		npc.m_flNextMeleeAttack = 0.0;
        npc.m_flNextRangedAttack = GetGameTime(npc.index) + 1.5;
		npc.m_flRangedSpecialDelay = 1.0;
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;	
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;

        npc.m_iMaxAmmo = 4;

		func_NPCDeath[npc.index] = view_as<Function>(Vestan_Alcoholic_NPCDeath);
		func_NPCOnTakeDamage[npc.index] = view_as<Function>(Vestan_Alcoholic_OnTakeDamage);
		func_NPCThink[npc.index] = view_as<Function>(Vestan_Alcoholic_ClotThink);
		
		if(StrContains(data, "maxclip") != -1)
		{
			char buffers[3][64];
			ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
			ReplaceString(buffers[0], 64, "maxclip", "");
			npc.m_iMaxAmmo = StringToInt(buffers[0]);
		}
		npc.m_iAmmo = npc.m_iMaxAmmo;

        ApplyStatusEffect(npc.index, npc.index, "Ammo_TM Visualization", 999.0);
		
		npc.StartPathing();
		npc.m_flSpeed = 200.0;
		
		int skin = 1;
		SetEntProp(npc.index, Prop_Send, "m_nSkin", skin);
	

		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_scotland_shard/c_scotland_shard.mdl");
		
		npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/all_class/sum24_brand_loyalist/sum24_brand_loyalist_demo.mdl");

		npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/demo/robo_demo_chest/robo_demo_chest.mdl");

		npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/demo/dec24_mine_sweepers/dec24_mine_sweepers.mdl");

		npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/demo/hwn2026_vances_vest/hwn2026_vances_vest.mdl");

		SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
		SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);
		
		return npc;
	}
}

public void Vestan_Alcoholic_ClotThink(int iNPC)
{
	Vestan_Alcoholic npc = view_as<Vestan_Alcoholic>(iNPC);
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
	
	npc.m_flSpeed = 200.0 + (50.0 * npc.m_flRangedSpecialDelay);
	npc.m_flRangedArmor = 1.125 - (0.125 * npc.m_flRangedSpecialDelay);
	if(npc.m_flRangedArmor < 0.25)
	{
		npc.m_flRangedArmor = 0.25;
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

    if(npc.m_iAmmo > 0 && npc.m_flNextRangedAttack < GetGameTime(npc.index))
    {
        switch(npc.m_iState)
		{
			case 0:
			{
				int layer = npc.AddGestureViaSequence("layer_taunt_cheers_demo");
				if(layer != -1)
				{
					npc.SetLayerCycle(layer, 0.5);
					npc.SetLayerPlaybackRate(layer, 1.5);
				}
				npc.PlayDrinkSound();
				npc.m_flMeleeArmor = 0.25;
				npc.m_flRangedArmor = 0.25;	
				npc.StopPathing();
				npc.m_flNextMeleeAttack = GetGameTime(npc.index) + 99.99;
				npc.m_flAbilityDuration = GetGameTime(npc.index) + 1.0;
				npc.m_iState = 1;			
			}
			case 1:
			{
				if(npc.m_flAbilityDuration < GetGameTime(npc.index))
				{
					int layer = npc.FindGestureLayerBySequence(npc.LookupSequence("layer_taunt_cheers_demo"));
					if(layer != -1)
						npc.FastRemoveLayer(layer);//stop taunting you piece of shit
					
					int woohoo = npc.AddGestureViaSequence("layer_taunt_woohoo");
					if(woohoo != -1)
					{
						npc.SetLayerCycle(layer, 0.01);
						npc.SetLayerPlaybackRate(layer, 1.5);
					}
					npc.PlayLaughSound();
					npc.m_iState = 2;
					npc.m_flAbilityDuration = GetGameTime(npc.index) + 1.0;
					npc.m_flSpeed = 0.0;
				}		
			}
			case 2:
			{
				if(npc.m_flAbilityDuration < GetGameTime(npc.index))
				{
					int help = npc.FindGestureLayerBySequence(npc.LookupSequence("layer_taunt_woohoo"));
					if (help != -1)
						npc.FastRemoveLayer(help);//stop taunting you piece of shit
					npc.StartPathing();
					npc.m_iState = 0;
					npc.SetActivity("ACT_MP_RUN_MELEE");
					npc.m_flRangedSpecialDelay += 1.0;
					npc.m_iAmmo--;
					npc.m_flMeleeArmor = 1.0;
					npc.m_flRangedArmor = 1.0;	
					npc.m_flNextMeleeAttack = GetGameTime(npc.index) + 0.15;
					npc.m_flNextRangedAttack = GetGameTime(npc.index) + 3.5;
				}
			}
		}
    }

	if(npc.m_iAmmo <= 0)
	{
		if(IsValidEntity(npc.m_iWearable1))
			RemoveEntity(npc.m_iWearable1);
		npc.m_iWearable1 = npc.EquipItem("head", "models/weapons/c_models/c_picket/c_picket.mdl");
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
		Vestan_AlcoholicSelfDefense(npc,GetGameTime(npc.index), npc.m_iTarget, flDistanceToTarget); 
	}
	else
	{
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_iTarget = GetClosestTarget(npc.index);
	}
	npc.PlayIdleAlertSound();
}

public Action Vestan_Alcoholic_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	Vestan_Alcoholic npc = view_as<Vestan_Alcoholic>(victim);
		
	if(attacker <= 0)
		return Plugin_Continue;
		
	if (npc.m_flHeadshotCooldown < GetGameTime(npc.index))
	{
		npc.m_flHeadshotCooldown = GetGameTime(npc.index) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	
	return Plugin_Changed;
}

public void Vestan_Alcoholic_NPCDeath(int entity)
{
	Vestan_Alcoholic npc = view_as<Vestan_Alcoholic>(entity);
	if(!npc.m_bGib)
	{
		npc.PlayDeathSound();	
	}
		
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

void Vestan_AlcoholicSelfDefense(Vestan_Alcoholic npc, float gameTime, int target, float distance)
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
					float damageDealt = 50.0;
					if(ShouldNpcDealBonusDamage(target))
						damageDealt *= 1.5;
					damageDealt *= 0.5 * npc.m_flRangedSpecialDelay;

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
				npc.AddGesture("ACT_MP_ATTACK_STAND_MELEE");
						
				npc.m_flAttackHappens = gameTime + 0.15;
				npc.m_flDoingAnimation = gameTime + 0.15;
				npc.m_flNextMeleeAttack = gameTime + 0.75;
			}
		}
	}
}