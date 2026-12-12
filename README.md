# Castle

![Castle](docs/images/banner.png)

A dungeon-crawler FPS built in Godot engine.

### Features

Basic FPS player controller:

- Walk, Jump, MouseAim
- Footsteps

Modular Weapons:

- Melee, Hit-scan and Projectile weapons are assembled with node components
- Procedural springy weapon movement and recoil

Enemies:

- Modelled and animated in Blender
- Node-based finite state machine drives enemy behavior

  <img src="docs/images/state_machine_tree.png" alt="Skeleton state machine node tree" height="260"> <img src="docs/images/state_transition_inspector.png" alt="State transition inspector" height="260">

- Impact VFX and SFX components
- 1.5 Boss Battles

Dungeon Generation:

- KISS tile based dungeon generation
- Overwrite rooms for designer input and pacing
- Replayable seeds

  ![Generated dungeon](docs/images/dungeon_generation.webp)

Art source files included


### Controls

| Action | Input |
|---|---|
| Move | W A S D |
| Jump | Space |
| Attack | Left mouse |
| Switch weapon | 1–4, mouse wheel |
| Pause | Esc |

### Project Organization

| `autoloads/` | `Game`, `Audio`, `Menus`, `Settings` |
|---|---|
| `components/` | used in various entities |
| `player/`, `enemies/`, `weapons/`, `dungeon/` | organized by feature |
| `effects/`, `ui/` | particles and fx scripts, menus and HUD |
| `levels/` | main scene, environment, `RoomSequence` resources; `sandboxes/`  test scenes |
| `models/`, `textures/`, `materials/`, `shaders/`, `sound/` | shared art assets |
| `icons/` | icons for custom node visuals |
| `art_source/` | Art source files from Blender and Material Maker |
| `docs/` | README images (Godot ignores this folder) |
| `addons/palette_preview/` | editor plugin: preview the palette overlay in the 3D viewport |

## Credits

Programming, modelling, animation, textures and music by Colin Egge (https://colinegge.com/)

Skeleton animations by Quaternious (https://quaternius.com/)

3D assets modeled and animated in Blender (https://www.blender.org/)
Textures created with Material Maker  (https://www.materialmaker.org/)

## License

- **Code** (`.gd`, `.gdshader`, scenes and resources): [MIT](LICENSE)
- **Assets** (models, animations, textures, sound, music, `art_source/`): [CC BY 4.0](LICENSE-ASSETS.md)
- **Skeleton animations** by Quaternius: [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/)
