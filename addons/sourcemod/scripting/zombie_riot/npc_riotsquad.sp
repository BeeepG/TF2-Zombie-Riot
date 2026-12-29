#pragma semicolon 1
#pragma newdecls required

static const char g_DeathSounds[][] = {
	"vo/medic_negativevocalization01.mp3",
	"vo/medic_negativevocalization02.mp3",
	"vo/medic_negativevocalization03.mp3",
	"vo/medic_negativevocalization04.mp3"
};

static const char g_HurtSounds[][] = {
	")vo/medic_painsharp01.mp3",
	")vo/medic_painsharp02.mp3",
	")vo/medic_painsharp03.mp3",
	")vo/medic_painsharp04.mp3"
};


static const char g_IdleAlertedSounds[][] = {
	"vo/taunts/medic_taunts05.mp3",
	"vo/taunts/medic_taunts06.mp3",
	"vo/taunts/medic_taunts12.mp3",
	"vo/taunts/medic_taunts14.mp3",
	"vo/taunts/medic_taunts15.mp3",
	")vo/medic_specialcompleted07.mp3",
	")vo/medic_specialcompleted08.mp3",
	")vo/medic_specialcompleted09.mp3",
	")vo/medic_specialcompleted10.mp3",
	")vo/medic_specialcompleted11.mp3",
	")vo/medic_specialcompleted12.mp3"
};

static const char g_ReloadSound[] = "weapons/ar2/npc_ar2_reload.wav";

static const char g_RangeAttackSounds[] = "weapons/capper_shoot.wav";

void Vestan_Hurtzauger_OnMapStart_NPC()
{
	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Hurtzauger");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_hurtzauger");
	strcopy(data.Icon, sizeof(data.Icon), "rifler");
	data.IconCustom = true;
	data.Flags = 0;
	data.Category = Type_Vesta;
	data.Precache = ClotPrecache;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static void ClotPrecache()
{
	PrecacheSoundArray(g_DeathSounds);
	PrecacheSoundArray(g_HurtSounds);
	PrecacheSoundArray(g_IdleAlertedSounds);
	PrecacheSound(g_RangeAttackSounds);
	PrecacheSound(g_ReloadSound);
	PrecacheModel("models/player/sniper.mdl");
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int ally, const char[] data)
{
	return Vestan_Hurtzauger(vecPos, vecAng, ally, data);
}

methodmap Vestan_Hurtzauger < CClotBody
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
	public void PlayRangeSound()
	{
		EmitSoundToAll(g_RangeAttackSounds, this.index, SNDCHAN_AUTO, 80, _, 0.3, GetRandomInt(80, 125));
	}
	public void PlayReloadSound() 
	{
		EmitSoundToAll(g_ReloadSound, this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME);
	}
	property int i_Mode
	{
		public get()							{ return i_TimesSummoned[this.index]; }
		public set(int TempValueForProperty) 	{ i_TimesSummoned[this.index] = TempValueForProperty; }
	}
	
	public Vestan_Hurtzauger(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		Vestan_Hurtzauger npc = view_as<Vestan_Hurtzauger>(CClotBody(vecPos, vecAng, "models/player/sniper.mdl", "1.0", "1000", ally));
		
		i_NpcWeight[npc.index] = 1;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		
		int iActivity = npc.LookupActivity("ACT_MP_RUN_PRIMARY");
		if(iActivity > 0) npc.StartActivity(iActivity);
		
		SetVariantInt(2);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		
		func_NPCDeath[npc.index] = view_as<Function>(Vestan_Hurtzauger_NPCDeath);
		func_NPCOnTakeDamage[npc.index] = view_as<Function>(Vestan_Hurtzauger_OnTakeDamage);
		func_NPCThink[npc.index] = view_as<Function>(Vestan_Hurtzauger_ClotThink);
		
		npc.m_flNextRangedAttack = 0.0;
		
		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;	
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;
		npc.m_iMaxAmmo = 1;
		
		//IDLE
		KillFeed_SetKillIcon(npc.index, "short_circuit");
		npc.m_iState = 0;
		npc.m_flGetClosestTargetTime = 0.0;
		npc.StartPathing();
		npc.m_flSpeed = 230.0;
		
		if(StrContains(data, "maxclip") != -1)
		{
			char buffers[3][64];
			ExplodeString(data, ";", buffers, sizeof(buffers), sizeof(buffers[]));
			ReplaceString(buffers[0], 64, "maxclip", "");
			npc.m_iMaxAmmo = StringToInt(buffers[0]);
		}
		npc.m_iAmmo = npc.m_iMaxAmmo;
		npc.Anger = false;
		
		ApplyStatusEffect(npc.index, npc.index, "Ammo_TM Visualization", 999.0);
		int skin = 1;
		if(StrContains(data, "marauder") != -1)
		{
			strcopy(c_NpcName[npc.index], sizeof(c_NpcName[]), "Marauder");
			npc.i_Mode = 1;

			npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_pro_smg/c_pro_smg.mdl");
			npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/sniper/hwn2022_hunting_cloak/hwn2022_hunting_cloak.mdl");
			npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/sniper/fall17_most_dangerous_mane/fall17_most_dangerous_mane.mdl");
			npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/sniper/sum25_shady/sum25_shady.mdl");
			npc.m_iWearable5 = npc.EquipItem("head", "models/workshop/player/items/sniper/sum26_handsome/sum26_handsome.mdl");

			SetVariantString("1.5");
			AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
			
			SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable5, Prop_Send, "m_nSkin", skin);

			NpcColourCosmetic_ViaPaint(npc.m_iWearable5, 13595446);
		}
		else
		{
			npc.i_Mode = 0;

			npc.m_iWearable1 = npc.EquipItem("head", "models/workshop/weapons/c_models/c_scatterdrum/c_scatterdrum.mdl");
			npc.m_iWearable2 = npc.EquipItem("head", "models/workshop/player/items/sniper/hwn2022_hunting_cloak/hwn2022_hunting_cloak.mdl");
			npc.m_iWearable3 = npc.EquipItem("head", "models/workshop/player/items/sniper/sum23_preventative_measure/sum23_preventative_measure.mdl");
			npc.m_iWearable4 = npc.EquipItem("head", "models/workshop/player/items/sniper/sum23_cranium_cover_style1/sum23_cranium_cover_style1.mdl");

			SetVariantString("1.5");
			AcceptEntityInput(npc.m_iWearable1, "SetModelScale");
			
			SetEntProp(npc.m_iWearable1, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable2, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable3, Prop_Send, "m_nSkin", skin);
			SetEntProp(npc.m_iWearable4, Prop_Send, "m_nSkin", skin);

			NpcColourCosmetic_ViaPaint(npc.m_iWearable4, 8289918);
		}
		
		return npc;
	}
}

static void Vestan_Hurtzauger_ClotThink(int iNPC)
{
	Vestan_Hurtzauger npc = view_as<Vestan_Hurtzauger>(iNPC);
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
	{
		return;
	}
	npc.m_flNextThinkTime = GetGameTime(npc.index) + 0.1;

	if(npc.m_flGetClosestTargetTime < GetGameTime(npc.index))
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = GetGameTime(npc.index) + GetRandomRetargetTime();
	}

	if(npc.m_flNextChargeSpecialAttack > GetGameTime(npc.index))
	{
		return;
	}
	
	if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget );
	
		float VecSelfNpc[3]; WorldSpaceCenter(npc.index, VecSelfNpc);
		float flDistanceToTarget = GetVectorDistance(vecTarget, VecSelfNpc, true);
		switch(Vestan_HurtzaugerSelfDefense(npc, GetGameTime(npc.index), flDistanceToTarget))
		{
			case 0:
			{
				if(npc.m_iChanged_WalkCycle != 0)
				{
					npc.m_bisWalking = true;
					npc.m_bAllowBackWalking = false;
					npc.m_iChanged_WalkCycle = 0;
					npc.SetActivity("ACT_MP_RUN_PRIMARY");
					npc.m_flSpeed = 220.0;
					npc.StartPathing();
				}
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
			}
			case 1:
			{
				if(npc.m_iChanged_WalkCycle != 1)
				{
					npc.m_bisWalking = false;
					npc.m_bAllowBackWalking = false;
					npc.m_iChanged_WalkCycle = 1;
					npc.SetActivity("ACT_MP_STAND_PRIMARY");
					npc.m_flSpeed = 0.0;
					npc.StopPathing();
				}	
			}
		}
	}
	else
	{
		npc.m_flGetClosestTargetTime = 0.0;
	}
	npc.PlayIdleAlertSound();
}

static Action Vestan_Hurtzauger_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	Vestan_Hurtzauger npc = view_as<Vestan_Hurtzauger>(victim);
		
	if(attacker <= 0)
		return Plugin_Continue;
		
	if (npc.m_flHeadshotCooldown < GetGameTime(npc.index))
	{
		npc.m_flHeadshotCooldown = GetGameTime(npc.index) + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	
	return Plugin_Changed;
}

static void Vestan_Hurtzauger_NPCDeath(int entity)
{
	Vestan_Hurtzauger npc = view_as<Vestan_Hurtzauger>(entity);
	if(!npc.m_bGib)
		npc.PlayDeathSound();	
	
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

static int Vestan_HurtzaugerSelfDefense(Vestan_Hurtzauger npc, float gameTime, float distance)
{
	if(npc.m_iAmmo > 0 && npc.Anger == true)
	{
		npc.m_flNextRangedAttack = gameTime+2.0;
		npc.AddGesture("ACT_MP_RELOAD_STAND_SECONDARY", true,_,_,0.5);
		npc.Anger = false;
		npc.PlayReloadSound();
		return 1;
	}
	float vecTarget[3]; WorldSpaceCenter(npc.m_iTarget, vecTarget);
	if(distance < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 12.0))
	{
		if((gameTime > npc.m_flNextRangedAttack && IsValidEnemy(npc.index, Enemy_I_See)))
		{
			npc.AddGesture("ACT_MP_ATTACK_STAND_SECONDARY", false);
			npc.PlayRangeSound();
			npc.FaceTowards(vecTarget, 20000.0);
			Handle swingTrace;
			if(npc.DoSwingTrace(swingTrace, target, { 9999.0, 9999.0, 9999.0 }))
			{
				target = TR_GetEntityIndex(swingTrace);	
					
				float vecHit[3];
				TR_GetEndPosition(vecHit, swingTrace);
				float origin[3], angles[3];
				view_as<CClotBody>(npc.m_iWearable1).GetAttachment("muzzle", origin, angles);
				ShootLaser(npc.m_iWearable1, "bullet_tracer02_blue_crit", origin, vecHit, false );
				float Cooldown = 0.3;
				if(npc.m_iOverlordComboAttack <= 0)
					npc.m_iOverlordComboAttack = 5;
				else
				{
					npc.m_iOverlordComboAttack --;
					Cooldown = 0.2;
				}
				if(NpcStats_VestanCallToArms(npc.index))
					Cooldown *= 0.5;
				npc.m_flNextRangedAttack = gameTime + Cooldown;

				if(IsValidEnemy(npc.index, target))
				{
					float damageDealt = 5.5;
					if(ShouldNpcDealBonusDamage(target))
						damageDealt *= 1.5;

					SDKHooks_TakeDamage(target, npc.index, npc.index, damageDealt, DMG_BULLET, -1, _, vecHit);
				}
			}
			delete swingTrace;
			if(npc.m_iAmmo > 0)
			{
				npc.m_iAmmo--;
				int projectile = npc.FireParticleRocket(vecTarget, Hitdamage * 2.0 , projectile_speed * 1.5, 150.0 , "raygun_projectile_blue_crit");
			}	
			else
			{
				npc.FireParticleRocket(vecTarget, Hitdamage , projectile_speed , 150.0 , "raygun_projectile_blue_trail");
			}

			npc.m_flNextRangedAttack=gameTime+1.5;
			
			if(!npc.m_iAmmo)
			{
				npc.Anger = true;
			}
			return 1;
		}
	}
	return (distance < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 12.0 && Can_I_See_Enemy_Only(npc.index, npc.m_iTarget)) ? 1 : 0;
}