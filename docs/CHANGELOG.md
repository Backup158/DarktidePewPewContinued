# 1.18.0 - 2026-12-07 - Sisters Novitiates
## Added
- Line effect
    - `crossbow_bolt_trail`
    - `crossbow_holy_bolt_trail`
- Weapons
    - `meltagun_p1_m1` - Meltagun
    - `flamer_pistol_p1_m1` - Hand Flamer
    - `crossbow_p1_m1` - Stakethrower
    - `maul_2h_p1_m1` - Mace of the Righteous
    - `chainsword_2h_p2_m1` - Penitent Eviscerator
    - `combatsword_shield_p1_m1`, `combatsword_shield_p1_m2` - Novitiate Blade and Shield
    - `combatsword_p4_m1`, `combatsword_p4_m2` - Novitiate Blade

# 1.17.2 - 2026-10-25
## Fixed
- Forgot about string safety xd

# 1.17.1 - 2026-10-25
## Fixed
- Improved error handling assigning sounds

# 1.17.0 - 2026-09-29 - Depths of the Damned
*Update requires settings to be redone for Special Shot options!*
## Added
- New weapons and marks
    - Huntsman's Shotgun: `shotgun_p3_m1`
    - Ogryn Cruncher: `ogryn_hammer_2h_p1_m1`
    - Thugshot: `ogryn_thumper_p1_m3`
    - Gromm Mk I Battle Maul and Mk V Slab Shield: `ogryn_powermaul_slabshield_p1_m2`
    - Crusher Krourk MK VII: `powermaul_2h_p1_m2`
    - Double-Barrelled Shotgun Krouk Mk IV: `shotgun_p2_m3`
## Fixed
- Error from localization of Zealot Throwing Knives
    - It is no longer in WeaponTemplates, so it does not need the name patched
    - The name is now added normally
## Developer
- Removed version logging
    - DMF does this natively now
    - The only purpose was to make sure users had this mod updated, and if the DMF logging is not in the log, I think it's safe to assume they just need to update everything
    - Makes it less tedious to maintain multiple version numbers

# 1.16.0 - 2026-07-29
### Changed
- [Optimized table creation](https://dmf-docs.darkti.de/#/Fatshark-%E2%80%90-Lua-Optimizing-Guide?id=specify-the-shape-of-tables-at-creation)
- [Optimized array access](https://dmf-docs.darkti.de/#/Fatshark-%E2%80%90-Lua-Optimizing-Guide?id=prefer-numeric-for-loops-over-ipairs-to-iterate-over-arrays)
- [Optimized table widget insertion](https://dmf-docs.darkti.de/#/Fatshark-%E2%80%90-Lua-Optimizing-Guide?id=avoid-the-unary-length-operator-on-tables)
- Optimized table lookup from O(N) to O(1)
- Refactored internal debug checks
### Added
- Options to swap NPC (minion) line effects
### Removed
### Fixed
- Line effect `vfx_width` fallback was checking the wrong table
    - Before it was falling back to the new line, so not a fallback
    - This caused an error when trying to assign a minion line effect

# 1.15.0 - 2026-06-30
### Changed
- Vfx width NO LONGER falls back to default
    - Now it completely copies the new effect
    - The new mod option lets it fallback to the existing size, as it did before
- Updated setting change logic to update all line effects when changing one of the overrides
    - Before, it would only affect line effects changed one by one, until a game restart
    - E.g. Change an override. Nothing happens until you change a line effect, then that one effect will reflect the new override settings
    - Now, changing an override setting will update all line effects, without needing a game restart
- Reorganized line effect overrides into groups
- Refactored settings cache and some line updates into functions, to reduce copy-pasting code
### Added
- Mod option to enable `vfx_width` width
### Removed
### Fixed

# 1.14.0 - 2026-06-29
- Added new dropdown for line effects: forced link
    - Default: copies effect
    - Force link on, sticky: sets link to true. See `lasbeam pistol`
    - Force link off, detach: sets link to false. This way it doesn't link to the barrel. See `lasbeam_pistol_ads`

# 1.13.0 - 2026-06-29
### Changed
- Update line effect logic to account for additional effects
    - E.g. Lasbeam to be replaced by Arc Beam. Default lasbeam emitter only has 1 entry. With the old logic, it would only copy the first arc beam effect, so it only shows the smoke. Now, it copies all 3.
- Line effect does not use fallbacks to original by default, allowing for nil
    - Before, it would also default to using the original line
    - This left lasbeams when changing to some effects, for example
    - When this is disabled, those will not be removed
### Added
- Option to enable line effect fallback, defaulting to false
### Removed
### Fixed
- Line effects not being removed when changing effects. See the line effect fallback changes

# 1.12.1 - 2026-06-29
### Changed
### Added
### Removed
### Fixed
- Fix line effects failing to replace due to missing safety checks for source

# 1.12.0 - 2026-06-29
### Changed
### Added
- Add option to not scale down Sniper trail
### Removed
### Fixed
- Fix trails not changing
    - The format of the line effects were changed in the latest update
    - `emitters` and `emitters_crit` were merged into one `emitters` table, now under the `default` and `critical_strike` keys, respectively

# 1.11.1 - 2026-06-28

### Fixed
- Fixed new line effects not appearing
    - Yeah that was a pretty bad bug to let slip through
    - Moved safety check so it doesn't delete everything
- Arc Rifle sounds not changing
    - It's actually an automatic fire weapon
    - Added entry to `PewPew_manual_sound_effect_digging.lua`
### Refactored
- Refactored ordered table access to follow Fatshark's LUA optimization guide
- Refactored `if x is not nil` checks to just `if x`

# v1.11.0
2026-06-23
Skitussy

- Added new Skitarii weapon trails (line effects)
	- `servo_skull_lasbeam` (minion)
	- `phosphor_beam`
	- `arc_beam`
	- `galvanic_beam`
- Added Skitarii weapons
    - Melee:
        - Branx Mk III Arc Maul (`powermaul_p3_m1`)
        - Branx Mk VI Mechanicus Power Sword (`powersword_p3_m1`)
        - Branx Mk XI Paired Transonic Blades (`transonic_sword_transonic_knife_p1_m1`)
    - Ranged (Single Shot):
        - Branx Mk IV Arc Rifle (`arc_rifle_p1_m1`)
        - Branx Mk CV Galvanic Rifle (`galvanic_rifle_p1_m1`)
        - Branx Mk XI Phosphor Blast Pistol (`phosphor_pistol_p1_m1`)
- Added new plasmagun, M35 Magnacore Mk III Plasma Gun (`plasmagun_p1_m2`)
    - Charging sound
    - Single shot sound
- Moved up plasmagun in single shot sound list to be consistent with order

# v1.10.1
2025-12-14

- Fixed missing sounds when swapping without a restart
    - For special shot and melee swings
    - Loads resources properly now
- Refactored load resources function for performance
    - Using local references to global functions

# v1.10.0
2025-12-13

- Added:
    - Support for swapping out special shot sound effects (ranged)
        - These are played *on top of* the original shot sound
        - Can use the other special extra sounds, or layer another single shot sound
    - Single Shot sounds can instead use the Special Extra Sounds
- Fixed:
    - Incorrect Localization for `forcestaff_p3_m1` secondary fire
- Refactored (Dev only):
    - Reorganized files to be cleaner
        - Moved table copying (from accessible game data) into its own file `PewPew_copied_data`
        - Moved manual table copying (from non-returned game data) into its own file `PewPew_manual_sound_effect_digging.lua`
    - Used local references to tables and only made them global at the end for performance while still allowing cross file usage
    - Made local references to global tables before usage (from widgets)

# v1.9.1
2025-12-02

- Fixed:
    - Missing needle trail line effect
    - Incorrect values for dual autopistol sounds
    - Missing localizations for mod options
    - Missing mod option to change dual autopistol sounds
    - Wrong name for missile launcher

# v1.9.0
2025-12-02

No Man's Land: Hive Scum

- Added sounds for Hive Scum weapons
    - Branx MkIII Dual Autopistols
    - Branx MkVIII Dual Stub Pistols
    - Branx MKII Needle Pistol
    - Branx MKVI Needle Pistol
    - Chirurgeon's Mk IV Bone Saw
    - Enginseer's Mk VI Crowbar
    - Improvised Mk I Shivs
    - Improvised Mk III Shivs
    - Missile Launcher
- Added Line Effects from Hive Scum
    - `heavy_stubpistol_bullet`: Stub Pistol bullet
    - `needle_trail`: Needle Pistol

# v1.8.0
2025-09-30

- Added option to have "empty" line trails
    - technically it's 0.001 but effectively that's empty (crashes if you set effect to nil lol)
    - does NOT remove impacts and muzzle flash
    - Adds a new check in `change_line_effects`
        - changes the width, then exits
        - checks for option manually
- Added options for `pellet_trail_shock`
    - player line effect from arbites i think exaction mk 3 exterminator shotgun
    - the electro shotgun special
- Renamed some line effects
- Refactored (dev talk)
    - Player line effect search
        - automatically grabs player line effects
        - adds to table if not already in there
            - if it's something i intentionally left out don't insert
            - heavy stubpistol bullet
        - still have the manual entries to keep it sorted
            - in lua, only array tables (keys are integers) are guaranteed to be in order
            - automatic sorting (alphabetical) doesn't put it in an order i'd like, and i'm not making my own sorting rules
    - Moved some functions into different files to remove duplication of code
    - Added local references to global variables for better performance


# v1.7.0: Bound by Duty
2025-09-25

- Added new weapons
    - Power Falchions
        - `powersword_p2_m1`
        - `powersword_p2_m2`
    - Godwyn-Branx Mk VI Bolt Pistol (`boltpistol_p1_m2`)
    - Locke Mk III Spearhead Boltgun (`bolter_p1_m2`)
- Made mod version a global so other mods can check for it (not like anyone's doing that)

# v1.6.3
2025-07-23

- Removed extraneous option for Exterminator Shotgun sounds
    - `shotgun_p4_m2` is the Mk VIII
    - It uses the same sound as the `shotgun_p4_m1` so having it as an option just made the gun silent
    - e.g. Putting the Exaction Mk VIII Exterminator Shotgun sound on an Agripinaa Mk VII Combat Shotgun makes the Combat Shotgun silent
- Added silent weapon sounds
    - To single shot, ranged shooting,

# v1.6.2
2025-06-25

- Refactored localizations to avoid needing the cursed as hard-coded tables (thanks to Norkkom for mentioning the WeaponTemplates in public)

# v1.6.1
2025-06-23

- Added support for Arbites weapons
    - Arbites Shock Maul (powermaul), including the ones with shield
    - Subductor Shotpistol and Riot Shield
    - Exaction Shotgun
- Removed melee sound swaps for passive audio
    - This was moved to the looping audio table, which I can't access easily

# v1.6.0
2025-06-21

- Started keeping a changelog
- Created function for basic localizations for weapon labels to be done through a loop
- **ADDED FEATURE TO SWAP MELEE WEAPON SOUNDS**
    - Does not support gauntlet punch and rumbler/kickback smacks bc i'm too lazy to make exceptions
    - Swaps swings for lights and heavies, hits\*, push attacks, and special/idle sounds
        - \* Many of the hit sounds are the same across weapons, and i don't think it even swaps correctly
        - Chainsword special activation is not stored here, so you won't get that to work