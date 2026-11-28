# BlizzTrackerProfiler

BlizzTrackerProfiler shows the CPU and memory usage of **every** loaded add-on, not just the top three that Blizzard's own add-on list shows. A timeline graph shows when usage goes up or down and marks events such as combat, the world map, boss encounters, and loading screens.

## Features

- One sortable table with all loaded add-ons. It reads Blizzard's own add-on profiler data, so nothing is hooked or wrapped.
- Columns:
  - **CPU**: average CPU time per frame over the last 60 frames (ms)
  - **Share**: share of the CPU time used by all add-ons
  - **Avg**: average CPU time per frame since login (ms)
  - **Peak**: highest CPU time in a single frame since login (ms)
  - **Boss**: average CPU time per frame during the last boss encounter (ms)
  - **>5 ms** / **>50 ms**: number of frames in which the add-on needed more than 5 or 50 ms (stutter)
  - **RAM**: current memory usage
  - **RAM Peak**: highest memory usage seen since tracking started
  - **RAM/s**: memory growth per second, which shows how much garbage the add-on creates
- Click a column header to sort by it, and click it again to reverse the order. Hover a header for its description.
- A search box filters the table by add-on name.
- A timeline graph for **CPU** or **RAM**. It always shows the **All AddOns** total line and can also show up to six add-ons you pick. Click a row to add it to the graph or remove it.
- Event markers on the graph:
  - **Combat** start and end, with the time in combat shaded
  - **World map** opened and closed
  - **Boss encounter** start and end, with the encounter name
  - **Loading screens**, with the zone name
- Hover the graph to see the time, the values of every shown line, and the events near that point.
- A status line with the total add-on CPU time compared to the frame time, the total add-on RAM, and the number of add-ons.
- **Pause**, **Clear**, and **Clear graph** buttons.
- Recording can keep running while the window is closed, so the graph already has history when you open it.

## Supported clients

- Retail (patch 12.0 and newer)
- WoW Forever

TOC files are included for the Classic clients (Classic Era, The Burning Crusade, Wrath of the Lich King, Titan, Cataclysm, Mists of Pandaria). On a client without Blizzard's CPU profiler data, the add-on shows only the RAM columns and a note in the status line.

## Installation

1. Copy the `BlizzTrackerProfiler` folder into your World of Warcraft `Interface/AddOns` directory.
2. Enable **BlizzTrackerProfiler** in the character-selection add-on list.
3. Log in or reload the user interface.

## Usage

- `/btp` or `/blizztrackerprofiler` opens or closes the profiler window.
- Minimap button: left-click opens the profiler, right-click opens the settings, and Shift + right-click hides the button.
- **Graph: CPU / Graph: RAM** switches the graph between CPU time and memory.
- **Show total / Hide total** toggles the All AddOns line in the graph.
- Drag the bottom-right corner of the window to resize it.

## Settings

The settings window has a search box and collapsible categories:

- **General:** minimap button.
- **Recording:** record while closed, CPU sample interval (0.5–10 s), RAM sample interval (1–60 s), and history length (60–1800 samples).
- **Graph:** graph height.
- **Event markers:** turn the combat, map, boss, and loading screen markers on or off.

Settings are saved account-wide.

## Notes

- All CPU values come from Blizzard's add-on profiler and are in milliseconds per frame.
- Measuring memory requires a full memory scan. It therefore runs on its own, slower interval (5 s by default).
- Blizzard's protected add-ons do not report memory. Their RAM columns stay empty.
- Changing the history length clears the recorded history.

## Localization

Locale files exist for all World of Warcraft client locales:

`deDE`, `enUS`, `esES`, `esMX`, `frFR`, `itIT`, `koKR`, `ptBR`, `ruRU`, `zhCN`, and `zhTW`.

Translations other than English and German are machine-generated and may benefit from native-speaker review.

## License

All rights reserved, see `LICENSE`.

## Author

D4KiR
