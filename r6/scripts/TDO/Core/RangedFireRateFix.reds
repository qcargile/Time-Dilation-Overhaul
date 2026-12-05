@addField(PlayerPuppet)
public let m_tdoFusilladeRampHits: Int32;

@addField(PlayerPuppet)
public let m_tdoFusilladeShotInFlight: Bool;

public func TDO_Fusillade_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_FusilladeUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_FusilladeUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.TDO_Fusillade") { return 3; }
  if Equals(itemTDB, t"Items.TDO_FusilladePlus") { return 4; }
  if Equals(itemTDB, t"Items.TDO_FusilladeEpic") { return 5; }
  if Equals(itemTDB, t"Items.TDO_FusilladeEpicPlus") { return 6; }
  if Equals(itemTDB, t"Items.TDO_FusilladeLegendary") { return 7; }
  if Equals(itemTDB, t"Items.TDO_FusilladeLegendaryPlus") { return 8; }
  if Equals(itemTDB, t"Items.TDO_FusilladeLegendaryPlusPlus") { return 9; }
  return 0;
}

public func TDO_Fusillade_TierSteps(tier: Int32) -> Int32 {
  return tier - Clamp(tier, 3, 4);
}

public func TDO_Fusillade_IsEquipped(player: ref<PlayerPuppet>) -> Bool {
  return TDO_Fusillade_GetEquippedTier(player) > 0;
}

public func TDO_Fusillade_GetEquippedTier(player: ref<PlayerPuppet>) -> Int32 {
  if !IsDefined(player) {
    return 0;
  }
  let data: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
  if !IsDefined(data) {
    return 0;
  }
  let slotCount: Int32 = data.GetNumberOfSlots(gamedataEquipmentArea.SystemReplacementCW, true);
  let slot: Int32 = 0;
  while slot < slotCount {
    let itemID: ItemID = data.GetItemInEquipSlot(gamedataEquipmentArea.SystemReplacementCW, slot);
    if ItemID.IsValid(itemID) {
      let tier: Int32 = TDO_Fusillade_TierForItemTDB(ItemID.GetTDBID(itemID));
      if tier > 0 {
        return tier;
      }
    }
    slot += 1;
  }
  return 0;
}

public func TDO_Fusillade_IsSandyActive(player: ref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) {
    return false;
  }
  let bb: ref<IBlackboard> = player.GetPlayerStateMachineBlackboard();
  if !IsDefined(bb) {
    return false;
  }
  let td: Int32 = bb.GetInt(GetAllBlackboardDefs().PlayerStateMachine.TimeDilation);
  return td == EnumInt(gamePSMTimeDilation.Sandevistan);
}

public func TDO_Fusillade_IsMechanicActive(player: ref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) {
    return false;
  }
  if !TDOConfig.FusilladeFireRateRealTimeEnabled() {
    return false;
  }
  if !TDO_Fusillade_IsEquipped(player) {
    return false;
  }
  return TDO_Fusillade_IsSandyActive(player);
}

public func TDO_Fusillade_RampStart(tier: Int32) -> Float {
  let start: Float = tier < 4 ? TDOConfig.FusilladeRampStartMin() : TDOConfig.FusilladeRampStartMax();
  return MinF(1.0, TDOConfig.ScaleQuality(start, TDO_Fusillade_TierSteps(tier)));
}

public func TDO_Fusillade_FireRate(tier: Int32) -> Float {
  return 1.0 + TDOConfig.ScaleQuality(TDOConfig.FusilladeFireRateMult() - 1.0, TDO_Fusillade_TierSteps(tier));
}

public func TDO_Fusillade_RampStep(tier: Int32) -> Float {
  return MinF(1.0, TDOConfig.ScaleQuality(TDOConfig.FusilladeRampStep(), TDO_Fusillade_TierSteps(tier)));
}

public func TDO_Fusillade_RefillPerReflex(tier: Int32) -> Float {
  return TDOConfig.ScaleQuality(TDOConfig.FusilladeAmmoRefillPerReflexes(), TDO_Fusillade_TierSteps(tier));
}

public func TDO_Fusillade_GetRampFraction(player: ref<PlayerPuppet>, tier: Int32) -> Float {
  let frac: Float = TDO_Fusillade_RampStart(tier) + Cast<Float>(player.m_tdoFusilladeRampHits) * TDO_Fusillade_RampStep(tier);
  return ClampF(frac, 0.0, 1.0);
}

public func TDO_Fusillade_TryRefill(player: ref<PlayerPuppet>, rampFraction: Float, tier: Int32) -> Void {
  if !TDOConfig.FusilladeAmmoRefillEnabled() {
    return;
  }
  let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(player.GetGame());
  let reflexes: Float = stats.GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.Reflexes);
  let chance: Float = reflexes * TDO_Fusillade_RefillPerReflex(tier);
  let maxChance: Float = TDOConfig.FusilladeAmmoRefillMaxChancePct();
  if chance > maxChance {
    chance = maxChance;
  }
  chance = chance * rampFraction;
  if chance <= 0.0 {
    return;
  }
  let roll: Float = RandRangeF(0.0, 100.0);
  if roll >= chance {
    return;
  }
  let weapon: wref<WeaponObject> = GameObject.GetActiveWeapon(player);
  if !IsDefined(weapon) {
    return;
  }
  let capacity: Int32 = Cast<Int32>(WeaponObject.GetMagazineCapacity(weapon));
  let current: Int32 = Cast<Int32>(WeaponObject.GetMagazineAmmoCount(weapon));
  if current >= capacity {
    return;
  }
  let refundEvent: ref<SetAmmoCountEvent> = new SetAmmoCountEvent();
  refundEvent.ammoTypeID = WeaponObject.GetAmmoType(weapon);
  refundEvent.count = Cast<Uint32>(current + 1);
  weapon.QueueEvent(refundEvent);
}

@wrapMethod(DefaultTransition)
protected final const func CalcCycleTimeDeltaFactor(cycleTime: Float, scriptInterface: ref<StateGameScriptInterface>) -> Float {
  if !IsDefined(this as WeaponTransition) && !IsDefined(this as ShootTransition) {
    return wrappedMethod(cycleTime, scriptInterface);
  };
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  let globalTimeDilation: Float = scriptInterface.GetTimeSystem().GetActiveTimeDilation();
  if globalTimeDilation <= 0.00 || globalTimeDilation >= 1.00 {
    return wrappedMethod(cycleTime, scriptInterface);
  };
  if IsDefined(player) && player.m_warpDancerPhase == 1 {
    return 1.00 / globalTimeDilation;
  };
  if !TDOConfig.FusilladeFireRateRealTimeEnabled() {
    return wrappedMethod(cycleTime, scriptInterface);
  };
  if !scriptInterface.GetTimeSystem().IsTimeDilationActive(n"sandevistan") {
    return wrappedMethod(cycleTime, scriptInterface);
  };
  let tier: Int32 = TDO_Fusillade_GetEquippedTier(player);
  if tier == 0 {
    return wrappedMethod(cycleTime, scriptInterface);
  };
  return (1.00 / globalTimeDilation) * TDO_Fusillade_FireRate(tier);
}

@wrapMethod(ShootEvents)
protected final func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if !TDO_Fusillade_IsMechanicActive(player) {
    return;
  }
  if player.m_tdoFusilladeShotInFlight {
    player.m_tdoFusilladeRampHits = 0;
  }
  player.m_tdoFusilladeShotInFlight = true;
}

@wrapMethod(StatPoolsManager)
public final static func ApplyDamage(hitEvent: ref<gameHitEvent>, forReal: Bool, out valuesLost: array<SDamageDealt>) -> Void {
  if !forReal {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
  if !IsDefined(instigator) || !instigator.IsPlayer() {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let player: ref<PlayerPuppet> = instigator as PlayerPuppet;
  let tier: Int32 = TDOConfig.FusilladeFireRateRealTimeEnabled() ? TDO_Fusillade_GetEquippedTier(player) : 0;
  if tier == 0 || !TDO_Fusillade_IsSandyActive(player) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  if !Equals(hitEvent.attackData.GetAttackType(), gamedataAttackType.Ranged) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let target: ref<GameObject> = hitEvent.target;
  if !IsDefined(target) || target.IsPlayer() {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  player.m_tdoFusilladeShotInFlight = false;
  let npc: ref<NPCPuppet> = target as NPCPuppet;
  if !IsDefined(npc) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let frac: Float = TDO_Fusillade_GetRampFraction(player, tier);
  hitEvent.attackComputed.MultAttackValue(frac);
  wrappedMethod(hitEvent, forReal, valuesLost);
  player.m_tdoFusilladeRampHits += 1;
  TDO_Fusillade_TryRefill(player, frac, tier);
}

@wrapMethod(SandevistanEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if IsDefined(player) {
    player.m_tdoFusilladeRampHits = 0;
    player.m_tdoFusilladeShotInFlight = false;
  }
}
