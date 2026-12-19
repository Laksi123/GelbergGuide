# Changelog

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
