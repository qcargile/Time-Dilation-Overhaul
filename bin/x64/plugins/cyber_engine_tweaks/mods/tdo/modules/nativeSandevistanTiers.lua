local tiers = {}
local qualities = { "Uncommon", "UncommonPlus", "Rare", "RarePlus", "Epic", "EpicPlus" }

local function equipPackages(item, remove, add)
	removeFlatsFromFlatArr(item .. ".OnEquip", remove)
	addFlatsToFlatArr(item .. ".OnEquip", add)
	TweakDB:Update(item)
end

function tiers.applyEquipment(config)
	if config.warpDancer.enabled then
		for tier = 1, 2 do
			local item = "Items.TDO_WarpDancer" .. qualities[tier]
			TweakDB:SetFlat(item .. ".displayName", LocKey("Item-TDO-WarpDancer-Name"))
			TweakDB:SetFlat(item .. ".localizedDescription", LocKey("Item-TDO-WarpDancer-Flavor"))
			equipPackages(item, {
				item .. "_VanillaCard", "Items.AdvancedSandevistanC3MK3_inline9",
				"Items.AdvancedSandevistanC3MK3_inline11", "Attunements.ReflexesSandyProlong"
			}, { "Items.TDO_WarpDancer_ActiveCard", item .. "_Attunement" })
		end
	end
	if config.falcon.enabled then
		for tier = 1, 4 do
			local item = "Items.TDO_Falcon" .. qualities[tier]
			TweakDB:SetFlat(item .. ".displayName", LocKey("Item-TDO-Falcon-Name"))
			TweakDB:SetFlat(item .. ".localizedDescription", LocKey("Item-TDO-Falcon-Flavor"))
			removeFlatsFromFlatArr(item .. ".statModifiers", { "Items.AdvancedSandevistanC4MK4_inline26" })
			equipPackages(item, {
				item .. "_VanillaCard", "Items.AdvancedSandevistanC4MK4_inline2", "Items.AdvancedSandevistanC4MK4_inline10",
				"Items.AdvancedSandevistanC4MK4_inline14", "Attunements.ReflexesSandyProlong"
			}, {
				"Items.TDO_Falcon_ActiveCard", item .. "_Attunement", "Items.TDO_Falcon_WeaponBonus_Package"
			})
		end
	end
end

local function tierScale(tier, firstNativeTier)
	return 1.0 - (firstNativeTier - tier) / 10.0
end

function tiers.applyWarpDancerTiming(config)
	for tier = 1, 2 do
		local item = "Items.TDO_WarpDancer" .. qualities[tier]
		local scale = tierScale(tier, 3)
		TweakDB:SetFlat(item .. "_TimeScale.value", 1.0 - config.slowTimeMinPct * scale / 100.0)
		TweakDB:SetFlat(item .. "_Duration.value", config.durationMin * scale)
		TweakDB:SetFlat(item .. "_Recharge.value", config.rechargeMin * (2.0 - scale))
	end
end

function tiers.applyWarpDancerMoveSpeed(config)
	for tier = 1, 2 do
		local effect = "StatusEffects.TDO_WarpDancerMoveSpeed_" .. qualities[tier]
		TweakDB:SetFlat(effect .. "_Mod.value", 1.0 + config.moveSpeedMin * tierScale(tier, 3) / 100.0)
	end
end

function tiers.applyFalcon(config)
	for tier = 1, 4 do
		local item = "Items.TDO_Falcon" .. qualities[tier]
		local scale = tierScale(tier, 5)
		TweakDB:SetFlat(item .. "_TimeScale.value", 1.0 - config.slowTimeMinPct * scale / 100.0)
		TweakDB:SetFlat(item .. "_Duration.value", config.durationMin * scale)
		TweakDB:SetFlat(item .. "_Recharge.value", config.rechargeMin * (2.0 - scale))
		TweakDB:SetFlat(item .. "_CritChance.value", config.critChanceMin * scale)
		TweakDB:SetFlat(item .. "_CritDamage.value", config.critDmgMin * scale)
		local attack = "Attacks.TDO_FalconBoltEMP_" .. qualities[tier]
		TweakDB:SetFlat(attack .. "_Damage.value", config.boltEMPDamageT1 * tier / 5.0)
		TweakDB:Update(attack)
	end
end

return tiers
