module TDO.Sandy

import TDO.Logging.*

@addField(NPCPuppet)
public let m_warpDancerStored: Float;

@addField(NPCPuppet)
public let m_tdoWarpDancerReaction: ref<TDO_WarpDancerHitReaction>;

@addField(NPCPuppet)
public let m_tdoWarpDancerTrackingHit: wref<gameHitEvent>;

@addField(gameHitEvent)
public let m_tdoWarpDancerReaction: ref<TDO_WarpDancerHitReaction>;

@addField(gameHitEvent)
public let m_tdoWarpDancerHitOrigin: Vector4;

@addField(gameHitEvent)
public let m_tdoWarpDancerStoresHealth: Bool;

@addField(gameHitEvent)
public let m_tdoWarpDancerPendingHealth: Float;

@wrapMethod(StatPoolsManager)
public final static func ApplyDamage(hitEvent: ref<gameHitEvent>, forReal: Bool, out valuesLost: array<SDamageDealt>) -> Void {
  if !forReal {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  if !TDOConfig.WarpDancerEnabled() {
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
  let instigator: wref<GameObject> = hitEvent.attackData.GetInstigator();
  if !IsDefined(instigator) || !instigator.IsPlayer() {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  let player: ref<PlayerPuppet> = instigator as PlayerPuppet;
  if !IsDefined(player) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }
  if !TDO_WarpDancer_IsActive(player) {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }

  let damageValue: Float = hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health);
  if damageValue <= 0.0 {
    wrappedMethod(hitEvent, forReal, valuesLost);
    return;
  }

  let storedBefore: Float = npc.m_warpDancerStored;
  hitEvent.m_tdoWarpDancerStoresHealth = true;
  wrappedMethod(hitEvent, forReal, valuesLost);
  hitEvent.m_tdoWarpDancerStoresHealth = false;
  hitEvent.m_tdoWarpDancerPendingHealth = 0.0;

  let attackValues: array<Float> = hitEvent.attackComputed.GetAttackValues();
  let i: Int32 = 0;
  while i < ArraySize(attackValues) {
    attackValues[i] = 0.0;
    i += 1;
  }
  hitEvent.attackComputed.SetAttackValues(attackValues);

  if npc.m_warpDancerStored > storedBefore {
    if NotEquals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat)
      && !IsDefined(hitEvent.attackData.GetSource() as Device)
      && !IsDefined(hitEvent.attackData.GetSource() as VehicleObject)
      && !player.GetTakeOverControlSystem().IsDeviceControlled() {
      if !IsDefined(npc.m_tdoWarpDancerReaction) {
        npc.m_tdoWarpDancerReaction = new TDO_WarpDancerHitReaction();
        npc.m_tdoWarpDancerReaction.victim = npc;
        npc.m_tdoWarpDancerReaction.attacker = player;
      }
      hitEvent.m_tdoWarpDancerReaction = npc.m_tdoWarpDancerReaction;
      let origin: Vector4 = hitEvent.attackData.GetAttackPosition();
      hitEvent.m_tdoWarpDancerHitOrigin = Vector4.IsZero(origin) ? player.GetWorldPosition() : origin;
    }
    TDOTrace("WarpDancer", "stored health dmg=" + ToString(npc.m_warpDancerStored - storedBefore) + " npc=" + ToString(npc.GetEntityID()) + " stored=" + ToString(npc.m_warpDancerStored));
    if !TDO_WarpDancer_TrackedAlready(player, npc) {
      ArrayPush(player.m_warpDancerStoredNPCs, npc);
    }
  }
}

@wrapMethod(StatPoolsManager)
private final static func ApplyDamageSingle(hitEvent: ref<gameHitEvent>, dmgType: gamedataDamageType, initialDamageValue: Float, forReal: Bool, valuesLost: script_ref<[SDamageDealt]>) -> Void {
  if !hitEvent.m_tdoWarpDancerStoresHealth {
    wrappedMethod(hitEvent, dmgType, initialDamageValue, forReal, valuesLost);
    return;
  }

  let wasKillingBlow: Bool = hitEvent.attackData.HasFlag(hitFlag.WasKillingBlow);
  hitEvent.m_tdoWarpDancerPendingHealth = 0.0;
  wrappedMethod(hitEvent, dmgType, initialDamageValue, forReal, valuesLost);
  let healthDamage: Float = hitEvent.m_tdoWarpDancerPendingHealth;
  hitEvent.m_tdoWarpDancerPendingHealth = 0.0;
  if healthDamage <= 0.0 {
    return;
  }

  let absorbed: Float = 0.0;
  let i: Int32 = 0;
  while i < ArraySize(Deref(valuesLost)) {
    if Equals(Deref(valuesLost)[i].affectedStatPool, gamedataStatPoolType.CPO_Armor) || Equals(Deref(valuesLost)[i].affectedStatPool, gamedataStatPoolType.Overshield) {
      absorbed += Deref(valuesLost)[i].value;
    }
    i += 1;
  }

  if absorbed >= initialDamageValue && healthDamage <= 1.0 {
    hitEvent.m_tdoWarpDancerStoresHealth = false;
    StatPoolsManager.DrainStatPool(hitEvent, gamedataStatPoolType.Health, healthDamage);
    hitEvent.m_tdoWarpDancerStoresHealth = true;
    return;
  }

  let npc: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
  npc.m_warpDancerStored += healthDamage;
  i = ArraySize(Deref(valuesLost)) - 1;
  while i >= 0 {
    if Equals(Deref(valuesLost)[i].affectedStatPool, gamedataStatPoolType.Health) {
      ArrayErase(Deref(valuesLost), i);
    }
    i -= 1;
  }
  if !wasKillingBlow {
    hitEvent.attackData.RemoveFlag(hitFlag.WasKillingBlow);
  }
}

@wrapMethod(TargetTrackingExtension)
public final static func OnHit(ownerPuppet: wref<ScriptedPuppet>, evt: ref<gameHitEvent>) -> Void {
  let npc: ref<NPCPuppet> = ownerPuppet as NPCPuppet;
  if !IsDefined(npc) {
    wrappedMethod(ownerPuppet, evt);
    return;
  }
  let previous: wref<gameHitEvent> = npc.m_tdoWarpDancerTrackingHit;
  let reaction: ref<TDO_WarpDancerHitReaction> = IsDefined(evt) ? evt.m_tdoWarpDancerReaction : null;
  if IsDefined(reaction) && IsDefined(reaction.victim) && Equals(npc.GetEntityID(), reaction.victim.GetEntityID())
    && NotEquals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat) {
    npc.m_tdoWarpDancerTrackingHit = evt;
  } else {
    if !IsDefined(previous) {
      wrappedMethod(ownerPuppet, evt);
      return;
    }
    npc.m_tdoWarpDancerTrackingHit = null;
  }
  wrappedMethod(ownerPuppet, evt);
  npc.m_tdoWarpDancerTrackingHit = previous;
  if IsDefined(reaction) {
    reaction.Schedule();
  }
}

@wrapMethod(NPCStatesComponent)
public final static func AlertPuppet(ownerPuppet: wref<ScriptedPuppet>) -> Bool {
  let npc: ref<NPCPuppet> = ownerPuppet as NPCPuppet;
  if IsDefined(npc) && IsDefined(npc.m_tdoWarpDancerTrackingHit) {
    npc.m_tdoWarpDancerTrackingHit.m_tdoWarpDancerReaction.alert = true;
    return false;
  }
  return wrappedMethod(ownerPuppet);
}

@wrapMethod(AIActionHelper)
public final static func TryChangingAttitudeToHostile(owner: ref<ScriptedPuppet>, target: ref<GameObject>) -> Bool {
  let npc: ref<NPCPuppet> = owner as NPCPuppet;
  if IsDefined(npc) && IsDefined(npc.m_tdoWarpDancerTrackingHit) {
    let hit: ref<gameHitEvent> = npc.m_tdoWarpDancerTrackingHit;
    let player: wref<PlayerPuppet> = hit.m_tdoWarpDancerReaction.attacker;
    if IsDefined(player) && IsDefined(target) && Equals(player.GetEntityID(), target.GetEntityID()) {
      hit.m_tdoWarpDancerReaction.hostile = true;
      hit.m_tdoWarpDancerReaction.origin = hit.m_tdoWarpDancerHitOrigin;
      return false;
    }
  }
  return wrappedMethod(owner, target);
}

public class TDO_WarpDancerHitCheck extends DelayCallback {
  public let reaction: ref<TDO_WarpDancerHitReaction>;
  public let finalCheck: Bool;

  public func Call() -> Void {
    this.reaction.Check(this.finalCheck);
  }
}

public class TDO_WarpDancerHitReaction extends ScriptStatPoolsListener {
  public let victim: wref<NPCPuppet>;
  public let attacker: wref<PlayerPuppet>;
  public let origin: Vector4;
  public let alert: Bool;
  public let hostile: Bool;
  public let healthBeforeRelease: Float;
  public let requestedDamage: Float;
  private let scheduled: Bool;
  private let finished: Bool;
  private let healthPools: wref<StatPoolsSystem>;
  private let healthOwner: StatsObjectID;
  private let deadlineSystem: wref<DelaySystem>;
  private let deadline: DelayID;

  public func Schedule() -> Void {
    if !this.finished && !this.scheduled && this.healthBeforeRelease > 0.0 && (this.alert || this.hostile) && IsDefined(this.victim) {
      let check: ref<TDO_WarpDancerHitCheck> = new TDO_WarpDancerHitCheck();
      check.reaction = this;
      this.scheduled = true;
      GameInstance.GetDelaySystem(this.victim.GetGame()).DelayCallbackNextFrame(check);
    }
  }

  public func OnStatPoolValueChanged(oldValue: Float, newValue: Float, percToPoints: Float) -> Void {
    if newValue < oldValue {
      this.Schedule();
    }
  }

  private func Finish() -> Void {
    this.finished = true;
    if IsDefined(this.healthPools) {
      this.healthPools.RequestUnregisteringListener(this.healthOwner, gamedataStatPoolType.Health, this);
      this.healthPools = null;
    }
    if IsDefined(this.deadlineSystem) {
      this.deadlineSystem.CancelDelay(this.deadline);
      this.deadlineSystem = null;
    }
  }

  public func Check(finalCheck: Bool) -> Void {
    this.scheduled = false;
    if this.finished {
      return;
    }
    if finalCheck {
      this.deadlineSystem = null;
    }
    let npc: ref<NPCPuppet> = this.victim;
    let player: ref<PlayerPuppet> = this.attacker;
    if !IsDefined(npc) || !npc.IsAttached() || !npc.IsActive() || npc.IsAboutToDieOrDefeated()
      || !IsDefined(player) || !player.IsAttached() || !player.IsActive()
      || !npc.IsAggressive() || GameObject.IsFriendlyTowardsPlayer(npc)
      || Equals(npc.GetHighLevelStateFromBlackboard(), gamedataNPCHighLevelState.Combat) {
      this.Finish();
      return;
    }
    let pools: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(npc.GetGame());
    let id: StatsObjectID = Cast<StatsObjectID>(npc.GetEntityID());
    if pools.HasStatPoolValueReachedMin(id, gamedataStatPoolType.Health)
      || pools.HasStatPoolValueReachedCustomLimit(id, gamedataStatPoolType.Health) {
      this.Finish();
      return;
    }
    let health: Float = pools.GetStatPoolValue(id, gamedataStatPoolType.Health, false);
    if this.requestedDamage > 0.0 && (health >= this.healthBeforeRelease || health > this.healthBeforeRelease - this.requestedDamage + 0.01) {
      if finalCheck {
        TDOWarn("WarpDancer", "health release unconfirmed for npc=" + ToString(npc.GetEntityID()));
        this.Finish();
      } else {
        if !IsDefined(this.healthPools) {
          this.healthOwner = id;
          this.healthPools = pools;
          pools.RequestRegisteringListener(id, gamedataStatPoolType.Health, this);
          this.deadlineSystem = GameInstance.GetDelaySystem(npc.GetGame());
          let expiry: ref<TDO_WarpDancerHitCheck> = new TDO_WarpDancerHitCheck();
          expiry.reaction = this;
          expiry.finalCheck = true;
          this.deadline = this.deadlineSystem.DelayCallback(expiry, 1.0, false);
        }
      }
      return;
    }
    this.Finish();
    if this.alert {
      NPCStatesComponent.AlertPuppet(npc);
    }
    let tracker: wref<TargetTrackingExtension>;
    if this.hostile && TargetTrackingExtension.Get(npc, tracker)
      && !SenseComponent.ShouldIgnoreIfPlayerCompanion(npc, player)
      && !TargetTrackingExtension.IsThreatInThreatList(npc, player, false, true)
      && AIActionHelper.TryChangingAttitudeToHostile(npc, player) {
      let preset: TweakDBID = tracker.GetCurrentPreset();
      TDBID.Append(preset, t".droppingCooldownPerHit");
      tracker.AddDroppingCooldown(player, TweakDBInterface.GetFloat(preset, 0.0));
      tracker.AddThreat(player, true, this.origin, 1.0, -1.0, false);
    }
  }
}

@wrapMethod(StatPoolsManager)
private final static func ApplyLocalizedDamageSingle(hitEvent: ref<gameHitEvent>, dmg: Float, dmgType: gamedataDamageType, poolType: gamedataStatPoolType, forReal: Bool, valuesLost: script_ref<[SDamageDealt]>) -> Void {
  if hitEvent.m_tdoWarpDancerStoresHealth {
    ArrayClear(Deref(valuesLost));
    return;
  }
  wrappedMethod(hitEvent, dmg, dmgType, poolType, forReal, valuesLost);
}

@wrapMethod(StatPoolsManager)
public final static func DrainStatPool(hitEvent: ref<gameHitEvent>, statPoolType: gamedataStatPoolType, value: Float) -> Void {
  if hitEvent.m_tdoWarpDancerStoresHealth && Equals(statPoolType, gamedataStatPoolType.Health) {
    if value > 0.0 {
      hitEvent.m_tdoWarpDancerPendingHealth += value;
    }
    return;
  }
  wrappedMethod(hitEvent, statPoolType, value);
}

public func TDO_WarpDancer_TrackedAlready(player: ref<PlayerPuppet>, npc: ref<NPCPuppet>) -> Bool {
  let id: EntityID = npc.GetEntityID();
  let i: Int32 = 0;
  while i < ArraySize(player.m_warpDancerStoredNPCs) {
    let existing: wref<NPCPuppet> = player.m_warpDancerStoredNPCs[i];
    if IsDefined(existing) && Equals(existing.GetEntityID(), id) {
      return true;
    }
    i += 1;
  }
  return false;
}

public func TDO_WarpDancer_FlushStoredDamage(player: ref<PlayerPuppet>) -> Void {
  let game: GameInstance = player.GetGame();
  let pools: ref<StatPoolsSystem> = GameInstance.GetStatPoolsSystem(game);
  let count: Int32 = ArraySize(player.m_warpDancerStoredNPCs);
  let total: Float = 0.0;
  let i: Int32 = 0;
  while i < ArraySize(player.m_warpDancerStoredNPCs) {
    let npc: wref<NPCPuppet> = player.m_warpDancerStoredNPCs[i];
    if IsDefined(npc) {
      let stored: Float = npc.m_warpDancerStored;
      if stored > 0.0 {
        let id: StatsObjectID = Cast<StatsObjectID>(npc.GetEntityID());
        let currentHealth: Float = pools.GetStatPoolValue(id, gamedataStatPoolType.Health, false);
        let reaction: ref<TDO_WarpDancerHitReaction> = npc.m_tdoWarpDancerReaction;
        if !npc.IsDead() && TDOConfig.WarpDancerStoredDamageCanKill() && stored >= currentHealth {
          npc.Kill(player, false, false);
        } else {
          pools.RequestChangingStatPoolValue(id, gamedataStatPoolType.Health, -stored, player, false, false);
          if IsDefined(reaction) {
            reaction.requestedDamage = stored;
          }
        }
        if IsDefined(reaction) && !npc.IsAboutToDieOrDefeated() {
          reaction.healthBeforeRelease = currentHealth;
          reaction.Schedule();
        }
        npc.m_warpDancerStored = 0.0;
        total += stored;
      }
      npc.m_tdoWarpDancerReaction = null;
    }
    i += 1;
  }
  ArrayClear(player.m_warpDancerStoredNPCs);
  TDODebug("WarpDancer", "flushed stored damage total=" + ToString(total) + " across " + ToString(count) + " npcs");
}
