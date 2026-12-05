module TDO.Sandy

public func TDO_WarpDancer_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_WarpDancerUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_WarpDancerUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK3") { return 3; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK3Plus") { return 4; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK4") { return 5; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK4Plus") { return 6; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK5") { return 7; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK5Plus") { return 8; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC3MK5PlusPlus") { return 9; }
  return 0;
}

public func TDO_Falcon_TierForItemTDB(itemTDB: TweakDBID) -> Int32 {
  if Equals(itemTDB, t"Items.TDO_FalconUncommon") { return 1; }
  if Equals(itemTDB, t"Items.TDO_FalconUncommonPlus") { return 2; }
  if Equals(itemTDB, t"Items.TDO_FalconRare") { return 3; }
  if Equals(itemTDB, t"Items.TDO_FalconRarePlus") { return 4; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC4MK4") { return 5; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC4MK4Plus") { return 6; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC4MK5") { return 7; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC4MK5Plus") { return 8; }
  if Equals(itemTDB, t"Items.AdvancedSandevistanC4MK5PlusPlus") { return 9; }
  return 0;
}

public func TDO_Sandy_NativeTierValue(firstValue: Float, lastValue: Float, tier: Int32, firstNativeTier: Int32, longerAtLowTier: Bool) -> Float {
  if tier >= firstNativeTier {
    return TDOConfig.LerpTier(firstValue, lastValue, tier - firstNativeTier + 1, 10 - firstNativeTier);
  }
  let distance: Float = Cast<Float>(firstNativeTier - tier) / 10.0;
  return firstValue * (longerAtLowTier ? 1.0 + distance : 1.0 - distance);
}

public func TDO_Sandy_NewTierScale(tier: Int32, firstNativeTier: Int32) -> Float {
  return 1.0 - MaxF(Cast<Float>(firstNativeTier - tier), 0.0) / 10.0;
}

@wrapMethod(ChargedHotkeyItemCyberwareController)
private final func HandleSpecialSandevistanCooldown() -> Bool {
  if wrappedMethod() {
    return true;
  }
  let tier: Int32 = TDO_Falcon_TierForItemTDB(ItemID.GetTDBID(this.m_currentItem.ID));
  return tier > 0 && tier < 5
    && !StatusEffectSystem.ObjectHasStatusEffect(this.GetPlayerControlledObject(), t"BaseStatusEffect.SandevistanCooldown");
}
