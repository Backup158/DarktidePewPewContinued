-- ------------------------------------------------------------------------------------
-- Localizations: Universal
--	NOTE FOR FUTURE READERS: This is an absolute mess of copypasted code
--	However, there's so many exceptions to make the main functions work smoothly with Fatshark's naming scheme that automating localization is more effort than copypasting
--	This would require major refactors with not much benefit as far as I can tell
--	en = Localize("loc_weapon_pattern_<PLACEHOLDER>").." "..Localize("loc_weapon_mark_<PLACEHOLDER>").." "..Localize("loc_weapon_family_<PLACEHOLDER>")
--		and no, reassigning localizations for single shot doesn't work...
--		You'd have to assign that to a variable first, and there's still so many exceptions I'd just say fuck it
--	loc_weapon_px_mx brings up the old localizations from before Unlocked and Loaded
-- ------------------------------------------------------------------------------------
local mod = get_mod("PewPew")

-- For list of weapons
local WeaponTemplates = require("scripts/settings/equipment/weapon_templates/weapon_templates")

-- Disgusting hardcoded tables
mod:io_dofile("PewPew/scripts/mods/PewPew/PewPew_weapon_tables")
local weapon_name_prefixes = mod.weapon_name_prefixes
mod:io_dofile("PewPew/scripts/mods/PewPew/PewPew_copied_data")
local original_PCSEA_ranged_effects = mod.original_PCSEA_ranged_effects
-- Optimizations, global to local
local string = string
local string_find = string.find
local string_regex_sub = string.gsub

-- ##############################
-- Helper Functions
-- ##############################
-- ###############
-- Helper to get localized version of weapon name
-- 	PARAMETERS
--		string, localization prefix (e.g. loc_weapon_pattern_)
--		string, the weapon code (e.g. autogun_p1_m1)
--	returns a string comprised for the respective prefix (pattern, mark, family)
-- ###############
local function name_localization_helper(prefix, weapon_code)
	local normal_string = Localize(prefix..weapon_code)
	--mod:info(normal_string.." from "..prefix..weapon_code)
	if normal_string and not string_find(normal_string, "unlocalized") then
		--mod:info("was poggers")
		return normal_string
	else 
		-- fallback to localization for m1. replaces m<digit> so m2 or m3
		-- 	must be digit, not unsigned int (that won't work)
		return Localize(prefix..weapon_code:gsub("_m%d", "_m1")) or "i_hate_swedish_people"
		-- fuck you powermaul_shield_p1_m2 pattern
	end
end

-- ###############
-- Get localized version of weapon name
-- 	give it a string, the weapon code (e.g. autogun_p1_m1)
--	returns a string comprised of the pattern, mark, and, family, in that order (e.g. "Accatran Mk VIc Recon Lasgun")
-- ###############
local function get_full_weapon_name_localized(weapon_code) 
	-- Check if it's a pattern/mark type weapon 
	if string_find(weapon_code, "p%d_m%d") then
		local weapon_pattern = name_localization_helper("loc_weapon_pattern_", weapon_code)
		local weapon_mark = name_localization_helper("loc_weapon_mark_", weapon_code)
		local weapon_family = name_localization_helper("loc_weapon_family_", weapon_code)
		return weapon_pattern.." "..weapon_mark.." "..weapon_family
	else
		-- naive localization. it won't work (blitz would be loc_ability_<weapon_code>)
		return Localize("loc_"..weapon_code) or "i_fucked_up"
	end
end

local function localize_name_after_stripping(weapon_code, prefix)
	local naked_weapon_code = string_regex_sub(weapon_code, prefix, "")
	return get_full_weapon_name_localized(naked_weapon_code)
end

-- ##############################
-- Localizations
-- ##############################
local localizations = {
	mod_title = { 
		en = "PewPew", 
	},
	mod_description = { 
		en = "Change ranged weapon sounds and projectile visual effects (Continued). PewPewPew! Also with options for melee weapons. SwishSwishSwish!", 
	},

	-- ######################
	-- Widgets
	-- ######################
	enable_debug_mode = { 
		en = "Debug Mode", 
	},
	enable_debug_mode_description = { 
		en = "Enables verbose logging for trail effect", 
	},

	line_effects_id = { 
		en = "Visual Effects", 
	},

	line_effects_override_group = { 
		en = "Overrides", 
	},
	line_effects_override_renegade_sniper_lasbeam_width = { 
		en = "Override Scab Sniper Las Beam Width (Player)", 
	},
	line_effects_override_renegade_sniper_lasbeam_width_description = { 
		en = "The Scab Sniper Las Beam is incredibly large. When aiming down sights, it will blind you. Instead of its actual size, it now uses the size from the line effect that's being replaced.", 
	},
	line_effects_override_linking = { 
		en = "Override Beam Linking", 
	},
	line_effects_override_linking_description = { 
		en = "The Link and Keep Aligned keys affect whether the trail stays linked to the barrel after shooting, making it move as the weapon moves. When turning your camera quickly, this makes the weapon beams appear at extreme angles.\nThis override chooses between keeping default behavior (copying whatever setting is there) and forcing it to a specific setting.", 
	},
	line_effects_override_linking_minion = { 
		en = "[Not Working] Override Beam Linking (NPC)", 
	},
	line_effects_override_option_default = { 
		en = "Copy, Do Not Override", 
	},
	line_effects_override_option_on = { 
		en = "Override: Beam Sticks to Muzzle", 
	},
	line_effects_override_option_off = { 
		en = "Override: Detach Beam", 
	},
	
	line_effects_override_fallback = { 
		en = "Line Effect Fallback", 
	},
	line_effects_override_fallback_description = { 
		en = "When the new line effect does not have an effect for the given situation (such as critical hits), fall back to using the original line effect's effect.\nWhen this is Disabled, it will be set to use nothing, to match the new line effect.", 
	},
	line_effects_override_fallback_vfx = { 
		en = "VFX Fallback", 
	},
	line_effects_override_fallback_vfx_width = { 
		en = "VFX Width Fallback", 
	},

	line_effects_choices_player = { 
		en = "Change Visual Effects (Player)", 
	},
	line_effects_choices_minion = { 
		en = "Change Visual Effects (NPC)", 
	},
	sound_effects_id = { 
		en = "Fully Automatic Fire SFX", 
	},
	single_shot_sound_effects_id = { 
		en = "Single Shot SFX", 
	},
	special_shot_sound_effects_id = { 
		en = "Special Shot Extra SFX", 
	},
	special_shot_sound_effects_id_description = { 
		en = "When special ammo is used, these sounds are played in addition to the original shooting sound.", 
	},
	melee_swing_effects_id = { 
		en = "Melee Swing SFX", 
	},

	-- ######################
	-- Projectile (line effect) labels
	-- ######################
	lasbeam = { 
		en = "Las Beam: Bot Zola Laspistol", 
	},
	lasbeam_pistol = { 
		en = "Las Beam: Mk II Laspistol", 
	},
	lasbeam_pistol_ads = { 
		en = "Las Beam: Mk II Laspistol ADS", 
	},
	lasbeam_heavy_pistol = { 
		en = "Las Beam: Mk X Laspistol", 
	},
	lasbeam_killshot = { 
		en = "Las Beam: Infantry, Helbore (Uncharged)", 
	},
	lasbeam_elysian = { 
		en = "Las Beam: Recon", 
	},
	lasbeam_charged = { 
		en = "Las Beam: Helbore (Partially Charged)", 
	},
	lasbeam_bfg = { 
		en = "Las Beam: Helbore (Fully Charged)", 
	},
	heavy_stubpistol_bullet = { 
		en = "Stub Pistol Bullet", 
	},
	autogun_bullet = { 
		en = "Autogun Bullet", 
	},
	heavy_stubber_bullet = { 
		en = "Ogryn Heavy Stubber Bullet", 
	},
	needle_trail = { 
		en = "Needle Trail", 
	},
	pellet_trail = { 
		en = "Shotgun Pellet", 
	},
	pellet_trail_shock = { 
		en = "Shotgun Special: Shock", 
	},
	shotgun_slug_trail = { 
		en = "Shotgun Special: Slug", 
	},
	shotgun_incendiary_trail = { 
		en = "Shotgun Special: Incendiary", 
	},
	ripper_trail = { 
		en = "Ogryn Ripper Trail", 
	},
	boltshell = { 
		en = "Bolt Shell", 
	},
	plasma_beam = { 
		en = "Plasma Beam", 
	},
	phosphor_beam = { 
		en = "Phosphor Trail", 
	},
	arc_beam = { 
		en = "Arc Trail", 
	},
	galvanic_beam = { 
		en = "Galvanic Trail", 
	},
	crossbow_bolt_trail = { 
		en = "Crossbow Bolt", 
	},
	crossbow_holy_bolt_trail = { 
		en = "Crossbow Holy Bolt", 
	},

	renegade_twin_captain_las_pistol_lasbeam = { 
		en = "Scab Captain Laspistol Beam", 
	},
	renegade_lasbeam = { 
		en = "Scab Shooter Las Beam", 
	},
	renegade_gunner_lasbeam = { 
		en = "Scab Gunner Las Beam", 
	},
	renegade_sniper_lasbeam = { 
		en = "Scab Sniper Las Beam", 
	},
	renegade_assault_lasbeam = { 
		en = "Scab Stalker Las Beam", 
	},
	cultist_autogun_bullet = { 
		en = "Dreg Autogun Bullet", 
	},
	renegade_heavy_stubber_bullet = { 
		en = "Reaper Heavy Stubber Bullet", 
	},
	renegade_pellet = { 
		en = "Scab Shotgunner Pellet/Slug", 
	},
	renegade_captain_pellet = { 
		en = "Scab Captain Pellet Trail", 
	},
	renegade_captain_boltshell = { 
		en = "Scab Captain Bolt Shell", 
	},
	renegade_captain_plasma_beam = { 
		en = "Rodin Karnak Flaming Plasma Beam", 
	},
	servo_skull_lasbeam = { 
		en = "Las Beam: Servo Skull", 
	},

	empty_line_effect = { 
		en = "Empty", 
	},
	
	-- ######################
	-- Single-shot ranged weapon labels
	-- ######################
	--[[ bot_autogun_killshot = { 
		en = Localize("loc_bot_autogun_killshot") 
	},
	bot_lasgun_killshot = { 
		en = Localize("loc_bot_lasgun_killshot") 
	},
	bot_laspistol_killshot = { 
		en = Localize("loc_bot_laspistol_killshot") 
	},
	bot_zola_laspistol = { 
		en = Localize("loc_bot_zola_laspistol") 
	},
	psyker_smite = { 
		en = "Psyker \"Smite\"", 
	},
	]]

	-- ######################
	-- LOOPING RANGED SFX
	-- ######################
	arc_rifle_p1_m1_fire_auto = { 
		en = get_full_weapon_name_localized("arc_rifle_p1_m1") 
	},
	weapon_autopistol_auto = { 
		en = get_full_weapon_name_localized("autopistol_p1_m1") .. " Auto", 
	},
	weapon_dual_autopistols_dual_auto = { 
		en = get_full_weapon_name_localized("dual_autopistols_p1_m1") .. " Auto", 
	},
	flamethrower_fire_loop = { 
		en = "Flamer Fire Loop", 
	},
	forcestaff_warp_fire = { 
		en = "Force Staff Warp Fire", 
	},
	heavy_stubber_auto = { 
		en = get_full_weapon_name_localized("ogryn_heavystubber_p1_m1") .. " Auto", 
	},
	heavy_stubber_p1_m2_auto =  { 
		en = get_full_weapon_name_localized("ogryn_heavystubber_p1_m2") .. " Auto", 
	},
    heavy_stubber_p1_m3_auto =  { 
		en = get_full_weapon_name_localized("ogryn_heavystubber_p1_m3") .. " Auto", 
	},
	-- ----------------
	-- Charging FX
	-- ----------------
	-- 	Helbore
	lasgun_p2_charge = { 
		en = get_full_weapon_name_localized("lasgun_p2_m1") .. " Charge", 
	}, -- It's the first mk, as seen in the code. ranged_charging table
	lasgun_p2_m2_charge = { 
		en = get_full_weapon_name_localized("lasgun_p2_m2") .. " Charge", 
	},
	lasgun_p2_m3_charge = { 
		en = get_full_weapon_name_localized("lasgun_p2_m3") .. " Charge", 
	},
	-- 	Psyker
	-- 		Smite
	psyker_chain_lightning_charge = { 
		en = "Psyker Smite (Chain Lightning) Charge", 
	},
	--		Brain Burst/Rupture and staff primary
	psyker_smite_charge = { 
		en = "Psyker \"Smite\" Charge", 
	},
	psyker_headpop_hands = { 
		en = "Psyker Brain Burst/Rupture Charge", 
	},
	-- 		Staff
	forcestaff_warp_fire_charge_loop = { 
		en = "Force Staff Warp Fire Charge Loop", 
	},
	--[[
	forcestaff_p4_charge_loop = { 
		en = "Forcestaff P4 Charge Loop", 
	},
	]]
	forcestaff_p4_charge_loop = { 
		en = "Voidstrike Force Staff Charge Loop", 
	},
	-- 	Plasma
	plasmagun_charge = { 
		en = "Plasmagun Charge", 
	},
	weapon_plasmagun_charge_fast = { 
		en = "Plasmagun Charge Fast", 
	},
	weapon_plasma_mech_vent = { 
		en = "Plasma Mech Vent", 
	},
	--	Weapon Special Loop
	thunder_hammer_powered_loop = { 
		en = "Thunder Hammer Powered Loop", 
	},
	force_sword_loop = { 
		en = "Force Sword Loop", 
	},
	force_sword_2h_loop = { 
		en = "Force Greatsword Loop", 
	},
	power_sword_loop = { 
		en = "Power Sword Loop", 
	},
	ogryn_power_maul_1h_loop = { 
		en = "Ogryn Power Maul 1H Loop", 
	},

	-- ######################
	-- SINGLE-SHOT RANGED SFX
	-- ######################
	-- Silence! quote from Arbitrator
	weapon_silence = { 
		en = Localize("loc_adamant_female_c__response_for_friendly_fire_from_adamant_to_ogryn_02") 
	},
	arc_rifle_p1_m1_fire_single = { 
		en = get_full_weapon_name_localized("arc_rifle_p1_m1") 
	}, -- It's actually auto
	weapon_autopistol = { 
		en = get_full_weapon_name_localized("autopistol_p1_m1") 
	},
	crossbow_p1_fire = { 
		en = get_full_weapon_name_localized("crossbow_p1_m1") 
	},
	weapon_dual_autopistols = { 
		en = get_full_weapon_name_localized("dual_autopistols_p1_m1") 
	},
	dual_stubpistols_p1_m1_single = { 
		en = get_full_weapon_name_localized("dual_stubpistols_p1_m1") 
	},
	autogun_p3_m1_single = { 
		en = get_full_weapon_name_localized("autogun_p3_m1") 
	},
	autogun_p3_m2_single = { 
		en = get_full_weapon_name_localized("autogun_p3_m2") 
	},
	autogun_p3_m3_single = { 
		en = get_full_weapon_name_localized("autogun_p3_m3") 
	},
	weapon_bolter = { 
		en = get_full_weapon_name_localized("bolter_p1_m1") 
	},
	weapon_bolter_m2 = { 
		en = get_full_weapon_name_localized("bolter_p1_m2") 
	},
	bolt_pistol_p1_m1_single = { 
		en = get_full_weapon_name_localized("boltpistol_p1_m1") 
	},
	bolt_pistol_m2_single = { 
		en = get_full_weapon_name_localized("boltpistol_p1_m2") 
	},
	weapon_galvanic_rifle = { 
		en = get_full_weapon_name_localized("galvanic_rifle_p1_m1") 
	},
	weapon_lasgun_p1_m1 = { 
		en = get_full_weapon_name_localized("lasgun_p1_m1") 
	},
	weapon_lasgun_p1_m2 = { 
		en = get_full_weapon_name_localized("lasgun_p1_m2") 
	},
	weapon_lasgun_p1_m3 = { 
		en = get_full_weapon_name_localized("lasgun_p1_m3") 
	},
	weapon_laspistol = { 
		en = get_full_weapon_name_localized("laspistol_p1_m1") 
	},
	meltagun_fire_v2 = { 
		en = get_full_weapon_name_localized("meltagun_p1_m1") 
	},
	missile_launcher = { 
		--en = Localize("loc_talent_broker_blitz_missile_launcher")  -- WHY DOESN'T THIS WORK
		en = "Hive Scum Boom Bringer"
	}, 
	outlaw_missile_launcher_fire = { 
		en = Localize("loc_talent_broker_blitz_missile_launcher") 
	},
	weapon_needle_pistol = { 
		en = get_full_weapon_name_localized("needlepistol_p1_m1") 
	},
	weapon_rippergun = { 
		en = get_full_weapon_name_localized("ogryn_rippergun_p1_m1") 
	},
	ogryn_gauntlet_fire = { 
		en = get_full_weapon_name_localized("ogryn_gauntlet_p1_m1") 
	},
	heavy_stubber_p2_m1_punch_first = { 
		en = get_full_weapon_name_localized("ogryn_heavystubber_p2_m1") 
	},
	heavy_stubber_p2_m2_punch_first = { 
		en = get_full_weapon_name_localized("ogryn_heavystubber_p2_m2") 
	},
	heavy_stubber_p2_m3_punch_first = { 
		en = get_full_weapon_name_localized("ogryn_heavystubber_p2_m3") 
	},
	combat_weapon_shotgun = { 
		en = get_full_weapon_name_localized("shotgun_p1_m1") 
	},
	shotpistol_p1_m1 = { 
		en = get_full_weapon_name_localized("shotpistol_shield_p1_m1") 
	},
	--[[
	-- For some reason this shows up as 'Chambered'
	stub_revolver = { 
		en = Localize("loc_stub_revolver") 
	}, 
	]]
	stub_revolver = { 
		en = get_full_weapon_name_localized("stubrevolver_p1_m1") 
	},
	stub_revolver_p1_m2 = { 
		en = get_full_weapon_name_localized("stubrevolver_p1_m2") 
	},
	blast_pistol_single = { 
		en = get_full_weapon_name_localized("phosphor_pistol_p1_m1") 
	},
	weapon_plasmagun = { 
		en = get_full_weapon_name_localized("plasmagun_p1_m1") 
	},
	weapon_plasmagun_m2 = { 
		en = get_full_weapon_name_localized("plasmagun_p1_m2") 
	},
	ogryn_thumper_p2_m1 = { 
		en = get_full_weapon_name_localized("ogryn_thumper_p1_m3") 
	},
	psyker_smite_fire = { 
		en = "Psyker Force Staff Primary Fire", 
	},
	-- The only localization lines related to these are the talent names, so you can get uwu flashbanged
	psyker_throw_knife = { 
		en = "Psyker "..Localize("loc_ability_psyker_blitz_throwing_knives") 
	},
	zealot_throw_knife = { 
		en = "Zealot "..Localize("loc_ability_zealot_throwing_knifes") 
	},
	zealot_throwing_knives = { 
		en = "Zealot "..Localize("loc_ability_zealot_throwing_knifes") 
	},
}

-- ######################
-- Weapon Labels
-- 	Localizations for the names of the weapons you will be changing the sound of
--	This also covers some of the names for the single shot sounds
-- 	Yes, I know adding to tables like this is inefficient as fuck, but it's a one time thing and saves me a lot of headache so eat shit :3
-- ######################
for weapon_code, _ in pairs(WeaponTemplates) do
	localizations[weapon_code] = {
		en = get_full_weapon_name_localized(weapon_code)
	}
end
-- -------------
-- Ranged Patches
-- -------------
-- Automatics
localizations["forcestaff_p2_m1"]["en"] = localizations["forcestaff_p2_m1"]["en"].." Secondary Fire"
localizations["forcestaff_p3_m1"]["en"] = localizations["forcestaff_p3_m1"]["en"].." Secondary Fire"
-- I have no fucking clue what these are called normally.
--	yolo ig 
localizations["psyker_chain_lightning"]["en"] = "Psyker Smite (Chain Lightning)"
-- 	I'm just using the skill names
localizations["psyker_throwing_knives"]["en"] = "Psyker "..Localize("loc_ability_psyker_blitz_throwing_knives")
-- Semi Automatics
localizations["forcestaff_p1_m1"]["en"] = localizations["forcestaff_p1_m1"]["en"].." Primary Fire"
-- -------------
-- Melee Patches
-- -------------

-- ######################
-- Automatic SFX Names
--	Localizations for some of the automatic shooting sounds
--  These are just the labels appended by "_auto" or something
-- ######################
local sfx_automatic_simple = {
	autogun_p1_m1 = "_auto",
	autogun_p1_m2 = "_auto",
	autogun_p1_m3 = "_auto",
	autogun_p2_m1 = "_auto",
	autogun_p2_m2 = "_auto",
	autogun_p2_m3 = "_auto",
	lasgun_p3_m1 = "_fire_auto",
	lasgun_p3_m2 = "_fire_auto",
	lasgun_p3_m3 = "_fire_auto",
}
-- using pairs instead of ipairs because the keys are not just the index 1, 2, 3...
for weapon_code, append in pairs(sfx_automatic_simple) do
	localizations[weapon_code..append] = {
		en = get_full_weapon_name_localized(weapon_code) .. " Auto"
	}
end

-- ######################
-- Special Shots
-- ######################
for weapon_key, sound_id in pairs(original_PCSEA_ranged_effects.ranged_single_shot_special_extra.events) do
	local var_name = weapon_name_prefixes.special..weapon_key
	localizations[var_name] = {
		en = "Special Shot: " .. get_full_weapon_name_localized(weapon_key)
	}
end
localizations["SPECIAL_SHOT_psyker_chain_lightning"]["en"] = "Special: Psyker Chain Lightning"

return localizations