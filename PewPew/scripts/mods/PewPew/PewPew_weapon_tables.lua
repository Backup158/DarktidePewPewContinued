local mod = get_mod("PewPew")

local minion_line_effects = require("scripts/settings/effects/minion_line_effects")

local table = table
local table_insert = table.insert
local table_contains = table.contains
local pairs = pairs

-- ############################################
-- Helper Functions
-- ############################################
-- ######################
-- Table Contains Value in Text Key
-- {
--	{ text = val },
--  { text = val },
-- }
-- RETURN: bool
-- ######################
function mod.table_contains_text(table, x)
    local found = false
    for _, v in pairs(table) do
        if v.text == x then 
            found = true 
        end
    end
    return found
end
local table_contains_text = mod.table_contains_text

-- ######################
-- Add Effect from Original If Not Found
-- PARAMETERS
--	effects_table_from_game: table of string, table pairs; like line effect name = { values idc here }
--  my_table_of_effects: table of tables; the ones i added for the options, whihc we add to, like { { text = x }, { text = y }, }
--	table_of_keys_to_ignore: table of strings
-- ######################
function mod.add_effect_from_original_if_not_found(effects_table_from_game, my_table_of_effects, table_of_keys_to_ignore)
	for line_effect_name, _ in pairs(effects_table_from_game) do
		-- not a line to skip AND not in table already
		if not (table_of_keys_to_ignore and table_contains(table_of_keys_to_ignore, line_effect_name)) and (not table_contains_text(my_table_of_effects, line_effect_name)) then
			mod:echo("line effect found: "..line_effect_name)
			--mod:echo("table contains text = "..tostring(table_contains_text(table_of_keys_to_ignore, line_effect_name)))
			table_insert(my_table_of_effects, { text=line_effect_name })
		end
	end
end
local add_effect_from_original_if_not_found = mod.add_effect_from_original_if_not_found

-- ############################################
-- Data Definition
-- ############################################
-- ######################
-- Weapon Prefixes
-- ######################
-- To avoid name collision in settings
-- TODO: Implement this. This will reset the mod settings, so I'll call that v2.0.0
local weapon_name_prefixes = {
	special = "SPECIAL_SHOT_",
	ranged_auto = "RANGED_AUTO_",
	ranged_single = "RANGED_SINGLE_",
	melee = "MELEE_",
}
mod.weapon_name_prefixes = weapon_name_prefixes

-- ######################
-- Line Effects - Minion
-- ######################
local MINION_LINE_EFFECTS = {
	{ text="renegade_lasbeam" },
	{ text="renegade_assault_lasbeam" },
	{ text="renegade_gunner_lasbeam" },
	{ text="renegade_sniper_lasbeam" },
	{ text="renegade_twin_captain_las_pistol_lasbeam" },
	{ text="cultist_autogun_bullet" },
	{ text="renegade_heavy_stubber_bullet" },
	{ text="renegade_pellet" },
	{ text="renegade_captain_pellet" },
	{ text="renegade_captain_boltshell" },
	{ text="renegade_captain_plasma_beam" },
	{ text="servo_skull_lasbeam" },
}
add_effect_from_original_if_not_found(minion_line_effects, MINION_LINE_EFFECTS)
mod.MINION_LINE_EFFECTS = MINION_LINE_EFFECTS

-- Creating a copy that makes for easy lookup. Instead of having to check each value table in O(N), the lookup table makes the key the desired value, making finding if the table contains a key O(1)
local amount_of_minion_line_effects = #MINION_LINE_EFFECTS
local minion_line_effects_lookup_copy = Script.new_map(amount_of_minion_line_effects)
for i = 1, amount_of_minion_line_effects do
	minion_line_effects_lookup_copy[MINION_LINE_EFFECTS[i].text] = true
end
mod.MINION_LINE_EFFECTS_LOOKUP = minion_line_effects_lookup_copy

-- ######################
-- Melee Sound
-- ######################
local melee_sound_effects_names = {
	--{ text="bot_combataxe_linesman", },
	--{ text="bot_combatsword_linesman_p1", },
	--{ text="bot_combatsword_linesman_p2", },
	{ text="chainaxe_p1_m1", },
	{ text="chainaxe_p1_m2", },
	{ text="chainsword_2h_p1_m1", },
	{ text="chainsword_2h_p1_m2", },
	{ text="chainsword_2h_p2_m1", },
	{ text="chainsword_p1_m1", },
	{ text="chainsword_p1_m2", },
	{ text="combataxe_p1_m1", },
	{ text="combataxe_p1_m2", },
	{ text="combataxe_p1_m3", },
	{ text="combataxe_p2_m1", },
	{ text="combataxe_p2_m2", },
	{ text="combataxe_p2_m3", },
	{ text="combataxe_p3_m1", },
	{ text="combataxe_p3_m2", },
	{ text="combataxe_p3_m3", },
	{ text="combatknife_p1_m1", },
	{ text="combatknife_p1_m2", },
	{ text="combatsword_shield_p1_m1", },
	{ text="combatsword_shield_p1_m2", },
	{ text="combatsword_p1_m1", },
	{ text="combatsword_p1_m2", },
	{ text="combatsword_p1_m3", },
	{ text="combatsword_p2_m1", },
	{ text="combatsword_p2_m2", },
	{ text="combatsword_p2_m3", },
	{ text="combatsword_p3_m1", },
	{ text="combatsword_p3_m2", },
	{ text="combatsword_p3_m3", },
	{ text="combatsword_p4_m1", },
	{ text="combatsword_p4_m2", },
	{ text="crowbar_p1_m1", },
	{ text="dual_shivs_p1_m1", },
	{ text="dual_shivs_p1_m2", },
	{ text="forcesword_2h_p1_m1", },
	{ text="forcesword_2h_p1_m2", },
	{ text="forcesword_p1_m1", },
	{ text="forcesword_p1_m2", },
	{ text="maul_2h_p1_m1", },
	{ text="forcesword_p1_m3", },
	{ text="ogryn_club_p1_m1", },
	{ text="ogryn_club_p1_m2", },
	{ text="ogryn_club_p1_m3", },
	{ text="ogryn_club_p2_m1", },
	{ text="ogryn_club_p2_m2", },
	{ text="ogryn_club_p2_m3", },
	{ text="ogryn_combatblade_p1_m1", },
	{ text="ogryn_combatblade_p1_m2", },
	{ text="ogryn_combatblade_p1_m3", },
	--{ text="ogryn_gauntlet_p1_m1", },
	{ text="ogryn_hammer_2h_p1_m1", },
	{ text="ogryn_pickaxe_2h_p1_m1", },
	{ text="ogryn_pickaxe_2h_p1_m2", },
	{ text="ogryn_pickaxe_2h_p1_m3", },
	{ text="ogryn_powermaul_p1_m1", },
	{ text="ogryn_powermaul_slabshield_p1_m1", },
	{ text="ogryn_powermaul_slabshield_p1_m2", },
	--{ text="ogryn_thumper_p1_m1", },
	--{ text="ogryn_thumper_p1_m2", },
	--{ text="ogryn_thumper_p1_m3", },
	{ text="powermaul_2h_p1_m1", },
	{ text="powermaul_2h_p1_m2", },
	{ text="powermaul_p1_m1", },
	{ text="powermaul_p1_m2", },
	{ text="powermaul_p2_m1", },
	--{ text="powermaul_p2_m2", },
	{ text="powermaul_p3_m1", },
	{ text="powermaul_shield_p1_m1", },
	{ text="powermaul_shield_p1_m2", },
	{ text="powersword_2h_p1_m1", },
	{ text="powersword_2h_p1_m2", },
	--{ text="powersword_2h_p1_m3", },
	{ text="powersword_p1_m1", },
	{ text="powersword_p1_m2", },
	--{ text="powersword_p1_m3", },
	{ text="powersword_p2_m1", },
	{ text="powersword_p2_m2", },
	{ text="powersword_p3_m1", },
	{ text="saw_p1_m1", },
	{ text="thunderhammer_2h_p1_m1", },
	{ text="thunderhammer_2h_p1_m2", },
	{ text="transonic_sword_transonic_knife_p1_m1", },
}
local amount_of_melee_sound_effects = #melee_sound_effects_names
local melee_sound_effects_names_lookup_copy = Script.new_map(amount_of_melee_sound_effects)
for i = 1, amount_of_melee_sound_effects do
	-- Completing widget values
	melee_sound_effects_names[i].value = melee_sound_effects_names[i].text
	-- Making faster lookup copy
	melee_sound_effects_names_lookup_copy[melee_sound_effects_names[i].text] = true
end
mod.melee_sound_effects_names = melee_sound_effects_names
mod.melee_sound_effects_names_lookup = melee_sound_effects_names_lookup_copy