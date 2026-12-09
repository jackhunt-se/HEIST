# HEIST!

**A momentum-based 2D platformer built with Godot and GDScript.**

![Godot 4](https://img.shields.io/badge/Godot-4.x-478CBF?logo=godotengine&logoColor=white)
![GDScript](https://img.shields.io/badge/Language-GDScript-355570)
![Platform](https://img.shields.io/badge/Platform-Windows-0078D4)
![Genre](https://img.shields.io/badge/Genre-2D%20Platformer-333333)

![HEIST! title screen artwork](assets/background/Title_Screen_Day.jpeg)

[Original development portfolio](https://sites.google.com/ygcwmrhymni.net/heist/)

## About the game

HEIST! is a fast-paced 2D platformer focused on fluid movement, momentum and speedrunning. Players navigate office and rooftop environments by chaining jumps, dashes, slides and wall jumps, avoiding hazards and collecting coins along the way.

The game features four introductory areas that teach the core movement mechanics, followed by two timed levels. Players can replay these levels to improve their routes and compete against their own best completion times.

## Features

- **Momentum-based movement:** ground and air dashing, sliding, wall clinging, wall jumping and boosted slide jumps.
- **Precision platforming:** variable jump height, coyote time and input buffering make movement more forgiving and responsive.
- **Speedrunning:** a live timer displays minutes, seconds and milliseconds, with the ten fastest times for each main level saved locally.
- **Level progression:** four tutorial areas, two main levels, checkpoints, springs, spikes, coins and illustrated cutscenes.
- **Visual feedback:** animated player sprites, fading movement afterimages, camera smoothing and a multi-layered parallax background.
- **Game interface:** title screen, level selection, leaderboards, pause and retry options, fullscreen settings and separate master, music and sound-effect volume controls.
- **Input support:** keyboard and gamepad controls, including right-stick camera panning.

## Technical implementation

### Player movement

The [player controller](scripts/player.gd) uses an enum-based state machine with three movement states: `NORMAL`, `DASHING` and `SLIDING`. Each state has its own movement logic, allowing velocity, animation and collision behaviour to change as the player transitions between actions.

Jump velocity and gravity are calculated from configurable jump height, ascent time and descent time. The controller also uses coyote time (a short window to jump after leaving a platform) and jump buffering (remembering a jump pressed shortly before landing).

The slide mechanic reduces the player's collision capsule and preserves momentum when transitioning into a jump. A precisely timed dash–slide–jump (DSJ) can provide an additional speed boost, indicated by pulsing blue afterimages.

### Game management and persistence

Godot's autoload system provides three global managers:

| Component | Responsibility |
| --- | --- |
| [`GameManager`](scripts/game_manager.gd) | Scene progression, pause handling, coin count and music transitions. |
| [`CheckpointManager`](scripts/checkpoint_manager.gd) | Stores the last checkpoint position for respawning. |
| [`SpeedrunTimer`](scripts/speedrun_timer.gd) | Tracks elapsed time and saves the ten fastest results for each timed level. |

Leaderboard data is stored in separate local files using Godot's `FileAccess` API. Results are sorted by completion time and displayed through dynamically generated UI labels. No external database or online leaderboard service is required.

### Scene-based design

Reusable scenes represent the player, checkpoints, coins, springs, hazards and other game objects. Scene instances and signals connect these components to their associated gameplay logic, while the shared area template provides a foundation for the individual levels.

## Controls

| Action | Keyboard | Xbox-style controller |
| --- | --- | --- |
| Move left / right | A / D or ← / → | Left stick |
| Jump / wall jump | Space | A |
| Dash | Shift | RT |
| Slide | Ctrl | LT |
| Pan camera | — | Right stick |
| Pause | Esc | Menu / Start |
| Confirm / advance cutscene | Enter / Space | A |

## Running the game

### Windows build

A Windows executable, `Heist!.exe`, is included in the repository. Download the repository ZIP, extract it and launch the executable on Windows.

### Run from source

1. Install [Godot Engine](https://godotengine.org/download/). The current project configuration declares Godot **4.7** and the Forward+ rendering method; use a compatible Godot version.
2. Clone or download this repository:

   ```bash
   git clone https://github.com/jackhunt-se/HEIST.git
   ```

3. Open Godot's Project Manager, select **Import**, and locate `HEIST/project.godot` (or the equivalent extracted project folder).
4. Open the project and press **F5** to run it.

Windows Desktop and Web export presets are included in `export_presets.cfg`.

## Project structure

```text
HEIST/
├── assets/                    # Sprites, backgrounds, cutscenes, music and audio
├── scenes/
│   ├── areas/                 # Tutorial areas and timed levels
│   ├── areas functionality/   # Shared area template and exit scene
│   ├── cutscenes/             # Illustrated story sequences
│   └── ...                    # Player, objects, menus and global scenes
├── scripts/                   # GDScript gameplay and UI logic
├── export_presets.cfg         # Windows and Web export settings
└── project.godot              # Godot project configuration
```

## Development portfolio

The [original HEIST! development portfolio](https://sites.google.com/ygcwmrhymni.net/heist/) accompanies this project.

## Author

**Jack Hunt** · [GitHub](https://github.com/jackhunt-se)

<!-- Add any third-party asset, font, music or collaborator credits here before publication. -->
