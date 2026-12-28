#pragma semicolon 1
#pragma newdecls required

#define JUNAL_BING_BANG_SOUND "npc/attack_helicopter/aheli_charge_up.wav"
#define JUNAL_BING_BANG_BOOM_SOUND "weapons/stinger_fire1.wav"

static const char g_DeathSounds[][] = {
	"vo/npc/male01/no01.wav",
	"vo/npc/male01/no02.wav",
};

static const char g_HurtSound[][] = {
	"vo/npc/male01/pain01.wav",
	"vo/npc/male01/pain02.wav",
	"vo/npc/male01/pain03.wav",
	"vo/npc/male01/pain05.wav",
	"vo/npc/male01/pain06.wav",
	"vo/npc/male01/pain07.wav",
	"vo/npc/male01/pain08.wav",
	"vo/npc/male01/pain09.wav",
};

static const char g_IdleSound[][] = {
	"vo/npc/male01/strider_run.wav",
	"vo/npc/male01/zombies01.wav",
	"vo/npc/male01/zombies02.wav",
	"vo/npc/male01/gethellout.wav",
};

static const char g_MeleeHitSounds[][] = {
	"weapons/halloween_boss/knight_axe_hit.wav",
};

static const char g_MeleeAttackSounds[][] = {
	"weapons/demo_sword_swing1.wav",
	"weapons/demo_sword_swing2.wav",
	"weapons/demo_sword_swing3.wav",
};

static const char g_ShieldSounds[][] = {
	"weapons/medi_shield_deploy.wav",
};

static const char g_TauntEnemy[][] = {
	"vo/npc/male01/likethat.wav",
	"vo/npc/male01/ammo04.wav",
	"vo/npc/male01/ammo03.wav",
};

static const char g_HalfHealth[][] = {
	"vo/npc/male01/thislldonicely01.wav",
	"vo/npc/male01/watchwhat.wav",
	"vo/npc/male01/youdbetterreload01.wav",
};

static int g_JunalLaser1;
static int g_JunalLaser2;
static int g_JunalLaser3;
static int i_JunalRingCounter[MAXENTITIES];

public void OriginalInfected_OnMapStart_NPC()
{
	for (int i = 0; i < (sizeof(g_DeathSounds));	   i++) { PrecacheSound(g_DeathSounds[i]);	   }
	for (int i = 0; i < (sizeof(g_MeleeAttackSounds));	i++) { PrecacheSound(g_MeleeAttackSounds[i]);	}
	for (int i = 0; i < (sizeof(g_MeleeHitSounds));	i++) { PrecacheSound(g_MeleeHitSounds[i]);	}
	for (int i = 0; i < (sizeof(g_IdleSound));	i++) { PrecacheSound(g_IdleSound[i]);	}
	for (int i = 0; i < (sizeof(g_HurtSound));	i++) { PrecacheSound(g_HurtSound[i]);	}
	for (int i = 0; i < (sizeof(g_ShieldSounds));	i++) { PrecacheSound(g_ShieldSounds[i]);	}
	for (int i = 0; i < (sizeof(g_TauntEnemy));	i++) { PrecacheSound(g_TauntEnemy[i]);	}
	for (int i = 0; i < (sizeof(g_HalfHealth));	i++) { PrecacheSound(g_HalfHealth[i]);	}
	PrecacheSound(JUNAL_BING_BANG_SOUND);
	PrecacheSound(JUNAL_BING_BANG_BOOM_SOUND);
	PrecacheModel("models/props_mvm/mvm_player_shield.mdl");

	g_JunalLaser1 = PrecacheModel("materials/sprites/laser.vmt");
	g_JunalLaser2 = PrecacheModel("materials/sprites/heatwave.vmt");
	g_JunalLaser3 = PrecacheModel("materials/sprites/laserbeam.vmt");

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Original Infected, Junal");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_original_infected");
	strcopy(data.Icon, sizeof(data.Icon), "combine_elite");
	data.IconCustom = true;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team, const char[] data)
{
	return OriginalInfected(vecPos, vecAng, team, data);
}

methodmap OriginalInfected < CClotBody
{
	public void PlayIdleSound()
	{
		if(this.m_flNextIdleSound > GetGameTime(this.index))
			return;

		EmitSoundToAll(g_IdleSound[GetRandomInt(0, sizeof(g_IdleSound) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(24.0, 48.0);
	}
	public void PlayHurtSound()
	{
		EmitSoundToAll(g_HurtSound[GetRandomInt(0, sizeof(g_HurtSound) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
	}
	public void PlayTauntSound()
	{
		EmitSoundToAll(g_TauntEnemy[GetRandomInt(0, sizeof(g_TauntEnemy) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
	}
	public void PlayHalfHealthSound()
	{
		EmitSoundToAll(g_HalfHealth[GetRandomInt(0, sizeof(g_HalfHealth) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
	}
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
	}
	public void PlayKilledEnemySound()
	{
		EmitSoundToAll(g_IdleSound[GetRandomInt(0, sizeof(g_IdleSound) - 1)], this.index, SNDCHAN_VOICE, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(5.0, 10.0);
	}
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
	}
	public void PlayMeleeHitSound()
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME,70);
	}
	public void PlayShieldSound()
	{
		EmitSoundToAll(g_ShieldSounds[GetRandomInt(0, sizeof(g_ShieldSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 100);
	}

	public OriginalInfected(float vecPos[3], float vecAng[3], int ally, const char[] data)
	{
		OriginalInfected npc = view_as<OriginalInfected>(CClotBody(vecPos, vecAng, COMBINE_CUSTOM_MODEL, "1.25", "25000", ally, false, true));

		SetVariantInt(4);
		AcceptEntityInput(npc.index, "SetBodyGroup");
		i_NpcWeight[npc.index] = 3;

		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		KillFeed_SetKillIcon(npc.index, "sword");

		npc.SetActivity("ACT_RUN");
		npc.m_bisWalking = true;
		npc.m_iChanged_WalkCycle = 4;
		npc.m_flSpeed = 300.0;

		npc.m_flNextMeleeAttack = 0.0;
		npc.m_flNextRangedAttack = GetGameTime(npc.index) + 3.0;
		npc.m_flNextRangedSpecialAttack = GetGameTime(npc.index) + 2.0;
		npc.m_bDissapearOnDeath = false;

		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_COMBINE;

		func_NPCDeath[npc.index] = OriginalInfected_NPCDeath;
		func_NPCOnTakeDamage[npc.index] = OriginalInfected_OnTakeDamage;
		func_NPCOnTakeDamagePost[npc.index] = OriginalInfected_OnTakeDamagePost;
		func_NPCThink[npc.index] = OriginalInfected_ClotThink;

		npc.m_iOverlordComboAttack = 0;
		if(StrContains(data, "hardmode") != -1) // DOCTOR, ARE YOU SURE THIS WILL WORK? HAHA NO (compile errors :D)
			npc.m_iOverlordComboAttack = 1;

		i_JunalRingCounter[npc.index] = 0;

		SetEntityRenderColor(npc.index, 125, 0, 125, 255);

		npc.m_iWearable1 = npc.EquipItem("weapon_bone", "models/workshop/weapons/c_models/c_skullbat/c_skullbat.mdl");
		SetVariantString("1.0");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");

		npc.m_iWearable2 = npc.EquipItem("partyhat", "models/workshop/player/items/medic/medic_mask/medic_mask.mdl");
		SetVariantString("1.25");
		AcceptEntityInput(npc.m_iWearable2, "SetModelScale");

		npc.m_iWearable3 = npc.EquipItem("partyhat", "models/player/items/sniper/desert_marauder.mdl");
		SetVariantString("1.25");
		AcceptEntityInput(npc.m_iWearable3, "SetModelScale");

		npc.m_iWearable5 = npc.EquipItem("partyhat", "models/workshop/player/items/demo/hw2013_the_parasight/hw2013_the_parasight.mdl");
		SetVariantString("1.25");
		AcceptEntityInput(npc.m_iWearable5, "SetModelScale");

		SetEntityRenderColor(npc.m_iWearable1, 125, 0, 125, 255);
		SetEntityRenderColor(npc.m_iWearable2, 125, 0, 125, 255);
		SetEntityRenderColor(npc.m_iWearable3, 125, 0, 125, 255);
		SetEntityRenderColor(npc.m_iWearable5, 125, 0, 125, 255);

		npc.Anger = false;
		npc.StartPathing();
		return npc;
	}
}

public void OriginalInfected_ClotThink(int iNPC)
{
	OriginalInfected npc = view_as<OriginalInfected>(iNPC);

	float gameTime = GetGameTime(npc.index);

	if(npc.m_flNextDelayTime > gameTime)
	{
		return;
	}

	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;

	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.AddGesture("ACT_GESTURE_FLINCH_HEAD", false);
		npc.PlayHurtSound();
		npc.m_blPlayHurtAnimation = false;
	}

	if(npc.m_flNextThinkTime > gameTime)
	{
		return;
	}

	npc.m_flNextThinkTime = gameTime + 0.1;

	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}

	if(npc.m_flAttackHappens)
	{
		if(npc.m_flAttackHappens < gameTime)
		{
			npc.m_flAttackHappens = 0.0;

			if(IsValidEnemy(npc.index, npc.m_iTarget))
			{
				Handle swingTrace;
				float WorldSpaceCenterVec[3];
				WorldSpaceCenter(npc.m_iTarget, WorldSpaceCenterVec);
				npc.FaceTowards(WorldSpaceCenterVec, 15000.0);
				if(npc.DoSwingTrace(swingTrace, npc.m_iTarget))
				{
					int target = TR_GetEntityIndex(swingTrace);

					float vecHit[3];
					TR_GetEndPosition(vecHit, swingTrace);
					float damage = 200.0;

					if(target > 0)
					{
						if(ShouldNpcDealBonusDamage(target))
							damage *= 2.0;

						npc.PlayMeleeHitSound();
						SDKHooks_TakeDamage(target, npc.index, npc.index, damage, DMG_CLUB, -1, _, vecHit);

						if(GetEntProp(target, Prop_Data, "m_iHealth") <= 0)
							npc.PlayKilledEnemySound();
					}
				}
				delete swingTrace;
			}
		}
	}

	if(npc.m_flNextRangedSpecialAttackHappens)
	{
		if(IsValidEnemy(npc.index, npc.m_iTarget))
		{
			float vecTarget[3];
			WorldSpaceCenter(npc.m_iTarget, vecTarget);
			npc.FaceTowards(vecTarget, 30000.0);
		}
		if(npc.m_flNextRangedSpecialAttackHappens < gameTime)
		{
			npc.SpawnShield(3.0, "models/props_mvm/mvm_player_shield.mdl", 80.0, false);
			npc.PlayShieldSound();
			npc.m_flNextRangedSpecialAttackHappens = 0.0;
		}
	}

	if(npc.m_flNextRangedAttackHappening)
	{
		if(npc.m_flNextRangedAttackHappening - 0.25 > gameTime)
		{
			Junal_BingBangVisualiser(npc.index, 200.0, 350.0, 550.0);
		}
		if(npc.m_flNextRangedAttackHappening < gameTime)
		{
			npc.m_flNextRangedAttackHappening = 0.0;
			Junal_BingBangExplosion(npc.index, 400.0, 350.0, 200.0);
			npc.PlayTauntSound();
		}
	}

	if(IsValidEnemy(npc.index, npc.m_iTarget))
	{
		float vecTarget[3];
		WorldSpaceCenter(npc.m_iTarget, vecTarget);
		float vecSelf[3];
		WorldSpaceCenter(npc.index, vecSelf);

		float flDistanceToTarget = GetVectorDistance(vecTarget, vecSelf, true);

		if(flDistanceToTarget < npc.GetLeadRadius())
		{
			float vPredictedPos[3];
			PredictSubjectPosition(npc, npc.m_iTarget,_,_,vPredictedPos);
			npc.SetGoalVector(vPredictedPos);
		}
		else
		{
			npc.SetGoalEntity(npc.m_iTarget);
		}

		if(npc.m_flDoingAnimation > gameTime)
		{
			npc.m_iState = -1;
		}
		else if(npc.m_flNextRangedSpecialAttack < gameTime)
		{
			npc.m_iState = 2;
		}
		else if(flDistanceToTarget < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 2.5) && npc.m_flNextRangedAttack < gameTime)
		{
			npc.m_iState = 3;
		}
		else if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED && npc.m_flNextMeleeAttack < gameTime)
		{
			npc.m_iState = 1;
		}
		else
		{
			npc.m_iState = 0;
		}

		switch(npc.m_iState)
		{
			case -1:
			{
				return;
			}
			case 0:
			{
				npc.m_bisWalking = true;
				npc.m_flSpeed = 300.0;
				if(!npc.m_bPathing)
					npc.StartPathing();

				if(npc.m_iChanged_WalkCycle != 4)
				{
					npc.m_iChanged_WalkCycle = 4;
					npc.SetActivity("ACT_RUN");
				}
			}
			case 1:
			{
				int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
				if(IsValidEntity(Enemy_I_See) && IsValidEnemy(npc.index, Enemy_I_See))
				{
					npc.m_iTarget = Enemy_I_See;

					npc.AddGesture("ACT_MELEE_ATTACK_SWING_GESTURE"); // for some reason will randomly t-pose? i dont know how to re-create bug
					npc.PlayMeleeSound();

					npc.m_flAttackHappens = gameTime + 0.4;
					npc.m_flDoingAnimation = gameTime + 0.4;
					npc.m_flNextMeleeAttack = gameTime + 1.0;
				}
			}
			case 2:
			{
				int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
				if(IsValidEntity(Enemy_I_See) && IsValidEnemy(npc.index, Enemy_I_See))
				{
					npc.m_iTarget = Enemy_I_See;

					npc.AddGesture("ACT_METROPOLICE_DEPLOY_MANHACK"); // same thing here.

					npc.m_flNextRangedSpecialAttackHappens = gameTime + 0.8;
					npc.m_flDoingAnimation = gameTime + 1.2;
					npc.m_flNextRangedSpecialAttack = gameTime + 10.5;
					npc.m_bisWalking = false;
					npc.m_flSpeed = 0.0;
					npc.StopPathing();
				}
				else
				{
					npc.m_flNextRangedSpecialAttack = gameTime + 0.4;
				}
			}
			case 3:
			{
				int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
				if(IsValidEntity(Enemy_I_See) && IsValidEnemy(npc.index, Enemy_I_See))
				{
					npc.m_iTarget = Enemy_I_See;

					npc.AddActivityViaSequence("shootflare");
					npc.SetPlaybackRate(0.35);
					npc.m_iChanged_WalkCycle = 1;
					EmitSoundToAll(JUNAL_BING_BANG_SOUND, npc.index, SNDCHAN_AUTO, 80, _, 1.0, 100);

					npc.m_flNextRangedAttackHappening = gameTime + 1.5;
					npc.m_flDoingAnimation = gameTime + 2.0;
					npc.m_flNextRangedAttack = gameTime + 7.5;

					npc.m_bisWalking = false;
					npc.m_flSpeed = 0.0;
					npc.StopPathing();
				}
			}
		}
	}
	else
	{
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_iTarget = GetClosestTarget(npc.index);
	}
	npc.PlayIdleSound();
}

public Action OriginalInfected_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	OriginalInfected npc = view_as<OriginalInfected>(victim);

	float gameTime = GetGameTime(npc.index);

	if (npc.m_flHeadshotCooldown < gameTime)
	{
		npc.m_flHeadshotCooldown = gameTime + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	return Plugin_Changed;
}

public void OriginalInfected_OnTakeDamagePost(int victim, int attacker, int inflictor, float damage, int damagetype, int weapon, float damageForce[3], float damagePosition[3], int damagecustom, bool &SlayNpc)
{
	OriginalInfected npc = view_as<OriginalInfected>(victim);

	int maxHealth = ReturnEntityMaxHealth(npc.index);
	int Health = GetEntProp(npc.index, Prop_Data, "m_iHealth");

	if(maxHealth / 2 >= Health && !npc.Anger)
	{
		npc.Anger = true;
		npc.PlayHalfHealthSound();
		if(npc.m_iOverlordComboAttack == 1)
		{
			fl_Extra_Damage[victim] *= 2.0;
			fl_Extra_Speed[victim] *= 1.1;
			SetEntityRenderColor(npc.index, 255, 0, 0, 255);
			if(IsValidEntity(npc.m_iWearable1))
			{
				SetEntityRenderColor(npc.m_iWearable1, 255, 0, 0, 255);
				IgniteTargetEffect(npc.m_iWearable1);
			}
			if(IsValidEntity(npc.m_iWearable2))
				SetEntityRenderColor(npc.m_iWearable2, 255, 0, 0, 255);
			if(IsValidEntity(npc.m_iWearable3))
				SetEntityRenderColor(npc.m_iWearable3, 255, 0, 0, 255);
			if(IsValidEntity(npc.m_iWearable5))
				SetEntityRenderColor(npc.m_iWearable5, 255, 0, 0, 255);
		}
	}
}

public void OriginalInfected_NPCDeath(int entity)
{
	OriginalInfected npc = view_as<OriginalInfected>(entity);
	if(!npc.m_bGib)
	{
		npc.PlayDeathSound();
	}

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
}

static void Junal_BingBangVisualiser(int entity, float range, float Suckpower, float Suckrange)
{
	i_JunalRingCounter[entity] += 1;
	if(i_JunalRingCounter[entity] >= 3)
	{
		i_JunalRingCounter[entity] = 0;
		spawnRing(entity, range * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 125, 0, 125, 200, 1, 0.3, 6.0, 3.1, 1);
		spawnRing(entity, range * 2.0, 0.0, 0.0, 45.0, "materials/sprites/laserbeam.vmt", 125, 0, 125, 200, 1, 0.3, 6.0, 3.1, 1);
		spawnRing(entity, range * 2.0, 0.0, 0.0, 85.0, "materials/sprites/laserbeam.vmt", 125, 0, 125, 200, 1, 0.3, 6.0, 3.1, 1);
		float vecabsorigin[3];
		GetAbsOrigin(entity, vecabsorigin);
		spawnRing_Vectors(vecabsorigin, 1.0, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 125, 0, 125, 200, 1, 0.3, 6.0, 3.1, 1, range * 2.0);
	}

	float partnerPos[3];
	float victimPos[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", partnerPos);
	for(int client = 1; client <= MaxClients; client++)
	{
		if(IsClientInGame(client) && IsValidEnemy(entity, client))
		{
			GetEntPropVector(client, Prop_Data, "m_vecAbsOrigin", victimPos);
			if(GetVectorDistance(victimPos, partnerPos) < Suckrange)
			{
				float angles[3];
				GetVectorAnglesTwoPoints(victimPos, partnerPos, angles);

				float velocity[3];
				GetAngleVectors(angles, velocity, NULL_VECTOR, NULL_VECTOR);
				ScaleVector(velocity, Suckpower);

				float SubjectAbsVelocity[3];
				GetEntPropVector(client, Prop_Data, "m_vecAbsVelocity", SubjectAbsVelocity);
				velocity[0] += SubjectAbsVelocity[0];
				velocity[1] += SubjectAbsVelocity[1];
				velocity[2] += SubjectAbsVelocity[2];
				TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
			}
		}
	}

	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int enemyidx = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(IsValidEntity(enemyidx) && IsValidEnemy(entity, enemyidx))
		{
			if(b_NoKnockbackFromSources[enemyidx])
				continue;

			GetEntPropVector(enemyidx, Prop_Data, "m_vecAbsOrigin", victimPos);
			if(GetVectorDistance(victimPos, partnerPos) < Suckrange)
			{
				float angles[3];
				GetVectorAnglesTwoPoints(victimPos, partnerPos, angles);

				float velocity[3];
				GetAngleVectors(angles, velocity, NULL_VECTOR, NULL_VECTOR);
				ScaleVector(velocity, Suckpower);

				float SubjectAbsVelocity[3];
				GetEntPropVector(enemyidx, Prop_Data, "m_vecAbsVelocity", SubjectAbsVelocity);
				velocity[0] += SubjectAbsVelocity[0];
				velocity[1] += SubjectAbsVelocity[1];
				velocity[2] += SubjectAbsVelocity[2];

				CClotBody victimNpc = view_as<CClotBody>(enemyidx);
				victimNpc.Jump();
				victimNpc.SetVelocity(velocity);
			}
		}
	}
}

static void Junal_BingBangExplosion(int entity, float damage, float knockup, float Radius)
{
	EmitSoundToAll(JUNAL_BING_BANG_BOOM_SOUND, entity, SNDCHAN_AUTO, 80, _, 1.0, 100);
	EmitSoundToAll(JUNAL_BING_BANG_BOOM_SOUND, entity, SNDCHAN_AUTO, 80, _, 1.0, 100);
	float partnerPos[3];
	float partnerPos2[3];
	GetEntPropVector(entity, Prop_Data, "m_vecAbsOrigin", partnerPos);
	ParticleEffectAt(partnerPos, "moon_miasma_purple01", 0.5);
	CreateEarthquake(partnerPos, 0.5, 350.0, 16.0, 255.0);
	partnerPos2 = partnerPos;
	partnerPos2[2] += 500.0;

	TE_SetupBeamPoints(partnerPos, partnerPos2, g_JunalLaser1, 0, 0, 0, 1.0, 30.0, 30.0, 0, 1.0, {255, 255, 255, 255}, 3);
	TE_SendToAll();
	TE_SetupBeamPoints(partnerPos, partnerPos2, g_JunalLaser2, 0, 0, 0, 0.8, 150.0, 150.0, 0, 4.0, {100, 0, 200, 255}, 3);
	TE_SendToAll();
	TE_SetupBeamPoints(partnerPos, partnerPos2, g_JunalLaser3, 0, 0, 0, 0.8, 150.0, 150.0, 0, 4.0, {100, 0, 200, 255}, 3);
	TE_SendToAll();
	TE_SetupBeamPoints(partnerPos, partnerPos2, g_JunalLaser1, 0, 0, 0, 0.7, 80.0, 80.0, 0, 1.0, {90, 0, 90, 255}, 3);
	TE_SendToAll();

	partnerPos[2] -= 60.0;

	for(int enemyidx = 1; enemyidx <= MaxClients; enemyidx++)
	{
		if(IsValidEnemy(entity, enemyidx))
			Junal_BingBangHit(entity, enemyidx, partnerPos, damage, knockup, Radius);
	}

	for(int targ; targ < i_MaxcountNpcTotal; targ++)
	{
		int enemyidx = EntRefToEntIndexFast(i_ObjectsNpcsTotal[targ]);
		if(IsValidEntity(enemyidx) && IsValidEnemy(entity, enemyidx))
			Junal_BingBangHit(entity, enemyidx, partnerPos, damage, knockup, Radius);
	}
}

static void Junal_BingBangHit(int attacker, int victim, float SelfVec[3], float damage, float knockup, float Radius)
{
	float victimPos[3];
	GetEntPropVector(victim, Prop_Data, "m_vecAbsOrigin", victimPos);

	float AttackerHeight = SelfVec[2];
	float VictimHeight = victimPos[2];
	victimPos[2] = SelfVec[2];

	if(GetVectorDistance(victimPos, SelfVec) > Radius)
		return;

	if(AttackerHeight > VictimHeight)
		return;

	AttackerHeight -= 60.0;
	float HeightDifference = VictimHeight - AttackerHeight;
	if(HeightDifference < 0.0)
		HeightDifference *= -1.0;

	if(HeightDifference > 560.0)
		return;

	if(!Can_I_See_Enemy_Only(attacker, victim))
		return;

	float WorldSpaceCenterVec[3];
	WorldSpaceCenter(victim, WorldSpaceCenterVec);
	SDKHooks_TakeDamage(victim, attacker, attacker, damage, DMG_CLUB, -1, {0.0, 0.0, 30000.0}, WorldSpaceCenterVec);

	if(knockup > 0.0)
	{
		float SubjectAbsVelocity[3];
		SubjectAbsVelocity[2] = knockup;
		if(victim <= MaxClients)
		{
			TeleportEntity(victim, NULL_VECTOR, NULL_VECTOR, SubjectAbsVelocity);
		}
		else if(!b_NoKnockbackFromSources[victim])
		{
			CClotBody victimNpc = view_as<CClotBody>(victim);
			victimNpc.Jump();
			victimNpc.SetVelocity(SubjectAbsVelocity);
		}
	}
}
