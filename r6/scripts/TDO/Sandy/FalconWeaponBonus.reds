module TDO.Sandy

public func TDO_Falcon_GetEquippedTier(player: ref<PlayerPuppet>) -> Int32 {
  if !IsDefined(player) {
    return 0;
  }
  let equipment: ref<EquipmentSystemPlayerData> = EquipmentSystem.GetData(player);
  if !IsDefined(equipment) {
    return 0;
  }
  let slot: Int32 = 0;
  while slot < 3 {
    let itemID: ItemID = equipment.GetItemInEquipSlot(gamedataEquipmentArea.SystemReplacementCW, slot);
    if ItemID.IsValid(itemID) {
      let tier: Int32 = TDO_Falcon_TierForItemTDB(ItemID.GetTDBID(itemID));
      if tier > 0 {
        return tier;
      }
    }
    slot += 1;
  }
  return 0;
}

public func TDO_Falcon_IsEquipped(player: ref<PlayerPuppet>) -> Bool {
  return TDO_Falcon_GetEquippedTier(player) > 0;
}
