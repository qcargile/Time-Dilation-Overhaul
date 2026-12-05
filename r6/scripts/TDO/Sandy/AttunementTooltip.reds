module TDO.Sandy

public enum TDO_AttunementKind {
  None = 0,
  Shrike = 1,
  Tanto = 2,
  WarpDancer = 3,
  Fusillade = 4,
  KurosawaBody = 5,
  Falcon = 6,
  Quantum = 9,
  QuantumAdvanced = 10,
  Sogimsu = 11,
  Juggernaut = 12,
  Pyrolith = 13,
  Apogee = 14
}

public func TDO_Attunement_GetScaling(itemID: TweakDBID, out refStat: gamedataStatType, out multiplier: Float) -> Bool {
  let kind: TDO_AttunementKind = TDO_Attunement_KindFor(itemID);
  switch kind {
    case TDO_AttunementKind.Shrike:          refStat = gamedataStatType.Reflexes;         multiplier = 0.1;   return true;
    case TDO_AttunementKind.Tanto:           refStat = gamedataStatType.Reflexes;         multiplier = 0.25;  return true;
    case TDO_AttunementKind.WarpDancer:      refStat = gamedataStatType.Cool;             multiplier = 0.05 * TDO_Sandy_NewTierScale(TDO_WarpDancer_TierForItemTDB(itemID), 3); return true;
    case TDO_AttunementKind.Fusillade:       refStat = gamedataStatType.Reflexes;         multiplier = 0.25;  return true;
    case TDO_AttunementKind.KurosawaBody:    refStat = gamedataStatType.Strength;         multiplier = 0.05;  return true;
    case TDO_AttunementKind.Falcon:          refStat = gamedataStatType.TechnicalAbility; multiplier = 0.1 * TDO_Sandy_NewTierScale(TDO_Falcon_TierForItemTDB(itemID), 5); return true;
    case TDO_AttunementKind.Quantum:         refStat = gamedataStatType.Cool;             multiplier = 0.0;   return true;
    case TDO_AttunementKind.QuantumAdvanced: refStat = gamedataStatType.Cool;             multiplier = 0.0;   return true;
    case TDO_AttunementKind.Sogimsu:         refStat = gamedataStatType.Cool;             multiplier = 0.05;  return true;
    case TDO_AttunementKind.Juggernaut:      refStat = gamedataStatType.Strength;         multiplier = 0.02;  return true;
    case TDO_AttunementKind.Pyrolith:        refStat = gamedataStatType.TechnicalAbility; multiplier = 0.02;  return true;
    case TDO_AttunementKind.Apogee:          refStat = gamedataStatType.Reflexes;         multiplier = 0.0;   return true;
  }
  return false;
}

public func TDO_Attunement_KindFor(itemID: TweakDBID) -> TDO_AttunementKind {
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK1") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK1Plus") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK2") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK2Plus") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK3") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK3Plus") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK4") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK4Plus") { return TDO_AttunementKind.Shrike; }
  if Equals(itemID, t"Items.AdvancedSandevistanC1MK4PlusPlus") { return TDO_AttunementKind.Shrike; }

  if Equals(itemID, t"Items.AdvancedSandevistanC2MK1") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK1Plus") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK2") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK2Plus") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK3") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK3Plus") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK4") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK4Plus") { return TDO_AttunementKind.Tanto; }
  if Equals(itemID, t"Items.AdvancedSandevistanC2MK4PlusPlus") { return TDO_AttunementKind.Tanto; }

  if TDO_WarpDancer_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.WarpDancer; }

  if TDO_Falcon_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.Falcon; }

  if TDO_Fusillade_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.Fusillade; }
  if TDO_Kurosawa_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.KurosawaBody; }
  let quantumTier: Int32 = TDO_Quantum_TierForTDB(itemID);
  if quantumTier > 0 {
    return quantumTier > 9 ? TDO_AttunementKind.QuantumAdvanced : TDO_AttunementKind.Quantum;
  }

  if TDO_Sogimsu_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.Sogimsu; }

  if TDO_Juggernaut_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.Juggernaut; }

  if TDO_Pyrolith_TierForItemTDB(itemID) > 0 { return TDO_AttunementKind.Pyrolith; }

  if Equals(itemID, t"Items.AdvancedSandevistanApogee") { return TDO_AttunementKind.Apogee; }
  if Equals(itemID, t"Items.AdvancedSandevistanApogeePlus") { return TDO_AttunementKind.Apogee; }
  if Equals(itemID, t"Items.AdvancedSandevistanApogeePlusPlus") { return TDO_AttunementKind.Apogee; }

  return TDO_AttunementKind.None;
}

public func TDO_Pyrolith_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_PyrolithUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_PyrolithUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.TDO_PyrolithRare") { return 3; }
  if Equals(itemTDB, t"Items.TDO_PyrolithRarePlus") { return 4; }
  if Equals(itemTDB, t"Items.TDO_PyrolithEpic") { return 5; }
  if Equals(itemTDB, t"Items.TDO_PyrolithEpicPlus") { return 6; }
  if Equals(itemTDB, t"Items.TDO_PyrolithLegendary") { return 7; }
  if Equals(itemTDB, t"Items.TDO_PyrolithLegendaryPlus") { return 8; }
  if Equals(itemTDB, t"Items.TDO_PyrolithLegendaryPlusPlus") { return 9; }
  return 0;
}

public func TDO_Pyrolith_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let tier: Int32 = TDO_Pyrolith_TierForItemTDB(itemTDB);
  if tier <= 0 {
    return;
  }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) != 8 {
    return;
  }
  fv[0] = TDO_Pyrolith_GetActiveDuration(tier);
  fv[1] = TDO_Pyrolith_GetBulletExplosionRadius(tier);
  fv[2] = TDO_Pyrolith_GetExplosionDamage(tier);
  fv[3] = Cast<Float>(TDO_Pyrolith_GetClusterCount(tier));
  fv[4] = TDO_Pyrolith_GetClusterDamageScalar(tier) * 100.0;
  fv[5] = (TDO_Pyrolith_GetThrowVelocityMultiplier(tier) - 1.0) * 100.0;
  fv[6] = TDO_Pyrolith_CooldownForTier(tier);
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Pyrolith_CooldownForTier(tier: Int32) -> Float {
  return TweakDBInterface.GetFloat(TDO_Pyrolith_GetCooldownSE(tier) + t"_DurMod.value", TDOConfig.PyrolithCooldownMax());
}

public func TDO_Juggernaut_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_JuggernautUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_JuggernautUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.TDO_JuggernautRare") { return 3; }
  if Equals(itemTDB, t"Items.TDO_JuggernautRarePlus") { return 4; }
  if Equals(itemTDB, t"Items.TDO_JuggernautEpic") { return 5; }
  if Equals(itemTDB, t"Items.TDO_JuggernautEpicPlus") { return 6; }
  if Equals(itemTDB, t"Items.TDO_JuggernautLegendary") { return 7; }
  if Equals(itemTDB, t"Items.TDO_JuggernautLegendaryPlus") { return 8; }
  if Equals(itemTDB, t"Items.TDO_JuggernautLegendaryPlusPlus") { return 9; }
  return 0;
}

public func TDO_Juggernaut_LockDurForTier(tier: Int32) -> Float {
  return TDO_Juggernaut_GetLockDuration(tier);
}

public func TDO_Juggernaut_CooldownForTier(tier: Int32) -> Float {
  return TweakDBInterface.GetFloat(TDO_Juggernaut_GetCooldownSE(tier) + t"_DurMod.value", TDOConfig.JuggernautCooldownMax());
}

public func TDO_Juggernaut_MaxRadiusForTier(tier: Int32) -> Float {
  return TDO_Juggernaut_GetMaxRadius(tier);
}

public func TDO_Juggernaut_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let tier: Int32 = TDO_Juggernaut_TierForItemTDB(itemTDB);
  if tier <= 0 {
    return;
  }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) != 4 {
    return;
  }
  fv[0] = TDO_Juggernaut_LockDurForTier(tier);
  fv[1] = TDO_Juggernaut_MaxRadiusForTier(tier);
  fv[2] = TDO_Juggernaut_GetAbsorbCap(tier);
  fv[3] = TDO_Juggernaut_CooldownForTier(tier);
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Sogimsu_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_SogimsuUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_SogimsuUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.TDO_SogimsuRare") { return 3; }
  if Equals(itemTDB, t"Items.TDO_SogimsuRarePlus") { return 4; }
  if Equals(itemTDB, t"Items.TDO_SogimsuEpic") { return 5; }
  if Equals(itemTDB, t"Items.TDO_SogimsuEpicPlus") { return 6; }
  if Equals(itemTDB, t"Items.TDO_SogimsuLegendary") { return 7; }
  if Equals(itemTDB, t"Items.TDO_SogimsuLegendaryPlus") { return 8; }
  if Equals(itemTDB, t"Items.TDO_SogimsuLegendaryPlusPlus") { return 9; }
  return 0;
}

public func TDO_Sogimsu_WatchdogDurForTier(tier: Int32) -> Float {
  return TDO_Sogimsu_GetWatchdogDuration(tier);
}

public func TDO_Sogimsu_CooldownForTier(tier: Int32) -> Float {
  return TweakDBInterface.GetFloat(TDO_Sogimsu_GetCooldownSE(tier) + t"_DurMod.value", TDOConfig.SogimsuCooldownMax());
}

public func TDO_Sogimsu_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let tier: Int32 = TDO_Sogimsu_TierForItemTDB(itemTDB);
  if tier <= 0 {
    return;
  }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) != 6 {
    return;
  }
  fv[0] = TDO_Sogimsu_WatchdogDurForTier(tier);
  fv[1] = TDO_Sogimsu_CooldownForTier(tier);
  let quality: gamedataQuality = TweakDBInterface.GetItemRecord(itemTDB).Quality().Type();
  let qualitySuffix: TweakDBID = TDBID.Create(EnumValueToString("gamedataQuality", Cast<Int64>(EnumInt(quality))));
  fv[2] = TweakDBInterface.GetFloat(t"Items.TDO_Sogimsu_DetSpeed" + qualitySuffix + t".value", fv[2]);
  fv[3] = TweakDBInterface.GetFloat(t"Items.TDO_Sogimsu_StealthDmg" + qualitySuffix + t".value", fv[3]);
  fv[4] = Cast<Float>(TDO_Sogimsu_GetInterventions(tier));
  fv[5] = TweakDBInterface.GetFloat(TDO_Sogimsu_GetCamoSE(tier) + t"_DurMod.value", TDOConfig.SogimsuWatchdogCamoBase());
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Fusillade_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let tier: Int32 = TDO_Fusillade_TierForItemTDB(itemTDB);
  if tier <= 0 {
    return;
  }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) != 7 {
    return;
  }
  let steps: Int32 = TDO_Fusillade_TierSteps(tier);
  fv[0] = MinF(0.99, TDOConfig.ScaleQuality(1.0 - TDOConfig.FusilladeTimeScale(), steps)) * 100.0;
  fv[1] = TDO_Fusillade_FireRate(tier);
  fv[2] = TDO_Fusillade_RampStart(tier) * 100.0;
  fv[3] = TDO_Fusillade_RampStep(tier) * 100.0;
  fv[4] = TDOConfig.ScaleQuality(TDOConfig.FusilladeRecoilAmount(), -steps) * 100.0;
  let duration: Float = tier < 4 ? TDOConfig.FusilladeDurationMin() : TDOConfig.FusilladeDurationMax();
  let recharge: Float = tier < 4 ? TDOConfig.FusilladeCooldownMax() : TDOConfig.FusilladeCooldownMin();
  fv[5] = TDOConfig.ScaleQuality(duration, steps);
  fv[6] = TDOConfig.ScaleQuality(recharge, -steps);
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Kurosawa_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let tier: Int32 = TDO_Kurosawa_TierForItemTDB(itemTDB);
  if tier <= 0 {
    return;
  }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) != 5 {
    return;
  }
  let steps: Int32 = TDO_Kurosawa_TierSteps(tier);
  let reduction: Float = tier < 6 ? TDOConfig.KurosawaDamageReductionMin() : TDOConfig.KurosawaDamageReductionMax();
  fv[0] = (1.0 - TDO_Kurosawa_GetSlow(tier)) * 100.0;
  fv[1] = MinF(100.0, TDOConfig.ScaleQuality(reduction, steps));
  fv[2] = TDO_Kurosawa_GetHealPct(tier);
  fv[3] = TDO_Kurosawa_GetDuration(tier);
  fv[4] = TDOConfig.ScaleQuality(TDOConfig.KurosawaRecharge(), -steps);
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Quantum_InjectActiveCardLiveValues(game: GameInstance, itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let tier: Int32 = TDO_Quantum_TierForTDB(itemTDB);
  if tier <= 0 {
    return;
  }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) == 1 {
    fv[0] = TDO_Quantum_GetRechargeForTier(tier);
    dataPackage.floatValues = fv;
    dataPackage.InvalidateTextParams();
    return;
  }
  while ArraySize(fv) < 8 { ArrayPush(fv, 0.0); }
  let maxTargets: Int32 = TDO_Quantum_GetMalwareTargetsForTier(tier);
  let radius: Float = TDOConfig.ScaleQuality(TDOConfig.QuantumMalwareRadiusBase(), TDO_Quantum_TierSteps(tier));
  let tpRange: Float = TDO_Quantum_Scale(TDOConfig.QuantumTeleportRangeMin(), TDOConfig.QuantumTeleportRangeMax(), tier, false);
  let malwareDur: Float = MinF(TDOConfig.QuantumMalwareDurationCap(), TDO_Quantum_GetMalwareBaseDuration(tier));
  let teleWindow: Float = TDOConfig.QuantumPlanningTimeSec();
  let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
  if IsDefined(player) {
    radius = TDO_Quantum_GetMalwareRadius(player, tier);
    tpRange = TDO_Quantum_GetTeleportRangeForTier(player, tier);
    malwareDur = TDO_Quantum_GetMalwareDurationForTier(player, tier);
  }
  let cooldown: Float = TDO_Quantum_GetRechargeForTier(tier);
  fv[0] = tpRange;
  fv[1] = Cast<Float>(maxTargets);
  fv[2] = radius;
  fv[3] = malwareDur;
  fv[4] = teleWindow;
  fv[5] = cooldown;
  fv[6] = TDOConfig.QuantumPlayerSlowTimePct();
  fv[7] = (1.0 - TDO_Quantum_GetMalwareStrength(tier)) * 100.0;
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Attunement_InjectLiveTotal(game: GameInstance, itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) {
    return;
  }
  let kind: TDO_AttunementKind = TDO_Attunement_KindFor(itemTDB);
  if Equals(kind, TDO_AttunementKind.None) {
    return;
  }
  let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
  if !IsDefined(player) {
    return;
  }
  let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(game);
  let objID: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
  let reflexes: Float = stats.GetStatValue(objID, gamedataStatType.Reflexes);
  let cool: Float = stats.GetStatValue(objID, gamedataStatType.Cool);
  let body: Float = stats.GetStatValue(objID, gamedataStatType.Strength);
  let ta: Float = stats.GetStatValue(objID, gamedataStatType.TechnicalAbility);

  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }

  switch kind {
    case TDO_AttunementKind.Shrike:
      if TDOConfig.ShrikeEnabled() {
        while ArraySize(fv) < 2 { ArrayPush(fv, 0.0); }
        fv[1] = reflexes * 0.1;
      }
      break;
    case TDO_AttunementKind.Tanto:
      if TDOConfig.TantoEnabled() {
        while ArraySize(fv) < 4 { ArrayPush(fv, 0.0); }
        fv[1] = reflexes * 0.25;
        fv[3] = reflexes * 1.0;
      }
      break;
    case TDO_AttunementKind.WarpDancer:
      if TDOConfig.WarpDancerEnabled() {
        while ArraySize(fv) < 4 { ArrayPush(fv, 0.0); }
        let scale: Float = TDO_Sandy_NewTierScale(TDO_WarpDancer_TierForItemTDB(itemTDB), 3);
        fv[0] = 0.05 * scale;
        fv[1] = cool * fv[0];
        fv[2] = 1.65 * scale;
        fv[3] = cool * fv[2];
      }
      break;
    case TDO_AttunementKind.Fusillade:
      while ArraySize(fv) < 2 { ArrayPush(fv, 0.0); }
      fv[0] = TDO_Fusillade_RefillPerReflex(TDO_Fusillade_TierForItemTDB(itemTDB));
      fv[1] = MinF(reflexes * fv[0], TDOConfig.FusilladeAmmoRefillMaxChancePct());
      break;
    case TDO_AttunementKind.KurosawaBody:
      while ArraySize(fv) < 2 { ArrayPush(fv, 0.0); }
      let kurosawaTier: Int32 = TDO_Kurosawa_TierForItemTDB(itemTDB);
      fv[0] = TDO_Kurosawa_GetRefundPerBody(kurosawaTier);
      fv[1] = TDO_Kurosawa_GetBodyRefund(body, kurosawaTier);
      break;
    case TDO_AttunementKind.Falcon:
      if TDOConfig.FalconEnabled() {
        while ArraySize(fv) < 5 { ArrayPush(fv, 0.0); }
        let scale: Float = TDO_Sandy_NewTierScale(TDO_Falcon_TierForItemTDB(itemTDB), 5);
        fv[0] = 0.1 * scale;
        fv[1] = ta * fv[0];
        fv[2] = 0.5 * scale;
        fv[4] = 10.0 * scale;
        fv[3] = MinF(ta * fv[2], fv[4]);
      }
      break;
    case TDO_AttunementKind.Quantum:
    case TDO_AttunementKind.QuantumAdvanced:
      while ArraySize(fv) < 4 { ArrayPush(fv, 0.0); }
      let quantumTier: Int32 = TDO_Quantum_TierForTDB(itemTDB);
      fv[0] = TDO_Quantum_GetMalwareDurationPerCool(quantumTier);
      fv[1] = MinF(cool * fv[0], MaxF(0.0, TDOConfig.QuantumMalwareDurationCap() - TDO_Quantum_GetMalwareBaseDuration(quantumTier)));
      fv[2] = TDO_Quantum_GetRangePerCool(quantumTier);
      fv[3] = cool * fv[2];
      break;
    case TDO_AttunementKind.Sogimsu:
      while ArraySize(fv) < 2 { ArrayPush(fv, 0.0); }
      fv[1] = cool * fv[0];
      break;
    case TDO_AttunementKind.Juggernaut:
      if ArraySize(fv) == 4 {
        fv[2] = body * 0.02 * fv[0];
        fv[3] = body * 0.02 * fv[1];
      }
      break;
    case TDO_AttunementKind.Pyrolith:
      while ArraySize(fv) < 2 { ArrayPush(fv, 0.0); }
      fv[1] = ta * fv[0];
      break;
    case TDO_AttunementKind.Apogee:
      if TDOConfig.ApogeeEnabled() {
        while ArraySize(fv) < 2 { ArrayPush(fv, 0.0); }
        fv[0] = TDOConfig.ApogeeReflexSurvivalPerPoint();
        fv[1] = MinF(reflexes * TDOConfig.ApogeeReflexSurvivalPerPoint(), TDOConfig.ApogeeReflexSurvivalCap());
      }
      break;
  }

  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Shrike_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK1") { return 1; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK1Plus") { return 2; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK2") { return 3; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK2Plus") { return 4; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK3") { return 5; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK3Plus") { return 6; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK4") { return 7; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK4Plus") { return 8; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC1MK4PlusPlus") { return 9; }
  return 0;
}

public func TDO_Shrike_MarksForTier(tier: Int32) -> Int32 {
  if tier <= 2 { return 2; }
  if tier <= 4 { return 3; }
  if tier <= 6 { return 4; }
  return 5;
}

public func TDO_Shrike_InjectActiveCardLiveValues(game: GameInstance, itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) { return; }
  if !TDOConfig.ShrikeEnabled() { return; }
  let tier: Int32 = TDO_Shrike_TierForItemTDB(itemTDB);
  if tier <= 0 { return; }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  while ArraySize(fv) < 8 { ArrayPush(fv, 0.0); }
  fv[0] = TDOConfig.LerpTier(TDOConfig.ShrikeSlowTimeMinPct(), TDOConfig.ShrikeSlowTimeMaxPct(), tier, 9);
  fv[3] = TDOConfig.LerpTier(TDOConfig.ShrikeRechargeMin(), TDOConfig.ShrikeRechargeMax(), tier, 9);
  fv[4] = TDOConfig.LerpTier(10.0, 30.0, tier, 9);
  fv[5] = Cast<Float>(TDO_Shrike_MarksForTier(tier));
  fv[6] = TDOConfig.LerpTier(TDOConfig.ShrikeDurationMin(), TDOConfig.ShrikeDurationMax(), tier, 9);
  fv[7] = TDO_Shrike_GetMarkRange();
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Tanto_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK1") { return 1; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK1Plus") { return 2; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK2") { return 3; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK2Plus") { return 4; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK3") { return 5; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK3Plus") { return 6; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK4") { return 7; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK4Plus") { return 8; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC2MK4PlusPlus") { return 9; }
  return 0;
}

public func TDO_Tanto_ChargesForTier(tier: Int32) -> Int32 {
  if tier <= 2 { return 1; }
  if tier <= 4 { return 2; }
  if tier <= 6 { return 3; }
  return 4;
}

public func TDO_Tanto_InjectActiveCardLiveValues(game: GameInstance, itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) { return; }
  if !TDOConfig.TantoEnabled() { return; }
  let tier: Int32 = TDO_Tanto_TierForItemTDB(itemTDB);
  if tier <= 0 { return; }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  while ArraySize(fv) < 7 { ArrayPush(fv, 0.0); }
  fv[0] = TDOConfig.LerpTier(TDOConfig.TantoSlowTimeMinPct(), TDOConfig.TantoSlowTimeMaxPct(), tier, 9);
  fv[1] = TDOConfig.LerpTier(TDOConfig.TantoCritChanceMin(), TDOConfig.TantoCritChanceMax(), tier, 9);
  fv[2] = TDOConfig.LerpTier(TDOConfig.TantoCritDmgMin(), TDOConfig.TantoCritDmgMax(), tier, 9);
  fv[3] = TDOConfig.LerpTier(TDOConfig.TantoDurationMin(), TDOConfig.TantoDurationMax(), tier, 9);
  fv[5] = Cast<Float>(TDO_Tanto_ChargesForTier(tier));
  fv[6] = TDOConfig.LerpTier(TDOConfig.TantoRechargeMin(), TDOConfig.TantoRechargeMax(), tier, 9);
  let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
  if IsDefined(player) {
    let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(game);
    let reflexes: Float = stats.GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.Reflexes);
    let tpRange: Float = TDOConfig.TantoTeleportBaseRange() + reflexes * TDOConfig.TantoTeleportRangePerReflexes();
    let tpMax: Float = TDOConfig.TantoTeleportMaxRange();
    if tpRange > tpMax { tpRange = tpMax; }
    fv[4] = tpRange;
  } else {
    fv[4] = TDOConfig.TantoTeleportBaseRange();
  }
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_WarpDancer_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) { return; }
  if !TDOConfig.WarpDancerEnabled() { return; }
  let tier: Int32 = TDO_WarpDancer_TierForItemTDB(itemTDB);
  if tier <= 0 { return; }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  while ArraySize(fv) < 9 { ArrayPush(fv, 0.0); }
  fv[0] = TDO_Sandy_NativeTierValue(TDOConfig.WarpDancerSlowTimeMinPct(), TDOConfig.WarpDancerSlowTimeMaxPct(), tier, 3, false);
  fv[4] = TDO_Sandy_NativeTierValue(TDOConfig.WarpDancerDurationMin(), TDOConfig.WarpDancerDurationMax(), tier, 3, false);
  fv[5] = TDO_Sandy_NativeTierValue(TDOConfig.WarpDancerMoveSpeedMin(), TDOConfig.WarpDancerMoveSpeedMax(), tier, 3, false);
  fv[7] = TDO_Sandy_NativeTierValue(TDOConfig.WarpDancerRechargeMin(), TDOConfig.WarpDancerRechargeMax(), tier, 3, true);
  fv[8] = TDOConfig.WarpDancerRewindDurationSec();
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Falcon_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) { return; }
  if !TDOConfig.FalconEnabled() { return; }
  let tier: Int32 = TDO_Falcon_TierForItemTDB(itemTDB);
  if tier <= 0 { return; }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  while ArraySize(fv) < 8 { ArrayPush(fv, 0.0); }
  fv[0] = TDO_Sandy_NativeTierValue(TDOConfig.FalconSlowTimeMinPct(), TDOConfig.FalconSlowTimeMaxPct(), tier, 5, false);
  fv[6] = TDO_Sandy_NativeTierValue(TDOConfig.FalconDurationMin(), TDOConfig.FalconDurationMax(), tier, 5, false);
  fv[7] = TDO_Sandy_NativeTierValue(TDOConfig.FalconRechargeMin(), TDOConfig.FalconRechargeMax(), tier, 5, true);
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

public func TDO_Apogee_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.AdvancedSandevistanApogee") { return 1; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanApogeePlus") { return 2; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanApogeePlusPlus") { return 3; }
  return 0;
}

public func TDO_Apogee_InjectActiveCardLiveValues(itemTDB: TweakDBID, dataPackage: ref<UILocalizationDataPackage>) -> Void {
  if !IsDefined(dataPackage) { return; }
  if !TDOConfig.ApogeeEnabled() { return; }
  let tier: Int32 = TDO_Apogee_TierForItemTDB(itemTDB);
  if tier <= 0 { return; }
  let fv: array<Float> = dataPackage.floatValues;
  if ArraySize(fv) == 0 { return; }
  if ArraySize(fv) == 1 {
    fv[0] = TDOConfig.LerpTier(TDOConfig.ApogeeRechargeMin(), TDOConfig.ApogeeRechargeMax(), tier, 3);
    dataPackage.floatValues = fv;
    dataPackage.InvalidateTextParams();
    return;
  }
  while ArraySize(fv) < 7 { ArrayPush(fv, 0.0); }
  fv[0] = TDOConfig.ApogeeStillSlowPct();
  fv[1] = TDOConfig.LerpTier(TDOConfig.ApogeeHeadshotMin(), TDOConfig.ApogeeHeadshotMax(), tier, 3);
  fv[2] = TDOConfig.LerpTier(TDOConfig.ApogeeCritChanceMin(), TDOConfig.ApogeeCritChanceMax(), tier, 3);
  fv[3] = TDOConfig.LerpTier(TDOConfig.ApogeeCritDmgMin(), TDOConfig.ApogeeCritDmgMax(), tier, 3);
  fv[4] = 0.0;
  fv[5] = 0.0;
  fv[6] = TDOConfig.LerpTier(TDOConfig.ApogeeRechargeMin(), TDOConfig.ApogeeRechargeMax(), tier, 3);
  dataPackage.floatValues = fv;
  dataPackage.InvalidateTextParams();
}

@wrapMethod(UIInventoryItemModsManager)
private final func FetchModsDataPackages(inventoryItem: wref<UIInventoryItem>) -> Void {
  wrappedMethod(inventoryItem);
  if !IsDefined(inventoryItem) {
    return;
  }
  let itemTDB: TweakDBID = inventoryItem.GetTweakDBID();
  let owner: wref<GameObject> = inventoryItem.GetOwner();
  if !IsDefined(owner) {
    return;
  }
  let game: GameInstance = owner.GetGame();
  let i: Int32 = 0;
  let limit: Int32 = ArraySize(this.m_mods);
  while i < limit {
    let modData: ref<UIInventoryItemModDataPackage> = this.m_mods[i] as UIInventoryItemModDataPackage;
    if IsDefined(modData) {
      if IsDefined(modData.AttunementData) {
        TDO_Attunement_InjectLiveTotal(game, itemTDB, modData.DataPackage);
      } else {
        TDO_Pyrolith_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Juggernaut_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Sogimsu_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Quantum_InjectActiveCardLiveValues(game, itemTDB, modData.DataPackage);
        TDO_Fusillade_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Kurosawa_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Shrike_InjectActiveCardLiveValues(game, itemTDB, modData.DataPackage);
        TDO_Tanto_InjectActiveCardLiveValues(game, itemTDB, modData.DataPackage);
        TDO_WarpDancer_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Falcon_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
        TDO_Apogee_InjectActiveCardLiveValues(itemTDB, modData.DataPackage);
      }
    }
    i += 1;
  }
}

@wrapMethod(MinimalItemTooltipData)
public final static func GetModsDataPackages(itemData: wref<gameItemData>, itemRecord: wref<Item_Record>, displayContext: InventoryTooltipDisplayContext, opt parentItemData: wref<gameItemData>, opt slotID: TweakDBID, mods: script_ref<array<ref<MinimalItemTooltipModData>>>) -> Void {
  wrappedMethod(itemData, itemRecord, displayContext, parentItemData, slotID, mods);
  if !IsDefined(itemRecord) {
    return;
  }
  let itemTDB: TweakDBID = itemRecord.GetRecordID();
  let game: GameInstance = GetGameInstance();
  let i: Int32 = 0;
  let limit: Int32 = ArraySize(Deref(mods));
  while i < limit {
    let modData: ref<MinimalItemTooltipModRecordData> = Deref(mods)[i] as MinimalItemTooltipModRecordData;
    if IsDefined(modData) {
      if IsDefined(modData.attunementData) {
        TDO_Attunement_InjectLiveTotal(game, itemTDB, modData.dataPackage);
      } else {
        TDO_Pyrolith_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Juggernaut_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Sogimsu_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Quantum_InjectActiveCardLiveValues(game, itemTDB, modData.dataPackage);
        TDO_Fusillade_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Kurosawa_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Shrike_InjectActiveCardLiveValues(game, itemTDB, modData.dataPackage);
        TDO_Tanto_InjectActiveCardLiveValues(game, itemTDB, modData.dataPackage);
        TDO_WarpDancer_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Falcon_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
        TDO_Apogee_InjectActiveCardLiveValues(itemTDB, modData.dataPackage);
      }
    }
    i += 1;
  }
}
