#pragma semicolon 1
#pragma newdecls required

static char g_DeathSounds[][] = {
	"vo/ravenholm/monk_death07.wav",
};

static char g_HurtSounds[][] = {
	"vo/ravenholm/monk_pain01.wav",
	"vo/ravenholm/monk_pain02.wav",
	"vo/ravenholm/monk_pain03.wav",
	"vo/ravenholm/monk_pain04.wav",
	"vo/ravenholm/monk_pain05.wav",
	"vo/ravenholm/monk_pain06.wav",
	"vo/ravenholm/monk_pain07.wav",
	"vo/ravenholm/monk_pain08.wav",
	"vo/ravenholm/monk_pain09.wav",
	"vo/ravenholm/monk_pain10.wav",
	"vo/ravenholm/monk_pain12.wav",
};

static char g_IdleSounds[][] = {
	"vo/ravenholm/monk_kill01.wav",
	"vo/ravenholm/monk_kill02.wav",
	"vo/ravenholm/monk_kill03.wav",
	"vo/ravenholm/monk_kill04.wav",
	"vo/ravenholm/monk_kill05.wav",
	"vo/ravenholm/monk_kill06.wav",
	"vo/ravenholm/monk_kill07.wav",
	"vo/ravenholm/monk_kill08.wav",
	"vo/ravenholm/monk_kill09.wav",
	"vo/ravenholm/monk_kill10.wav",
	"vo/ravenholm/monk_kill11.wav",
};

static char g_MeleeHitSounds[][] = {
	"npc/vort/foot_hit.wav",
};

static char g_MeleeAttackSounds[][] = {
	"vo/ravenholm/monk_blocked01.wav",
};

static char g_RangedAttackSounds[][] = {
	"weapons/shotgun/shotgun_fire6.wav",
	"weapons/shotgun/shotgun_fire7.wav",
};

static char g_AngerSounds[][] = {
	"vo/ravenholm/monk_helpme01.wav",
	"vo/ravenholm/monk_helpme02.wav",
	"vo/ravenholm/monk_helpme03.wav",
	"vo/ravenholm/monk_helpme04.wav",
	"vo/ravenholm/monk_helpme05.wav",
};

static char g_PullSounds[][] = {
	"vo/ravenholm/monk_mourn02.wav",
	"vo/ravenholm/monk_mourn03.wav",
};

static char g_RangedReloadSound[][] = {
	"weapons/shotgun/shotgun_reload1.wav",
};

static char g_ShieldSounds[][] = {
	"weapons/medi_shield_deploy.wav",
};

static int g_RavenGrigoriGlow;
static int g_RavenGrigoriExplosive;
static int g_RavenGrigoriLaser;

public void RavenholmGrigori_OnMapStart_NPC()
{
	for (int i = 0; i < (sizeof(g_DeathSounds));	   i++) { PrecacheSound(g_DeathSounds[i]);	   }
	for (int i = 0; i < (sizeof(g_HurtSounds));		i++) { PrecacheSound(g_HurtSounds[i]);		}
	for (int i = 0; i < (sizeof(g_IdleSounds));		i++) { PrecacheSound(g_IdleSounds[i]);		}
	for (int i = 0; i < (sizeof(g_MeleeHitSounds));	i++) { PrecacheSound(g_MeleeHitSounds[i]);	}
	for (int i = 0; i < (sizeof(g_MeleeAttackSounds));	i++) { PrecacheSound(g_MeleeAttackSounds[i]);	}
	for (int i = 0; i < (sizeof(g_RangedAttackSounds));   i++) { PrecacheSound(g_RangedAttackSounds[i]);   }
	for (int i = 0; i < (sizeof(g_AngerSounds));   i++) { PrecacheSound(g_AngerSounds[i]);   }
	for (int i = 0; i < (sizeof(g_RangedReloadSound));   i++) { PrecacheSound(g_RangedReloadSound[i]);   }
	for (int i = 0; i < (sizeof(g_PullSounds));   i++) { PrecacheSound(g_PullSounds[i]);   }
	for (int i = 0; i < (sizeof(g_ShieldSounds));	i++) { PrecacheSound(g_ShieldSounds[i]);	}

	g_RavenGrigoriLaser = PrecacheModel("materials/sprites/laser.vmt");
	g_RavenGrigoriGlow = PrecacheModel("sprites/blueglow2.vmt", true);
	g_RavenGrigoriExplosive = PrecacheModel("materials/sprites/sprite_fire01.vmt");
	PrecacheModel("models/weapons/w_bullet.mdl");
	PrecacheModel("models/weapons/w_annabelle.mdl");
	PrecacheModel("models/zombie_riot/grigori/monk_custom.mdl");
	PrecacheModel("models/props_mvm/mvm_player_shield2.mdl");
	PrecacheSound("ambient/explosions/explode_9.wav", true);
	PrecacheSound("ambient/energy/weld1.wav", true);

	NPCData data;
	strcopy(data.Name, sizeof(data.Name), "Ravenholm Father Grigori");
	strcopy(data.Plugin, sizeof(data.Plugin), "npc_enemy_grigori");
	strcopy(data.Icon, sizeof(data.Icon), "sniper_bow");
	data.IconCustom = false;
	data.Flags = MVM_CLASS_FLAG_MINIBOSS;
	data.Category = Type_Common;
	data.Func = ClotSummon;
	NPC_Add(data);
}

static any ClotSummon(int client, float vecPos[3], float vecAng[3], int team)
{
	return RavenholmGrigori(vecPos, vecAng, team);
}

methodmap RavenholmGrigori < CClotBody
{
	public void PlayIdleSound()
	{
		if(this.m_flNextIdleSound > GetGameTime(this.index))
			return;

		EmitSoundToAll(g_IdleSounds[GetRandomInt(0, sizeof(g_IdleSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
		this.m_flNextIdleSound = GetGameTime(this.index) + GetRandomFloat(24.0, 48.0);
	}
	public void PlayHurtSound()
	{
		if(this.m_flNextHurtSound > GetGameTime(this.index))
			return;

		this.m_flNextHurtSound = GetGameTime(this.index) + 0.4;
		EmitSoundToAll(g_HurtSounds[GetRandomInt(0, sizeof(g_HurtSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayDeathSound()
	{
		EmitSoundToAll(g_DeathSounds[GetRandomInt(0, sizeof(g_DeathSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayMeleeSound()
	{
		EmitSoundToAll(g_MeleeAttackSounds[GetRandomInt(0, sizeof(g_MeleeAttackSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayAngerSound()
	{
		EmitSoundToAll(g_AngerSounds[GetRandomInt(0, sizeof(g_AngerSounds) - 1)], this.index, _, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
		EmitSoundToAll(g_AngerSounds[GetRandomInt(0, sizeof(g_AngerSounds) - 1)], this.index, _, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayRangedSound()
	{
		EmitSoundToAll(g_RangedAttackSounds[GetRandomInt(0, sizeof(g_RangedAttackSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayPullSound()
	{
		EmitSoundToAll(g_PullSounds[GetRandomInt(0, sizeof(g_PullSounds) - 1)], this.index, SNDCHAN_VOICE, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayMeleeHitSound()
	{
		EmitSoundToAll(g_MeleeHitSounds[GetRandomInt(0, sizeof(g_MeleeHitSounds) - 1)], this.index, SNDCHAN_STATIC, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayRangedReloadSound()
	{
		EmitSoundToAll(g_RangedReloadSound[GetRandomInt(0, sizeof(g_RangedReloadSound) - 1)], this.index, SNDCHAN_AUTO, BOSS_ZOMBIE_SOUNDLEVEL, _, BOSS_ZOMBIE_VOLUME);
	}
	public void PlayShieldSound()
	{
		EmitSoundToAll(g_ShieldSounds[GetRandomInt(0, sizeof(g_ShieldSounds) - 1)], this.index, SNDCHAN_AUTO, NORMAL_ZOMBIE_SOUNDLEVEL, _, NORMAL_ZOMBIE_VOLUME, 100);
	}

	public RavenholmGrigori(float vecPos[3], float vecAng[3], int ally)
	{
		RavenholmGrigori npc = view_as<RavenholmGrigori>(CClotBody(vecPos, vecAng, "models/zombie_riot/grigori/monk_custom.mdl", "1.15", "30000", ally, false));

		i_NpcWeight[npc.index] = 2;
		FormatEx(c_HeadPlaceAttachmentGibName[npc.index], sizeof(c_HeadPlaceAttachmentGibName[]), "head");
		KillFeed_SetKillIcon(npc.index, "shotgun_soldier");

		npc.AddActivityViaSequence("Walk_aiming_all");
		npc.m_iChanged_WalkCycle = 4;
		npc.m_bisWalking = true;
		npc.m_flSpeed = 200.0;

		npc.m_flNextMeleeAttack = 0.0;
		npc.m_bDissapearOnDeath = false;

		npc.m_iBleedType = BLEEDTYPE_NORMAL;
		npc.m_iStepNoiseType = STEPSOUND_NORMAL;
		npc.m_iNpcStepVariation = STEPTYPE_NORMAL;

		npc.Anger = false;
		npc.m_iAttacksTillReload = 4;
		npc.m_iOverlordComboAttack = 0;
		npc.m_flNextRangedSpecialAttack = GetGameTime(npc.index) + 3.0;
		npc.m_flRangedArmor = 0.75;

		func_NPCDeath[npc.index] = RavenholmGrigori_NPCDeath;
		func_NPCOnTakeDamage[npc.index] = RavenholmGrigori_OnTakeDamage;
		func_NPCOnTakeDamagePost[npc.index] = RavenholmGrigori_OnTakeDamagePost;
		func_NPCThink[npc.index] = RavenholmGrigori_ClotThink;

		npc.m_iWearable1 = npc.EquipItem("anim_attachment_RH", "models/weapons/w_annabelle.mdl");
		SetVariantString("1.0");
		AcceptEntityInput(npc.m_iWearable1, "SetModelScale");

		npc.StartPathing();
		return npc;
	}
}

public void RavenholmGrigori_ClotThink(int iNPC)
{
	RavenholmGrigori npc = view_as<RavenholmGrigori>(iNPC);

	float gameTime = GetGameTime(npc.index);

	if(npc.m_flNextDelayTime > gameTime)
	{
		return;
	}

	npc.m_flNextDelayTime = gameTime + DEFAULT_UPDATE_DELAY_FLOAT;
	npc.PlayIdleSound();
	npc.Update();

	if(npc.m_blPlayHurtAnimation)
	{
		npc.PlayHurtSound();
		npc.m_blPlayHurtAnimation = false;
	}

	bool Raging = (npc.m_flAttackHappens_bullshit > gameTime);

	if(npc.m_flGetClosestTargetTime < gameTime)
	{
		npc.m_iTarget = GetClosestTarget(npc.index);
		npc.m_flGetClosestTargetTime = gameTime + GetRandomRetargetTime();
	}

	if(npc.m_bisWalking)
	{
		npc.m_flSpeed = Raging ? 310.0 : 200.0;
		if(!npc.m_bPathing)
			npc.StartPathing();
	}
	else
	{
		npc.m_flSpeed = 0.0;
		npc.StopPathing();
	}

	if(npc.m_flJumpCooldown)
	{
		if(npc.m_flJumpCooldown < gameTime)
		{
			npc.m_flJumpCooldown = 0.0;
			SetEntityRenderColor(npc.index, 255, 255, 255, 255);
		}
	}

	if(npc.m_flNextRangedBarrage_Singular)
	{
		if(npc.m_flNextRangedBarrage_Singular < gameTime)
		{
			npc.m_flNextRangedBarrage_Singular = 0.0;
			RavenholmGrigori_Pull(npc);
		}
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
				if(npc.DoSwingTrace(swingTrace, npc.m_iTarget, _, _, _, 1))
				{
					int target = TR_GetEntityIndex(swingTrace);

					float vecHit[3];
					TR_GetEndPosition(vecHit, swingTrace);
					float damage = 100.0;
					if(npc.m_iOverlordComboAttack >= 1)
						damage = 115.0;

					npc.PlayMeleeHitSound();

					if(target > 0)
					{
						if(ShouldNpcDealBonusDamage(target))
							damage *= 2.0;

						KillFeed_SetKillIcon(npc.index, "club");
						SDKHooks_TakeDamage(target, npc.index, npc.index, damage, DMG_CLUB, -1, _, vecHit);
						KillFeed_SetKillIcon(npc.index, "shotgun_soldier");
					}
				}
				delete swingTrace;
			}
		}
	}

	if(npc.m_flNextRangedAttackHappening)
	{
		if(IsValidEnemy(npc.index, npc.m_iTarget))
		{
			float vecTarget[3];
			WorldSpaceCenter(npc.m_iTarget, vecTarget);
			npc.FaceTowards(vecTarget, 1000.0);
			if(npc.m_flNextRangedAttackHappening < gameTime)
			{
				npc.m_flNextRangedAttackHappening = 0.0;

				float projectile_speed = 1000.0;
				float damage_bullet = 85.0;
				if(npc.m_iOverlordComboAttack >= 1)
					damage_bullet = 100.0;

				if(Raging)
				{
					if(npc.m_iChanged_WalkCycle != 7)
					{
						npc.m_iChanged_WalkCycle = 7;
						npc.SetActivity("ACT_RANGE_ATTACK_SHOTGUN");
						npc.SetPlaybackRate(2.0);
					}
				}
				else
				{
					if(npc.m_iChanged_WalkCycle != 4)
					{
						npc.m_iChanged_WalkCycle = 4;
						npc.AddActivityViaSequence("Walk_aiming_all");
					}
					npc.AddGesture("ACT_RANGE_ATTACK_SHOTGUN");
				}
				PredictSubjectPositionForProjectiles(npc, npc.m_iTarget, projectile_speed, _,vecTarget);
				npc.FireArrow(vecTarget, damage_bullet, projectile_speed, "models/weapons/w_bullet.mdl", 2.0);
				npc.PlayRangedSound();
			}
		}
		else if(npc.m_flNextRangedAttackHappening < gameTime)
		{
			npc.m_flNextRangedAttackHappening = 0.0;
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
			npc.m_flNextRangedSpecialAttackHappens = 0.0;
			if(IsValidEntity(npc.m_iWearable5))
				RemoveEntity(npc.m_iWearable5);
			npc.m_iWearable5 = npc.SpawnShield(6.0, "models/props_mvm/mvm_player_shield2.mdl", 80.0, false);
			npc.PlayShieldSound();
		}
	}

	if(!IsValidEnemy(npc.index, npc.m_iTarget))
	{
		npc.m_flGetClosestTargetTime = 0.0;
		npc.m_iTarget = GetClosestTarget(npc.index);
		return;
	}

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

	bool MidRange = (flDistanceToTarget > NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED && flDistanceToTarget < (NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED * 4.0));

	if(npc.m_flDoingAnimation > gameTime)
	{
		npc.m_iState = -1;
	}
	else if(flDistanceToTarget < NORMAL_ENEMY_MELEE_RANGE_FLOAT_SQUARED && npc.m_flNextMeleeAttack < gameTime)
	{
		npc.m_iState = 1;
	}
	else if(MidRange && !NpcStats_IsEnemySilenced(npc.index) && npc.m_flNextRangedSpecialAttack < gameTime)
	{
		npc.m_iState = 5;
	}
	else if(MidRange && npc.m_flNextTeleport < gameTime && npc.m_iOverlordComboAttack >= 3)
	{
		npc.m_iState = 3;
	}
	else if(MidRange && npc.m_flNextRangedBarrage_Spam < gameTime && npc.m_iOverlordComboAttack >= 2)
	{
		npc.m_iState = 4;
	}
	else if(MidRange && npc.m_flNextRangedAttack < gameTime && Can_I_See_Enemy(npc.index, npc.m_iTarget))
	{
		npc.m_iState = 2;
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
			if(npc.m_iChanged_WalkCycle != 4)
			{
				npc.m_iChanged_WalkCycle = 4;
				npc.AddActivityViaSequence("Walk_aiming_all");
			}
		}
		case 1:
		{
			int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
			if(IsValidEntity(Enemy_I_See) && IsValidEnemy(npc.index, Enemy_I_See))
			{
				npc.m_iTarget = Enemy_I_See;
				if(Raging)
				{
					if(npc.m_iChanged_WalkCycle != 8)
					{
						npc.m_iChanged_WalkCycle = 8;
						npc.SetActivity("ACT_MELEE_ATTACK");
					}
					npc.SetPlaybackRate(3.0);
					npc.m_flAttackHappens = gameTime + 0.15;
					npc.m_flDoingAnimation = gameTime + 0.5;
					npc.m_flNextMeleeAttack = gameTime + 0.5;
				}
				else
				{
					npc.SetPlaybackRate(2.0);
					npc.AddGesture("ACT_MELEE_ATTACK");
					npc.m_flAttackHappens = gameTime + 0.3;
					npc.m_flDoingAnimation = gameTime + 0.75;
					npc.m_flNextMeleeAttack = gameTime + 0.75;
				}
				npc.PlayMeleeSound();
				npc.m_bisWalking = false;
			}
			else
			{
				npc.m_flNextMeleeAttack = gameTime + 0.2;
			}
		}
		case 2:
		{
			int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
			if(IsValidEntity(Enemy_I_See) && IsValidEnemy(npc.index, Enemy_I_See))
			{
				npc.m_iTarget = Enemy_I_See;
				npc.m_bisWalking = false;

				if(npc.m_iAttacksTillReload == 0)
				{
					if(npc.m_iChanged_WalkCycle != 3)
					{
						npc.m_iChanged_WalkCycle = 3;
						npc.SetActivity("ACT_RELOAD_shotgun");
					}
					if(Raging)
					{
						npc.SetPlaybackRate(2.0);
						npc.m_flDoingAnimation = gameTime + 1.2;
						npc.m_iAttacksTillReload = 8;
					}
					else
					{
						npc.m_flDoingAnimation = gameTime + 2.4;
						npc.m_iAttacksTillReload = 4;
					}
					npc.PlayRangedReloadSound();
				}
				else
				{
					npc.m_iAttacksTillReload -= 1;
					if(npc.m_iChanged_WalkCycle != 6)
					{
						npc.m_iChanged_WalkCycle = 6;
						npc.AddActivityViaSequence("WalkToShoot");
					}
					if(Raging)
					{
						npc.SetPlaybackRate(2.0);
						npc.m_flNextRangedAttackHappening = gameTime + 0.3;
						npc.m_flNextRangedAttack = gameTime + 0.85;
						npc.m_flDoingAnimation = gameTime + 0.85;
					}
					else
					{
						npc.m_flNextRangedAttackHappening = gameTime + 0.6;
						npc.m_flNextRangedAttack = gameTime + 1.7;
						npc.m_flDoingAnimation = gameTime + 1.7;
					}
				}
			}
			else
			{
				npc.m_flNextRangedAttack = gameTime + 0.2;
			}
		}
		case 3:
		{
			int Enemy_I_See = Can_I_See_Enemy(npc.index, npc.m_iTarget);
			if(IsValidEntity(Enemy_I_See) && IsValidEnemy(npc.index, Enemy_I_See))
			{
				npc.m_iTarget = Enemy_I_See;
				npc.m_flNextTeleport = gameTime + (Raging ? 10.0 : 15.0);

				npc.AddGestureViaSequence("g_Raise_Gun_Settle");
				npc.m_flDoingAnimation = gameTime + 2.0;
				npc.m_bisWalking = true;
				if(npc.m_iChanged_WalkCycle != 4)
				{
					npc.m_iChanged_WalkCycle = 4;
					npc.AddActivityViaSequence("Walk_aiming_all");
				}
				npc.PlayPullSound();
				RavenholmGrigori_IonInvoke(npc.index, npc.m_iTarget);
			}
			else
			{
				npc.m_flNextTeleport = gameTime + 0.2;
			}
		}
		case 4:
		{
			npc.m_flNextRangedBarrage_Spam = gameTime + (Raging ? 10.0 : 15.0);
			npc.m_flNextRangedBarrage_Singular = gameTime + 0.8;

			npc.AddGestureViaSequence("g_High_Chop");
			npc.m_bisWalking = true;
			if(npc.m_iChanged_WalkCycle != 4)
			{
				npc.m_iChanged_WalkCycle = 4;
				npc.AddActivityViaSequence("Walk_aiming_all");
			}
			npc.m_flDoingAnimation = gameTime + 2.0;
			npc.SetPlaybackRate(2.0);
			npc.PlayPullSound();
		}
		case 5:
		{
			npc.m_flNextRangedSpecialAttack = gameTime + (Raging ? 10.0 : 15.0);
			npc.m_flNextRangedSpecialAttackHappens = gameTime + 1.0;

			npc.AddGestureViaSequence("g_Presenting");
			if(npc.m_iChanged_WalkCycle != 5)
			{
				npc.m_iChanged_WalkCycle = 5;
				npc.SetActivity("ACT_IDLE");
			}
			npc.m_bisWalking = false;
			npc.SetPlaybackRate(1.0);
			npc.m_flDoingAnimation = gameTime + 2.0;
		}
	}
}

static void RavenholmGrigori_Pull(RavenholmGrigori npc)
{
	float victimPos[3];
	float partnerPos[3];
	GetEntPropVector(npc.index, Prop_Send, "m_vecOrigin", partnerPos);
	spawnRing_Vectors(partnerPos, 250.0 * 2.0, 0.0, 0.0, 0.0, "materials/sprites/laserbeam.vmt", 255, 50, 50, 200, 1, 0.4, 6.0, 0.1, 1, 1.0);

	for(int client = 1; client <= MaxClients; client++)
	{
		if(!IsClientInGame(client) || !IsValidEnemy(npc.index, client))
			continue;

		GetEntPropVector(client, Prop_Data, "m_vecAbsOrigin", victimPos);
		float Distance = GetVectorDistance(victimPos, partnerPos);
		if(Distance >= 1250.0)
			continue;

		float angles[3];
		GetVectorAnglesTwoPoints(victimPos, partnerPos, angles);

		bool OnGround = view_as<bool>(GetEntityFlags(client) & FL_ONGROUND);
		if(OnGround)
			angles[0] = 0.0;

		float velocity[3];
		GetAngleVectors(angles, velocity, NULL_VECTOR, NULL_VECTOR);
		ScaleVector(velocity, Distance * 2.0);

		if(OnGround && velocity[2] < 325.0)
			velocity[2] = 325.0;

		TeleportEntity(client, NULL_VECTOR, NULL_VECTOR, velocity);
	}
}

static void RavenholmGrigori_IonInvoke(int entity, int enemy)
{
	float vecTarget[3];
	GetEntPropVector(enemy, Prop_Data, "m_vecAbsOrigin", vecTarget);

	DataPack pack = new DataPack();
	pack.WriteFloat(vecTarget[0]);
	pack.WriteFloat(vecTarget[1]);
	pack.WriteFloat(vecTarget[2]);
	pack.WriteFloat(87.0);
	pack.WriteFloat(0.0);
	pack.WriteFloat(250.0);
	pack.WriteCell(EntIndexToEntRef(entity));
	RavenholmGrigori_IonStep(pack);
}

public Action RavenholmGrigori_IonTimer(Handle timer, DataPack pack)
{
	RavenholmGrigori_IonStep(pack);
	return Plugin_Stop;
}

static void RavenholmGrigori_IonBeam(float startPosition[3], const int color[4])
{
	float position[3];
	position[0] = startPosition[0];
	position[1] = startPosition[1];
	position[2] = startPosition[2] + 3000.0;

	TE_SetupBeamPoints(startPosition, position, g_RavenGrigoriLaser, 0, 0, 0, 0.15, 25.0, 25.0, 0, NORMAL_ZOMBIE_VOLUME, color, 3);
	TE_SendToAll();
	TE_SetupGlowSprite(startPosition, g_RavenGrigoriGlow, NORMAL_ZOMBIE_VOLUME, NORMAL_ZOMBIE_VOLUME, 255);
	TE_SendToAll();
}

static void RavenholmGrigori_IonStep(DataPack pack)
{
	pack.Reset();
	float startPosition[3];
	startPosition[0] = pack.ReadFloat();
	startPosition[1] = pack.ReadFloat();
	startPosition[2] = pack.ReadFloat();
	float Iondistance = pack.ReadFloat();
	float nphi = pack.ReadFloat();
	float Ionrange = pack.ReadFloat();
	int caster = EntRefToEntIndex(pack.ReadCell());
	delete pack;

	if(!IsValidEntity(caster) || b_NpcHasDied[caster])
		return;

	spawnRing_Vectors(startPosition, Ionrange * 2.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 0, 150, 255, 255, 1, 0.2, 12.0, 4.0, 3);

	if(Iondistance > 0.0)
	{
		EmitSoundToAll("ambient/energy/weld1.wav", 0, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, SNDVOL_NORMAL, SNDPITCH_NORMAL, -1, startPosition);

		float position[3];
		for(int step; step < 4; step++)
		{
			float phi = (nphi + 45.0 * float(step)) / 360.0 * 6.28;
			float s = Sine(phi) * Iondistance;
			float c = Cosine(phi) * Iondistance;

			position[0] = startPosition[0] + s;
			position[1] = startPosition[1] + c;
			position[2] = startPosition[2];
			RavenholmGrigori_IonBeam(position, {0, 150, 255, 255});

			position[0] = startPosition[0] - s;
			position[1] = startPosition[1] - c;
			RavenholmGrigori_IonBeam(position, {0, 150, 255, 255});
		}

		if(nphi >= 360.0)
			nphi = 0.0;
		else
			nphi += 5.0;
	}
	Iondistance -= 5.0;

	if(Iondistance > -50.0)
	{
		DataPack nData = new DataPack();
		nData.WriteFloat(startPosition[0]);
		nData.WriteFloat(startPosition[1]);
		nData.WriteFloat(startPosition[2]);
		nData.WriteFloat(Iondistance);
		nData.WriteFloat(nphi);
		nData.WriteFloat(Ionrange);
		nData.WriteCell(EntIndexToEntRef(caster));
		CreateTimer(0.1, RavenholmGrigori_IonTimer, nData, TIMER_FLAG_NO_MAPCHANGE);
		return;
	}

	float boomPos[3];
	boomPos = startPosition;
	boomPos[2] += 25.0;
	makeexplosion(caster, boomPos, 150, 175);
	TE_SetupExplosion(startPosition, g_RavenGrigoriExplosive, 10.0, 1, 0, 0, 0);
	TE_SendToAll();
	spawnRing_Vectors(startPosition, 0.0, 0.0, 0.0, 5.0, "materials/sprites/laserbeam.vmt", 255, 255, 255, 255, 1, 0.5, 20.0, 10.0, 3, Ionrange * 2.0);

	float topPos[3];
	topPos[0] = startPosition[0];
	topPos[1] = startPosition[1];
	topPos[2] = startPosition[2] + 900.0;
	float basePos[3];
	basePos = startPosition;
	basePos[2] -= 200.0;
	TE_SetupBeamPoints(basePos, topPos, g_RavenGrigoriLaser, 0, 0, 0, 2.0, 30.0, 30.0, 0, NORMAL_ZOMBIE_VOLUME, {255, 255, 255, 255}, 3);
	TE_SendToAll();
	TE_SetupBeamPoints(basePos, topPos, g_RavenGrigoriLaser, 0, 0, 0, 2.0, 50.0, 50.0, 0, NORMAL_ZOMBIE_VOLUME, {200, 255, 255, 255}, 3);
	TE_SendToAll();
	TE_SetupBeamPoints(basePos, topPos, g_RavenGrigoriLaser, 0, 0, 0, 2.0, 80.0, 80.0, 0, NORMAL_ZOMBIE_VOLUME, {100, 255, 255, 255}, 3);
	TE_SendToAll();
	TE_SetupBeamPoints(basePos, topPos, g_RavenGrigoriLaser, 0, 0, 0, 2.0, 100.0, 100.0, 0, NORMAL_ZOMBIE_VOLUME, {0, 255, 255, 255}, 3);
	TE_SendToAll();

	EmitSoundToAll("ambient/explosions/explode_9.wav", 0, SNDCHAN_AUTO, SNDLEVEL_NORMAL, SND_NOFLAGS, SNDVOL_NORMAL, SNDPITCH_NORMAL, -1, startPosition);
}

public Action RavenholmGrigori_OnTakeDamage(int victim, int &attacker, int &inflictor, float &damage, int &damagetype, int &weapon, float damageForce[3], float damagePosition[3], int damagecustom)
{
	if(attacker <= 0)
		return Plugin_Continue;

	RavenholmGrigori npc = view_as<RavenholmGrigori>(victim);

	float gameTime = GetGameTime(npc.index);

	if (npc.m_flHeadshotCooldown < gameTime)
	{
		npc.m_flHeadshotCooldown = gameTime + DEFAULT_HURTDELAY;
		npc.m_blPlayHurtAnimation = true;
	}
	if(npc.m_flJumpCooldown > gameTime)
	{
		damage *= 0.35;
	}
	return Plugin_Changed;
}

public void RavenholmGrigori_OnTakeDamagePost(int victim, int attacker, int inflictor, float damage, int damagetype, int weapon, float damageForce[3], float damagePosition[3], int damagecustom, bool &SlayNpc)
{
	RavenholmGrigori npc = view_as<RavenholmGrigori>(victim);

	int maxHealth = ReturnEntityMaxHealth(npc.index);
	int Health = GetEntProp(npc.index, Prop_Data, "m_iHealth");
	float gameTime = GetGameTime(npc.index);

	if(maxHealth / 4 >= Health && !npc.Anger)
	{
		npc.m_flNextTeleport = gameTime + 1.0;
		npc.m_flNextRangedBarrage_Spam = gameTime + 2.0;
		npc.Anger = true;
		npc.m_iOverlordComboAttack = 3;
		npc.PlayAngerSound();
		npc.m_flAttackHappens_bullshit = gameTime + 30.0;
		npc.m_flJumpCooldown = gameTime + 5.0;
		SetEntityRenderColor(npc.index, 255, 100, 100, 255);
		npc.DispatchParticleEffect(npc.index, "hightower_explosion", NULL_VECTOR, NULL_VECTOR, NULL_VECTOR, npc.FindAttachment("eyes"), PATTACH_POINT_FOLLOW, true);
	}
	else if(RoundToCeil(float(maxHealth) * 0.4) >= Health && npc.m_iOverlordComboAttack < 3)
	{
		npc.m_iOverlordComboAttack = 3;
	}
	else if(RoundToCeil(float(maxHealth) * 0.6) >= Health && npc.m_iOverlordComboAttack < 2)
	{
		npc.m_iOverlordComboAttack = 2;
	}
	else if(RoundToCeil(float(maxHealth) * 0.85) >= Health && npc.m_iOverlordComboAttack < 1)
	{
		npc.m_iOverlordComboAttack = 1;
	}
}

public void RavenholmGrigori_NPCDeath(int entity)
{
	RavenholmGrigori npc = view_as<RavenholmGrigori>(entity);
	if(!npc.m_bGib)
	{
		npc.PlayDeathSound();
	}

	if(IsValidEntity(npc.m_iWearable1))
		RemoveEntity(npc.m_iWearable1);
	if(IsValidEntity(npc.m_iWearable2))
		RemoveEntity(npc.m_iWearable2);
	if(IsValidEntity(npc.m_iWearable5))
		RemoveEntity(npc.m_iWearable5);
}
