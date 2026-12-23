# Changelog

## 0.16.0
- Stat priority: separate order for raid, Mythic+ and delves where the guides differ, for all 40 specs (source: Icy Veins, patch 12.1.7). Equal stats and caps are shown, e.g. "Haste (up to 22%)"
- The order follows your hero talents for specs where it matters (Blood, Balance, Enhancement, Holy Paladin, Discipline); tanks see a survival order and a damage order
- Gear analysis and crafting advice now use the order of the selected mode, including the one you typed yourself
- Hero talent names for your class are taken from the game client

## 0.15.0
- Talents: ready import strings for all 40 specs, separate for raid, Mythic+ and delves (source: Icy Veins, patch 12.1.7). Your own saved builds are shown next to them, the build you are using is marked
- BiS: separate lists for raid and Mythic+, with a switch to the overall list; crafted and catalyst items are marked
- Trinkets: refreshed tier lists for all specs, new D tier and defensive trinkets for tanks, drop source after an analysis
- Analysis: sources are ranked by how much of their loot is useful for you, set pieces are no longer counted as crafted, rings and trinkets are compared with the right slot, equipped trinkets are rated, results refresh when you switch the mode

## 0.14.1
- Fixed a Lua error in the applicants list of your own group ("isNew ... secret boolean value, while execution tainted by GelbergGuide"): the addon no longer changes the Blizzard search window
- Group filter: groups that do not match are now dimmed instead of removed, with a counter of matching groups. Filters by key level and words in the title are gone: the game hides titles from addons
- Group filter: "no one of my class" and class icons work again
- The group filter panel is shown only while the filter is on; turn it on in the guide window, tab "Группы"
- Auto-accept of invites no longer declines the invite right after accepting it
- "Ready for key" finds the food and flask buffs on the Russian client
- Gear analysis: the off hand is no longer "empty" with a bow, gun or crossbow; tier advice now also appears with 0 pieces
- Rotation helper shows the key in druid forms and stealth
- Quest auto turn-in stops when the quest asks for gold
- One settings string for /gg export and the "Useful" tab, now with group finder settings; old strings still load
- Moved from deprecated game functions to the current ones

## 0.14.0
- Meter: bars have a vertical gradient and a light edge on the fill
- Detail window: a colored share strip shows which spells make up the total; each spell row has a matching color
- New gear comparison window (button on the Analysis tab): all 16 slots with item level and status (upgrade available, upgrade in bags, craft/other source, weak slot, empty, fine) and tooltips with where to get the item
- New /gg errors: addon error log with copyable text; /gg debug: report for bug reports; /gg perf: memory and module timings
- New /gg export and /gg import: move settings between characters as a string
- Safer handling of values hidden by the game; a module that fails repeatedly is switched off until reload instead of breaking the rest
- Saved settings now carry a version and are migrated with a backup copy

## 0.13.2
- Fixed a Lua error in the detailed breakdown window in combat ("attempt to compare a secret string value"): player IDs the game hides are now compared safely

## 0.13.1
- Fixed a Lua error on login ("Useful/Event ... index field db"): events that arrived before settings loaded

## 0.13.0
- Meter: several windows. The "+" button in a window corner adds another one (up to four); each has its own metric, size and position, "x" removes it
- Meter: click a player row to open a detailed breakdown: players list, spell table (total, per second, %, your casts), a graph of your button presses over time, a period picker (current fight, whole run, or any fight from the list)
- Taken damage breakdown marks deadly spells red and avoidable ones yellow

## 0.12.0
- New Premade groups tool: a filter panel next to the Dungeons & Raids window while the group list is open
- Filter by leader M+ rating, leader best key in the dungeon, free slot for your role, no member of your class, and by the dungeons you pick from the current season pool
- Extra line in every group row: leader rating, leader best key in this dungeon, leader realm and group classes
- Everything is configurable in the panel and in the new Groups tab
- Note: the game hides group titles from addons, so key level and words in the title cannot be filtered

## 0.11.2
- Tabs grouped into Guide / Character / Tools with clearer headers
- New Useful tab: sell junk, auto-repair, group and quest helpers, chat filter, warnings, fast loot
- Settings export and import
- Damage meter window with columns, auto-reset and metric menu
- Rotation helper with action bar highlight, cooldown reminders, sounds and fight log
- Craft tab: correct item level, which stats to pick, which embellishments to add
- Bag marks for items from the guide
