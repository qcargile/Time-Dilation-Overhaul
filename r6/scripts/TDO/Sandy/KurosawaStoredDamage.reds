module TDO.Sandy

import TDO.Logging.*

@addField(PlayerPuppet)
public let m_tdoKurosawaSandyActive: Bool;

@addField(PlayerPuppet)
public let m_tdoKurosawaSlowedNPCs: array<EntityID>;

@addField(PlayerPuppet)
public let m_tdoKurosawaPOPed: array<EntityID>;

@addField(PlayerPuppet)
public let m_tdoKurosawaRemaining: Float;

@addField(PlayerPuppet)
public let m_tdoKurosawaTickID: DelayID;

@addField(PlayerPuppet)
public let m_tdoKurosawaActivation: Uint32;

@addField(PlayerPuppet)
public let m_tdoKurosawaSession: Uint32;

@wrapMethod(NewPerkFinisherCondition)
public final const func Test(const activatorObject: wref<GameObject>, const hotSpotObject: wref<GameObject>) -> Bool {
  let result: Bool = wrappedMethod(activatorObject, hotSpotObject);
  if !result {
    return false;
  }
  let player: ref<PlayerPuppet> = activatorObject as PlayerPuppet;
  if !IsDefined(player) {
    return result;
  }
  if !player.m_tdoKurosawaSandyActive {
    return result;
  }
  if ArrayContains(player.m_tdoKurosawaSlowedNPCs, hotSpotObject.GetEntityID()) {
    return result;
  }
  return false;
}

public func TDO_Kurosawa_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_KurosawaUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_KurosawaUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.TDO_KurosawaRare") { return 3; }
  if Equals(itemTDB, t"Items.TDO_KurosawaRarePlus") { return 4; }
  if Equals(itemTDB, t"Items.TDO_Kurosawa") { return 5; }
  if Equals(itemTDB, t"Items.TDO_KurosawaPlus") { return 6; }
  if Equals(itemTDB, t"Items.TDO_KurosawaLegendary") { return 7; }
  if Equals(itemTDB, t"Items.TDO_KurosawaLegendaryPlus") { return 8; }
  if Equals(itemTDB, t"Items.TDO_KurosawaLegendaryPlusPlus") { return 9; }
  return 0;
}

public func TDO_Kurosawa_TierSteps(tier: Int32) -> Int32 {
  return tier - Clamp(tier, 5, 6);
}

public func TDO_Kurosawa_IsEquipped(player: ref<PlayerPuppet>) -> Bool {
  return TDO_Kurosawa_GetEquippedTier(player) > 0;
}

public func TDO_Kurosawa_IsActive(player: ref<PlayerPuppet>) -> Bool {
  if !IsDefined(player) {
    return false;
  }
  if !player.m_tdoKurosawaSandyActive {
    return false;
  }
  return TDO_Kurosawa_IsEquipped(player);
}

public func TDO_Kurosawa_GetHealPct(tier: Int32) -> Float {
  let heal: Float = tier < 6 ? TDOConfig.KurosawaPOPHealPctBase() : TDOConfig.KurosawaPOPHealPctPlus();
  return MinF(100.0, TDOConfig.ScaleQuality(heal, TDO_Kurosawa_TierSteps(tier)));
}

public func TDO_Kurosawa_GetDuration(tier: Int32) -> Float {
  return TDOConfig.ScaleQuality(TDOConfig.KurosawaDuration(), TDO_Kurosawa_TierSteps(tier));
}

public func TDO_Kurosawa_GetSlow(tier: Int32) -> Float {
  return 1.0 - MinF(0.99, TDOConfig.ScaleQuality(1.0 - TDOConfig.KurosawaIndividualSlowMult(), TDO_Kurosawa_TierSteps(tier)));
}

public func TDO_Kurosawa_GetEquippedTier(player: ref<PlayerPuppet>) -> Int32 {
  if !IsDefined(player) {
    return 0;
  }
  let data: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
  if !IsDefined(data) {
    return 0;
  }
  let slotCount: Int32 = data.GetNumberOfSlots(gamedataEquipmentArea.SystemReplacementCW, true);
  let slot: Int32 = 0;
  let tier: Int32 = 0;
  while slot < slotCount {
    let itemID: ItemID = data.GetItemInEquipSlot(gamedataEquipmentArea.SystemReplacementCW, slot);
    if ItemID.IsValid(itemID) {
      tier = Max(tier, TDO_Kurosawa_TierForItemTDB(ItemID.GetTDBID(itemID)));
    }
    slot += 1;
  }
  return tier;
}

public func TDO_Kurosawa_GetRefundPerBody(tier: Int32) -> Float {
  let cap: Float = TDOConfig.KurosawaAttunementPerAttrCapPct();
  if cap <= 0.0 {
    return 0.0;
  }
  let perBody: Float = TDOConfig.KurosawaAttunementPerPointPct() * TDOConfig.KurosawaPOPRefundAttunementBonus() / cap;
  return TDOConfig.ScaleQuality(perBody, TDO_Kurosawa_TierSteps(tier));
}

public func TDO_Kurosawa_GetBodyRefund(body: Float, tier: Int32) -> Float {
  let maxBonus: Float = TDOConfig.ScaleQuality(TDOConfig.KurosawaPOPRefundAttunementBonus(), TDO_Kurosawa_TierSteps(tier));
  return ClampF(body * TDO_Kurosawa_GetRefundPerBody(tier), 0.0, maxBonus);
}

public func TDO_Kurosawa_ComputePOPRefund(player: ref<PlayerPuppet>) -> Float {
  let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(player.GetGame());
  let body: Float = stats.GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.Strength);
  let tier: Int32 = TDO_Kurosawa_GetEquippedTier(player);
  return TDOConfig.ScaleQuality(TDOConfig.KurosawaPOPRefundBase(), TDO_Kurosawa_TierSteps(tier)) + TDO_Kurosawa_GetBodyRefund(body, tier);
}

public func TDO_Kurosawa_ApplySlowToNPC(npc: ref<NPCPuppet>, player: ref<PlayerPuppet>) -> Void {
  if !IsDefined(npc) || !IsDefined(player) {
    return;
  }
  if TDO_IsPlayerInVehicle(player) {
    return;
  }
  npc.SetIndividualTimeDilation(n"TDO_KurosawaSlow", TDO_Kurosawa_GetSlow(TDO_Kurosawa_GetEquippedTier(player)), TDOConfig.KurosawaSlowDuration(), n"None", n"None", false, false);
  StatusEffectHelper.ApplyStatusEffect(npc, t"StatusEffects.TDO_KurosawaSlowMark");
  let id: EntityID = npc.GetEntityID();
  if !ArrayContains(player.m_tdoKurosawaSlowedNPCs, id) {
    ArrayPush(player.m_tdoKurosawaSlowedNPCs, id);
  }
}

public func TDO_Kurosawa_ClearAllSlows(player: ref<PlayerPuppet>) -> Void {
  if !IsDefined(player) {
    return;
  }
  let gi: GameInstance = player.GetGame();
  let i: Int32 = 0;
  while i < ArraySize(player.m_tdoKurosawaSlowedNPCs) {
    let id: EntityID = player.m_tdoKurosawaSlowedNPCs[i];
    let npc: ref<NPCPuppet> = GameInstance.FindEntityByID(gi, id) as NPCPuppet;
    if IsDefined(npc) {
      npc.UnsetIndividualTimeDilation();
      StatusEffectHelper.RemoveStatusEffect(npc, t"StatusEffects.TDO_KurosawaSlowMark");
    }
    i += 1;
  }
  ArrayClear(player.m_tdoKurosawaSlowedNPCs);
}

public func TDO_Kurosawa_End(player: ref<PlayerPuppet>) -> Void {
  player.m_tdoKurosawaSandyActive = false;
  player.m_tdoKurosawaActivation += 1u;
  if player.m_tdoKurosawaTickID != GetInvalidDelayID() {
    GameInstance.GetDelaySystem(player.GetGame()).CancelCallback(player.m_tdoKurosawaTickID);
    player.m_tdoKurosawaTickID = GetInvalidDelayID();
  }
  TDO_Kurosawa_ClearAllSlows(player);
  ArrayClear(player.m_tdoKurosawaPOPed);
}

@wrapMethod(PlayerPuppet)
protected cb func OnDetach() -> Bool {
  this.m_tdoKurosawaSession += 1u;
  TDO_Kurosawa_End(this);
  return wrappedMethod();
}

public class TDO_KurosawaKillCheck extends DelayCallback {

  public let m_player: wref<PlayerPuppet>;
  public let m_session: Uint32;
  public let m_npcID: EntityID;
  public let m_attempt: Int32;

  public func Call() -> Void {
    if !IsDefined(this.m_player) || this.m_player.IsDead() || this.m_session != this.m_player.m_tdoKurosawaSession || !TDOConfig.KurosawaEnabled() || !TDO_Kurosawa_IsEquipped(this.m_player) {
      return;
    }
    let gi: GameInstance = this.m_player.GetGame();
    let npc: ref<NPCPuppet> = GameInstance.FindEntityByID(gi, this.m_npcID) as NPCPuppet;
    if !IsDefined(npc) {
      return;
    }
    if ArrayContains(this.m_player.m_tdoKurosawaPOPed, this.m_npcID) {
      return;
    }
    if !npc.IsDead() && !ScriptedPuppet.IsDefeated(npc) {
      if this.m_attempt < 3 {
        let retry: ref<TDO_KurosawaKillCheck> = new TDO_KurosawaKillCheck();
        retry.m_player = this.m_player;
        retry.m_session = this.m_session;
        retry.m_npcID = this.m_npcID;
        retry.m_attempt = this.m_attempt + 1;
        GameInstance.GetDelaySystem(gi).DelayCallback(retry, 0.4, false);
      }
      return;
    }
    ArrayPush(this.m_player.m_tdoKurosawaPOPed, this.m_npcID);
    let refundSeconds: Float = TDO_Kurosawa_ComputePOPRefund(this.m_player);
    if refundSeconds > 0.0 {
      this.m_player.m_tdoKurosawaRemaining += refundSeconds;
    }
    let pop: ref<TDO_KurosawaPOP> = new TDO_KurosawaPOP();
    pop.m_player = this.m_player;
    pop.m_session = this.m_session;
    pop.m_npcID = this.m_npcID;
    GameInstance.GetDelaySystem(gi).DelayCallback(pop, TDOConfig.KurosawaPOPDelay(), false);
  }
}

public class TDO_KurosawaPOP extends DelayCallback {

  public let m_player: wref<PlayerPuppet>;
  public let m_session: Uint32;
  public let m_npcID: EntityID;

  public func Call() -> Void {
    if !IsDefined(this.m_player) || this.m_player.IsDead() || this.m_session != this.m_player.m_tdoKurosawaSession || !TDOConfig.KurosawaEnabled() || !TDO_Kurosawa_IsEquipped(this.m_player) {
      return;
    }
    let gi: GameInstance = this.m_player.GetGame();
    let npc: ref<NPCPuppet> = GameInstance.FindEntityByID(gi, this.m_npcID) as NPCPuppet;
    if IsDefined(npc) {
      let pos: Vector4 = npc.GetWorldPosition();
      DismembermentComponent.RequestDismemberment(npc, gameDismBodyPart.HEAD, gameDismWoundType.COARSE, pos, true);
      DismembermentComponent.RequestDismemberment(npc, gameDismBodyPart.BODY, gameDismWoundType.COARSE, pos, true);
      GameObjectEffectHelper.StartEffectEvent(npc, n"finisher_katana_02");
      GameObjectEffectHelper.StartEffectEvent(npc, n"blood_headshot");
      GameObjectEffectHelper.StartEffectEvent(npc, n"takedown_aerial_front_blood_ground");
    }
    let healPct: Float = TDO_Kurosawa_GetHealPct(TDO_Kurosawa_GetEquippedTier(this.m_player));
    if healPct > 0.0 {
      let pools: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
      let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
      let playerStatsID: StatsObjectID = Cast<StatsObjectID>(this.m_player.GetEntityID());
      let maxHP: Float = stats.GetStatValue(playerStatsID, gamedataStatType.Health);
      let healAmount: Float = maxHP * (healPct / 100.0);
      pools.RequestChangingStatPoolValue(playerStatsID, gamedataStatPoolType.Health, healAmount, this.m_player, false, false);
    }
  }
}

public class TDO_KurosawaReAssertCallback extends DelayCallback {
  public let m_player: wref<PlayerPuppet>;
  public let m_activation: Uint32;
  public let m_interval: Float;

  public func Call() -> Void {
    if !IsDefined(this.m_player) || this.m_activation != this.m_player.m_tdoKurosawaActivation {
      return;
    }
    this.m_player.m_tdoKurosawaTickID = GetInvalidDelayID();
    if this.m_player.IsDead() || !TDOConfig.KurosawaEnabled() || !TDO_Kurosawa_IsActive(this.m_player) {
      TDO_Kurosawa_End(this.m_player);
      return;
    }
    let gi: GameInstance = this.m_player.GetGame();
    let tier: Int32 = TDO_Kurosawa_GetEquippedTier(this.m_player);
    let slow: Float = TDO_Kurosawa_GetSlow(tier);
    let i: Int32 = 0;
    while i < ArraySize(this.m_player.m_tdoKurosawaSlowedNPCs) {
      let npc: ref<NPCPuppet> = GameInstance.FindEntityByID(gi, this.m_player.m_tdoKurosawaSlowedNPCs[i]) as NPCPuppet;
      if IsDefined(npc) && !npc.IsDead() && !npc.HasIndividualTimeDilation(n"TDO_KurosawaSlow") {
        npc.SetIndividualTimeDilation(n"TDO_KurosawaSlow", slow, TDOConfig.KurosawaSlowDuration(), n"None", n"None", false, false);
      }
      i += 1;
    }
    let baseDur: Float = TDO_Kurosawa_GetDuration(tier);
    this.m_player.m_tdoKurosawaRemaining -= this.m_interval;
    let poolPct: Float = ClampF(this.m_player.m_tdoKurosawaRemaining / baseDur * 100.0, 0.0, 100.0);
    GameInstance.GetStatPoolsSystem(gi).RequestSettingStatPoolValue(Cast<StatsObjectID>(this.m_player.GetEntityID()), gamedataStatPoolType.SandevistanCharge, poolPct, null);
    TDOTrace("Kurosawa", "remaining=" + ToString(this.m_player.m_tdoKurosawaRemaining) + " pool=" + ToString(poolPct));
    if this.m_player.m_tdoKurosawaRemaining <= 0.0 {
      return;
    }
    let next: ref<TDO_KurosawaReAssertCallback> = new TDO_KurosawaReAssertCallback();
    next.m_player = this.m_player;
    next.m_activation = this.m_activation;
    next.m_interval = this.m_interval;
    this.m_player.m_tdoKurosawaTickID = GameInstance.GetDelaySystem(gi).DelayCallback(next, this.m_interval, false);
  }
}

@wrapMethod(SandevistanEvents)
protected func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if IsDefined(player) {
    TDO_Kurosawa_End(player);
    if TDOConfig.KurosawaEnabled() && TDO_Kurosawa_IsEquipped(player) {
      player.m_tdoKurosawaSandyActive = true;
      TDOInfo("Kurosawa", "Sandevistan active (blade slow-transfer armed)");
      player.m_tdoKurosawaRemaining = TDO_Kurosawa_GetDuration(TDO_Kurosawa_GetEquippedTier(player));
      GameInstance.GetStatPoolsSystem(player.GetGame()).RequestSettingStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.SandevistanCharge, 100.0, null);
      let reCb: ref<TDO_KurosawaReAssertCallback> = new TDO_KurosawaReAssertCallback();
      reCb.m_player = player;
      reCb.m_activation = player.m_tdoKurosawaActivation;
      reCb.m_interval = 0.2;
      player.m_tdoKurosawaTickID = GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(reCb, reCb.m_interval, false);
    }
  }
}

@wrapMethod(SandevistanEvents)
protected func OnExit(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if IsDefined(player) {
    TDOInfo("Kurosawa", "Sandevistan ended, slows cleared");
    TDO_Kurosawa_End(player);
  }
}

@wrapMethod(SandevistanEvents)
protected final func OnForcedExit(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if IsDefined(player) {
    TDO_Kurosawa_End(player);
  }
}

@wrapMethod(StatPoolsManager)
public final static func ApplyDamage(hitEvent: ref<gameHitEvent>, forReal: Bool, out valuesLost: array<SDamageDealt>) -> Void {
  if !forReal {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  if !TDOConfig.KurosawaEnabled() {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let target: ref<GameObject> = hitEvent.target;
  if !IsDefined(target) || target.IsPlayer() {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let npc: ref<NPCPuppet> = target as NPCPuppet;
  if !IsDefined(npc) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  if npc.IsBoss() || Equals(npc.GetNPCRarity(), gamedataNPCRarity.MaxTac) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
  if !IsDefined(instigator) || !instigator.IsPlayer() {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let player: ref<PlayerPuppet> = instigator as PlayerPuppet;
  if !IsDefined(player) || !TDO_Kurosawa_IsActive(player) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  if !AttackData.IsMelee(hitEvent.attackData.GetAttackType()) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }

  TDO_Kurosawa_ApplySlowToNPC(npc, player);

  let killCheck: ref<TDO_KurosawaKillCheck> = new TDO_KurosawaKillCheck();
  killCheck.m_player = player;
  killCheck.m_session = player.m_tdoKurosawaSession;
  killCheck.m_npcID = npc.GetEntityID();
  GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(killCheck, 0.15, false);

  wrappedMethod(hitEvent, forReal, valuesLost);
}

@wrapMethod(FinisherAttackEvents)
public final func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  if !TDOConfig.KurosawaEnabled() {
    return;
  }
  let player: ref<PlayerPuppet> = scriptInterface.executionOwner as PlayerPuppet;
  if !IsDefined(player) || !TDO_Kurosawa_IsActive(player) {
    return;
  }
  if !IsDefined(this.stateMachineInitData) {
    return;
  }
  let target: ref<NPCPuppet> = this.stateMachineInitData.target as NPCPuppet;
  if !IsDefined(target) {
    return;
  }
  let id: EntityID = target.GetEntityID();
  if !ArrayContains(player.m_tdoKurosawaSlowedNPCs, id) {
    return;
  }
  if ArrayContains(player.m_tdoKurosawaPOPed, id) {
    return;
  }
  ArrayPush(player.m_tdoKurosawaPOPed, id);

  let refundSeconds: Float = TDO_Kurosawa_ComputePOPRefund(player) * 2.0;
  if refundSeconds > 0.0 {
    player.m_tdoKurosawaRemaining += refundSeconds;
  }

  let healPct: Float = TDO_Kurosawa_GetHealPct(TDO_Kurosawa_GetEquippedTier(player));
  healPct = healPct * 2.0;
  if healPct > 0.0 {
    let gi: GameInstance = player.GetGame();
    let pools: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(gi);
    let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(gi);
    let pid: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
    let maxHP: Float = stats.GetStatValue(pid, gamedataStatType.Health);
    let healAmount: Float = maxHP * (healPct / 100.0);
    pools.RequestChangingStatPoolValue(pid, gamedataStatPoolType.Health, healAmount, player, false, false);
  }
  TDOInfo("Kurosawa", "finisher double-pop on slowed enemy id=" + ToString(id));
}
