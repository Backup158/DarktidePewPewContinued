--[[
Mod: PewPew
Description: Change ranged weapon sounds and projectile visual effects
Author: tinybike (GlaresAtKoalas on Nexus)
    2025-02-17: Date of adoption by Backup158
]]

local mod = get_mod("PewPew")

-- ####################################################################################
-- Data
-- ####################################################################################
-- #########################################
-- Performance
-- #########################################
local Application = Application
local app_can_get_resource = Application.can_get_resource
local Managers = Managers
local pack_man = Managers.package
-- local PackageManager = class("PackageManager")
-- local PackageManager_Load = PackageManager.load

local tostring = tostring
local type = type
local table = table
local table_clone = table.clone
local table_insert = table.insert
local table_find_by_key = table.find_by_key
local table_contains = table.contains
local table_dump = table.dump
local string = string
local string_find = string.find
local string_regex_sub = string.gsub

-- #########################################
-- Requirements
-- #########################################
-- The required files for PlayerLineEffects and MinionLineEffects each contain a declaration of a line_effects table, then returns that table
local PlayerLineEffects = require("scripts/settings/effects/player_line_effects")
local MinionLineEffects = require("scripts/settings/effects/minion_line_effects")
local PlayerCharacterSoundEventAliases = require("scripts/settings/sound/player_character_sound_event_aliases")

-- Copy unedited Line Effects for later reference
local original_player_line_effects = table_clone(PlayerLineEffects)
local original_minion_line_effects = table_clone(MinionLineEffects)

-- #########################################
-- Mod Data
-- #########################################
local MODDER_DEBUG = false
local debug_mode_enabled
local use_line_effect_fallback
local use_line_effect_fallback_vfx_width
local options_override_linking, options_override_linking_player, options_override_linking_minion
local settings_that_need_line_effects_refreshed = {
    ["line_effects_override_renegade_sniper_lasbeam_width"] = true,
    ["line_effects_override_linking"] = true,
    ["line_effects_override_fallback_vfx"] = true,
    ["line_effects_override_fallback_vfx_width"] = true,
}

local MINION_LINE_EFFECTS = mod.MINION_LINE_EFFECTS
local MINION_LINE_EFFECTS_LOOKUP = mod.MINION_LINE_EFFECTS_LOOKUP

-- Copy Sound Effects
local original_PCSEA_ranged_effects = mod.original_PCSEA_ranged_effects
local swing_tables = mod.swing_tables
local original_PCSEA_melee_effects = mod.original_PCSEA_melee_effects

if MODDER_DEBUG and debug_mode_enabled then
    table_dump(original_player_line_effects, "ORIGINAL PLAYER LINE EFFECTS OWO NOTICES BULGE", 20)
    table_dump(original_minion_line_effects, "ORIGINAL MINION LINE EFFECTS OWO NOTICES BULGE", 20)
end

-- Widget Data
local player_line_effects_widgets = mod.player_line_effects_widgets
local player_line_effects_widgets_lookup = mod.player_line_effects_widgets_lookup
local minion_line_effects_widgets = mod.minion_line_effects_widgets
local minion_line_effects_widgets_lookup = mod.minion_line_effects_widgets_lookup
local automatic_sound_effects_widgets = mod.automatic_sound_effects_widgets
local automatic_sound_effects_widgets_lookup = mod.automatic_sound_effects_widgets_lookup
local single_shot_sound_effects_widgets = mod.single_shot_sound_effects_widgets
local single_shot_sound_effects_widgets_lookup = mod.single_shot_sound_effects_widgets_lookup
local special_shot_sound_effects_widgets = mod.special_shot_sound_effects_widgets
local special_shot_sound_effects_widgets_lookup = mod.special_shot_sound_effects_widgets_lookup
local melee_sound_effects_widgets = mod.melee_sound_effects_widgets
local melee_sound_effects_names_lookup = mod.melee_sound_effects_names_lookup

local weapon_name_prefixes = mod.weapon_name_prefixes

-- Copying 
mod:io_dofile("PewPew/scripts/mods/PewPew/PewPew_manual_sound_effect_digging")
local RANGED_SHOOTING_SOUND_EFFECTS = mod.RANGED_SHOOTING_SOUND_EFFECTS
local CHARGED_SINGLE_SHOT_SFX = mod.CHARGED_SINGLE_SHOT_SFX

-- ####################################################################################
-- Helper Functions
-- ####################################################################################
local function info_if_debug(message)
    if debug_mode_enabled then
        mod:info(message)
    end
end
local function echo_if_debug(message)
    if debug_mode_enabled then
        mod:echo(message)
    end
end
local function notify_if_debug(message)
    if debug_mode_enabled then
        mod:notify(message)
    end
end

-- #########################################
-- Load Resource
-- DESCRRIPTION: Allows swapping sounds without restarting/reequiping weapons
-- PARAMETERS: 
--  package_name: string; the wwise event 
--  cb: function; the sound swap itself
-- #########################################
local function load_resource(package_name, cb)
    if package_name and app_can_get_resource("package", package_name) then
        pack_man:load(package_name, "PewPew", function () cb(package_name) end)
    else
        notify_if_debug("Failed to load package: "..package_name)
        cb(nil)
    end
end

-- Compatilibity between given full value and manually added values
local function prepend_wwise_if_not_found(given_string)
    local final_string = given_string
    if not string_find(final_string, "wwise") then
        final_string = "wwise/events/weapon/play_"..final_string
    end

    return final_string
end

-- ####################################################################################
-- Projectile visual effects
--	See @scripts/settings/effects/player_line_effects.lua
--  These are called from @scripts/settings/equipment/weapon_templates/<family>/<weapon>.lua
--      in 'weapon_template.actions' table
--          in 'action_shoot_hip' and 'action_shoot' tables
--              there is 'fx' table
--              this 'fx' table assigns the line effect
--              This is different for shotguns, because they don't have line effects assigned
--              They only use generic ranged shooting trails, which are normally added on top of the weapon's line effect
--      These tables also contain values such as ammo used per shot, handling timings, etc
--      Which likely means these are immutable by mods
-- ####################################################################################
local function update_line_effects(line_effects_to_be_changed)
    -- ----------------
    -- Identifying which files get changed
    -- ----------------
    -- Get name of new effect we want to replace the current one with
    local new_line_effects = mod:get(line_effects_to_be_changed)
    local new_line_string = tostring(new_line_effects)

    local changed_effect_is_minion = MINION_LINE_EFFECTS_LOOKUP[new_line_effects]
    -- Makes a local copy of the original effects for faster access
    --  Never actually changing any of its values, so pass by reference is fine
    local copy_of_original_line_effects_file_for_new_effect
    if changed_effect_is_minion then
        copy_of_original_line_effects_file_for_new_effect = original_minion_line_effects
        if debug_mode_enabled then mod:notify(new_line_string.." is a fuck!") end
    else
        copy_of_original_line_effects_file_for_new_effect = original_player_line_effects
        if debug_mode_enabled then mod:notify(new_line_string.." is player") end
    end

    -- Figuring out which file to edit
    local current_effect_is_minion = MINION_LINE_EFFECTS_LOOKUP[line_effects_to_be_changed]
    local line_effects_file_to_change, copy_of_original_line_effects_file_for_current_effect
    if current_effect_is_minion then
        line_effects_file_to_change = MinionLineEffects
        copy_of_original_line_effects_file_for_current_effect = original_minion_line_effects
        options_override_linking = options_override_linking_minion
    else
        line_effects_file_to_change = PlayerLineEffects
        copy_of_original_line_effects_file_for_current_effect = original_player_line_effects
        options_override_linking = options_override_linking_player
    end

    -- ----------------
    -- Using an empty trail
    -- ----------------
    --[[
    local function table_remove_vfx_width()
        PlayerLineEffects[line_effects_to_be_changed].vfx_width = 0.001
    end
    ]]
    if new_line_string == "empty_line_effect" then
        echo_if_debug(new_line_string.." is empty (keep orig)")
        
        line_effects_file_to_change[line_effects_to_be_changed].vfx_width = 0.001
        return
    end
    
    -- Replacing VFX Width
    --  if there's a vfx, it'll always replace
    --  if there isn't, but 
    if copy_of_original_line_effects_file_for_new_effect[new_line_effects].vfx_width then
        --  Making an exception for scab sniper width, because that shit is literally 50 times bigger than the normal width lmfao
        --  Instead, it will use the original width at the default value
        if new_line_effects == "renegade_sniper_lasbeam" and mod:get("line_effects_override_renegade_sniper_lasbeam_width") then
            --echo_if_debug(new_line_string.." is player")
            line_effects_file_to_change[line_effects_to_be_changed].vfx_width = copy_of_original_line_effects_file_for_current_effect[line_effects_to_be_changed].vfx_width
            -- line_effects_file_to_change[line_effects_to_be_changed].vfx_width = nil -- Intentionally making it blank
        else
            line_effects_file_to_change[line_effects_to_be_changed].vfx_width = copy_of_original_line_effects_file_for_new_effect[new_line_effects].vfx_width
        end
    else
        -- At this point, we know vfx_width is nil
        if use_line_effect_fallback_vfx_width then
            -- Fallback to self
            line_effects_file_to_change[line_effects_to_be_changed].vfx_width = copy_of_original_line_effects_file_for_current_effect[line_effects_to_be_changed].vfx_width
        else
            -- No fallback
            -- It has to be nil to reach this part of the code, so there's no need to do the table lookups
            line_effects_file_to_change[line_effects_to_be_changed].vfx_width = nil
        end
    end
    
    if options_override_linking == "default" then
        line_effects_file_to_change[line_effects_to_be_changed].keep_aligned = copy_of_original_line_effects_file_for_new_effect[new_line_effects].keep_aligned
        line_effects_file_to_change[line_effects_to_be_changed].link = copy_of_original_line_effects_file_for_new_effect[new_line_effects].link
    elseif options_override_linking == "on" then
        line_effects_file_to_change[line_effects_to_be_changed].keep_aligned = true
        line_effects_file_to_change[line_effects_to_be_changed].link = true
    elseif options_override_linking == "off" then
        line_effects_file_to_change[line_effects_to_be_changed].keep_aligned = false
        line_effects_file_to_change[line_effects_to_be_changed].link = false
    else
        info_if_debug("Option to override linking is invalid: "..tostring(options_override_linking))
    end
    
    -- @Backup158: putting this here so it can be destroyed afterwards
    -- this means it'll get created every single time you change a setting, but that should happen infrequently enough so the memory usage isn't so much. otherwise i'd have to just keep this table up the entire time the game is running lol
    local sound_event_keys = { "vfx", "sfx", "vfx_crit", }
    for i = 1, #sound_event_keys do
        local effect_key = sound_event_keys[i]
        if copy_of_original_line_effects_file_for_new_effect[new_line_effects][effect_key] then
            load_resource(copy_of_original_line_effects_file_for_new_effect[new_line_effects][effect_key], function (loaded_package_name)
                line_effects_file_to_change[line_effects_to_be_changed][effect_key] = loaded_package_name
            end)
        else 
            -- Falling back to Original
            if use_line_effect_fallback then
                if line_effects_file_to_change[line_effects_to_be_changed][effect_key] then
                    line_effects_file_to_change[line_effects_to_be_changed][effect_key] = copy_of_original_line_effects_file_for_current_effect[line_effects_to_be_changed][effect_key]
                else
                    info_if_debug("Line Effect missing key: "..line_effects_to_be_changed.."; "..effect_key)
                end
            else
                line_effects_file_to_change[line_effects_to_be_changed][effect_key] = nil
            end
        end
    end

    -- Some of these tables may not exist
    --  Handles moving vfx table
    if type(copy_of_original_line_effects_file_for_new_effect[new_line_effects].moving_sfx) == "table" then
        line_effects_file_to_change[line_effects_to_be_changed].moving_sfx = table_clone(copy_of_original_line_effects_file_for_new_effect[new_line_effects].moving_sfx)
    else
        line_effects_file_to_change[line_effects_to_be_changed].moving_sfx = nil
    end
    --  Emitters
    if type(copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters) == "table" then
        if not line_effects_file_to_change[line_effects_to_be_changed].emitters then
            line_effects_file_to_change[line_effects_to_be_changed].emitters = {}
        end
        local emitter_types = {"default", "critical_strike"}
        -- Copying each type of Emitter effect
        for i = 1, #emitter_types do
            local emitter_name = emitter_types[i]
            local emitter_name_source = emitter_name
            -- First, check if destination exists. Source check is done inside
            if type(line_effects_file_to_change[line_effects_to_be_changed].emitters[emitter_name]) == "table" then
                -- Each emitter type is a table of tables, with each of the inside tables containing the vfx
                -- Before copying over the effects, wipe the existing destination
                line_effects_file_to_change[line_effects_to_be_changed].emitters[emitter_name] = {}
                -- Replace each destination with the associated source, with fallbacks
                --  Destination does not have this emitter (crit), but has default, so fallback
                if not copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source] and copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters["default"] then
                    emitter_name_source  = "default"
                end
                -- Copy all emitters from source
                for amount_of_source_emitters = 1, #copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source] do
                    echo_if_debug("Checking Emitter: "..emitter_name.."; "..tostring(emitter_name_source))
                    --  Source exists
                    if copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source] and copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source][amount_of_source_emitters] and copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source][amount_of_source_emitters].vfx then
                        load_resource(copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source][amount_of_source_emitters].vfx, function(loaded_package_name)
                            line_effects_file_to_change[line_effects_to_be_changed].emitters[emitter_name][amount_of_source_emitters] = table_clone(copy_of_original_line_effects_file_for_new_effect[new_line_effects].emitters[emitter_name_source][amount_of_source_emitters])
                        end)
                    else
                        echo_if_debug("Source line effect has no Emitters for key: "..emitter_name.."; "..new_line_effects)
                        line_effects_file_to_change[line_effects_to_be_changed].emitters[emitter_name][amount_of_source_emitters] = nil
                    end

                end
            else
                line_effects_file_to_change[line_effects_to_be_changed].emitters[emitter_name] = nil
            end
        end
    else
        echo_if_debug("Source line effect has no Emitters: "..new_line_effects)
        line_effects_file_to_change[line_effects_to_be_changed].emitters = nil
    end
    notify_if_debug("Changing line effect done")
    if MODDER_DEBUG and debug_mode_enabled then 
        if not current_effect_is_minion then
            table_dump(PlayerLineEffects[line_effects_to_be_changed], "Original: After changing line effect. owo notices bulge.", 20)
        else
            table_dump(MinionLineEffects[line_effects_to_be_changed], "Original: After changing line effect. owo notices bulge.", 20)
        end
        table_dump(line_effects_file_to_change[line_effects_to_be_changed], "After changing line effect. owo notices bulge.", 20)
    end
end

--[[
local function update_minion_line_effects(line_effects_to_be_changed)
    -- Get name of new effect we want to replace the current one with
    local new_line_effects = mod:get(line_effects_to_be_changed)
    local new_line_string = tostring(new_line_effects)

    local changed_effect_is_minion = MINION_LINE_EFFECTS_LOOKUP[new_line_effects]
    -- Makes a local copy of the original effects for faster access
    --  Never actually changing any of its values, so pass by reference is fine
    local copy_of_original_line_effects_file_for_new_effect
    if changed_effect_is_minion then
        copy_of_original_line_effects_file_for_new_effect = original_minion_line_effects
        if debug_mode_enabled then mod:notify(new_line_string.." is a fuck!") end
    else
        copy_of_original_line_effects_file_for_new_effect = original_player_line_effects
        if debug_mode_enabled then mod:notify(new_line_string.." is player") end
    end
end
]]

-- ####################################################################################
-- Sound effects
-- ####################################################################################
-- ##########################################
-- Ranged
-- ##########################################
-- #####################
-- Automatic
-- #####################
local function update_ranged_automatic_sound_effects(weapon_to_be_changed)
    local new_ranged_shooting_sfx = mod:get(weapon_to_be_changed)
    local play_new_ranged_shooting_auto = "wwise/events/weapon/play_" .. new_ranged_shooting_sfx

    local sound_is_different = (play_new_ranged_shooting_auto ~= PlayerCharacterSoundEventAliases.play_ranged_shooting.events[weapon_to_be_changed])

    if sound_is_different and RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx] then
        load_resource(play_new_ranged_shooting_auto, function (loaded_package_name)
            PlayerCharacterSoundEventAliases.play_ranged_shooting.events[weapon_to_be_changed] = loaded_package_name
        end)
        local stop_new_ranged_shooting_auto = "wwise/events/weapon/stop_" .. new_ranged_shooting_sfx
        load_resource(stop_new_ranged_shooting_auto, function (loaded_package_name)
            PlayerCharacterSoundEventAliases.stop_ranged_shooting.events[weapon_to_be_changed] = loaded_package_name
        end)
        if RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].braced then
            local play_new_ranged_braced_shooting_auto = "wwise/events/weapon/play_" .. RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].braced
            load_resource(play_new_ranged_braced_shooting_auto, function (loaded_package_name)
                PlayerCharacterSoundEventAliases.play_ranged_braced_shooting.events[weapon_to_be_changed] = loaded_package_name
            end)
            local stop_new_ranged_braced_shooting_auto = "wwise/events/weapon/stop_" .. RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].braced
            load_resource(stop_new_ranged_braced_shooting_auto, function (loaded_package_name)
                PlayerCharacterSoundEventAliases.stop_ranged_braced_shooting.events[weapon_to_be_changed] = loaded_package_name
            end)
        end
        if RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].pre_loop_shot then
            local play_new_ranged_pre_loop_shot = "wwise/events/weapon/play_" .. RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].pre_loop_shot
            load_resource(play_new_ranged_pre_loop_shot, function (loaded_package_name)
                PlayerCharacterSoundEventAliases.ranged_pre_loop_shot.events[weapon_to_be_changed] = loaded_package_name
            end)
        end
        if RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].single_shot then
            local play_ranged_single_shot = "wwise/events/weapon/play_" .. RANGED_SHOOTING_SOUND_EFFECTS[new_ranged_shooting_sfx].single_shot
            load_resource(play_ranged_single_shot, function (loaded_package_name)
                PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed] = loaded_package_name
            end)
        end
    end
end

-- #####################
-- Single
-- #####################
local function update_single_shot_sound_effects(weapon_to_be_changed)
    local new_ranged_shooting_sfx = mod:get(weapon_to_be_changed)
    local play_ranged_single_shot = "wwise/events/weapon/play_" .. new_ranged_shooting_sfx

    if type(PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed]) == "table" then
        if play_ranged_single_shot ~= PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed].default then
            if CHARGED_SINGLE_SHOT_SFX[new_ranged_shooting_sfx] then
                local play_ranged_single_shot_fully_charged = prepend_wwise_if_not_found(CHARGED_SINGLE_SHOT_SFX[new_ranged_shooting_sfx])

                load_resource(play_ranged_single_shot, function (loaded_package_name)
                    PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed].default = loaded_package_name
                end)
                load_resource(play_ranged_single_shot_fully_charged, function (loaded_package_name)
                    PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed].fully_charged = loaded_package_name
                end)
            else
                load_resource(play_ranged_single_shot, function (loaded_package_name)
                    PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed].default = loaded_package_name
                    PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed].fully_charged = loaded_package_name
                end)
            end
        end
    else
        if play_ranged_single_shot ~= PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed] then
            load_resource(play_ranged_single_shot, function (loaded_package_name)
                PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed] = loaded_package_name
                -- arbitarary wwise event of non required file: crash. <<Script Error>>scripts/network_lookup/network_lookup.lua:475: [NetworkLookup] Table player_character_sounds does not contain key: wwise/events/minions/play_loc_captain_twin_male_a__mission_twins_arrival_04_a_01_ambisonics<</Script Error>>
                --PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed] = "wwise/events/minions/play_loc_captain_twin_male_a__mission_twins_arrival_04_a_01_ambisonics"
                
                -- another wwise event in the player character sounds
                --  Voices have no sound unless played by the correct current voice (and when they do play, they are quiet)
                --PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed] = PlayerCharacterSoundEventAliases.attack_long_vce.events.psyker_female_b
                
                -- wwise event in PCSEA: Success!
                --  BUT IT MAY EARRAPE YOU
                --PlayerCharacterSoundEventAliases.ranged_single_shot.events[weapon_to_be_changed] = PlayerCharacterSoundEventAliases.ability_shout.events.veteran_combat_ability
            end)
        end
    end
end

-- #####################
-- Special
-- These ARE in the PCEA events table!
-- In the table these are stored as
--      weapon_id = sound_event
--      sound_event is not always unique
-- #####################
local function update_special_shot_sound_effects(weapon_to_be_changed)
    local actual_weapon_name = string_regex_sub(weapon_to_be_changed, weapon_name_prefixes.special, "")
    local option_selected = mod:get(weapon_to_be_changed)
    local new_weapon_sounds
    -- If is a special shot
    if string_find(option_selected, weapon_name_prefixes.special) then
        local new_weapon_to_grab_from = string_regex_sub(option_selected, weapon_name_prefixes.special, "")
        new_weapon_sounds = PlayerCharacterSoundEventAliases.ranged_single_shot_special_extra.events[new_weapon_to_grab_from]
    else
        new_weapon_sounds = prepend_wwise_if_not_found(option_selected)
    end

    load_resource(new_weapon_sounds, function (loaded_package_name)
        PlayerCharacterSoundEventAliases.ranged_single_shot_special_extra.events[actual_weapon_name] = loaded_package_name
    end)


    --[[
    if original_PCSEA_ranged_effects.ranged_single_shot_special_extra.events[new_weapon_sounds] then
        PlayerCharacterSoundEventAliases.ranged_single_shot_special_extra.events[weapon_to_be_changed] = original_PCSEA_ranged_effects.ranged_single_shot_special_extra
    else
        echo_if_debug("Sound effect for "..new_weapon_sounds.." is fucked when adding to "..weapon_to_be_changed)
    end
    ]]
end

-- ##########################################
-- Melee
-- These ARE in the PCEA events table!
-- https://github.com/Aussiemon/Darktide-Source-Code/blob/master/scripts/settings/sound/player_character_sound_event_aliases.lua#L2233
-- ##########################################
local function update_melee_sound_effects(weapon_to_be_changed)
    local new_weapon = mod:get(weapon_to_be_changed)

    -- table defined above for the types of swing types. regular, heavy, etc.
    for i = 1, #swing_tables do
        local table_name = swing_tables[i]
        if original_PCSEA_melee_effects[table_name].events[new_weapon] then
            local melee_sound_to_load = original_PCSEA_melee_effects[table_name].events[new_weapon]
            load_resource(melee_sound_to_load, function (loaded_package_name)
                PlayerCharacterSoundEventAliases[table_name].events[weapon_to_be_changed] = loaded_package_name
            end)
        else
            -- echo_if_debug("Missing Swing Table: "..table_name.."; For "..new_weapon.." when adding to "..weapon_to_be_changed)
        end
    end
end

-- ####################################################################################
-- Applying Mod Logic when the game runs
-- ####################################################################################
local function refresh_settings_cache()
    debug_mode_enabled = mod:get("enable_debug_mode")
    use_line_effect_fallback = mod:get("line_effects_override_fallback_vfx")
    options_override_linking_player = mod:get("line_effects_override_linking")
    options_override_linking_minion = mod:get("line_effects_override_linking_minion")
    use_line_effect_fallback_vfx_width = mod:get("line_effects_override_fallback_vfx_width")
end

-- @Backup158: TODO Check if it'd be more efficient to look for pairs instead of this table access
local function update_all_line_effects()
    for i = 1, #player_line_effects_widgets do
        update_line_effects(player_line_effects_widgets[i].setting_id)
    end
    for i = 1, #minion_line_effects_widgets do
        update_line_effects(minion_line_effects_widgets[i].setting_id)
    end
end

local function update_all_effects()
    update_all_line_effects()
    for i = 1, #automatic_sound_effects_widgets do
        update_ranged_automatic_sound_effects(automatic_sound_effects_widgets[i].setting_id)
    end
    for i = 1, #single_shot_sound_effects_widgets do
        update_single_shot_sound_effects(single_shot_sound_effects_widgets[i].setting_id)
    end
    for i = 1, #special_shot_sound_effects_widgets do
        update_special_shot_sound_effects(special_shot_sound_effects_widgets[i].setting_id)
    end
    for i = 1, #melee_sound_effects_widgets do
        update_melee_sound_effects(melee_sound_effects_widgets[i].setting_id)
    end
end

mod.on_all_mods_loaded = function()
    refresh_settings_cache()
    
    update_all_effects()
end

mod.on_setting_changed = function(setting_id)
    refresh_settings_cache()

    -- Only updating the associated effect
    if settings_that_need_line_effects_refreshed[setting_id] then
        -- echo_if_debug("refreshing all line effects because of: "..setting_id)
        update_all_line_effects()
    elseif player_line_effects_widgets_lookup[setting_id] or minion_line_effects_widgets_lookup[setting_id] then
        update_line_effects(setting_id)
    elseif automatic_sound_effects_widgets_lookup[setting_id] then
        update_ranged_automatic_sound_effects(setting_id)
    elseif single_shot_sound_effects_widgets_lookup[setting_id] then
        update_single_shot_sound_effects(setting_id)
    elseif special_shot_sound_effects_widgets_lookup[setting_id] then
        update_special_shot_sound_effects(setting_id)
    elseif melee_sound_effects_names_lookup[setting_id] then
        update_melee_sound_effects(setting_id)
    end
end