# Monster-X 3D — Prototype 0.2

## Target device
- Android phone with 8 GB RAM
- High-quality realistic 3D presentation
- Godot 4 Mobile renderer (Vulkan-capable Android devices)

## Current prototype
- Third-person player controller and follow camera
- Procedural forest, path and village blockout
- Touch look/movement, sprint and jump
- Basic daylit environment and shadows

## Monster evolution design
Each starter has 3 stages:
- Fire: Pyrokit → Flarelynx → Solardrake
- Water: Aquafin → Tideray → Leviacrest
- Grass: Mossling → Thornbuck → Elderhorn

Evolution thresholds are Level 16 and Level 36. The data and helper functions are in `scripts/monster_evolution.gd`.

## High-quality character art direction
The final character models should be original, modern mobile-game quality:
- Detailed PBR materials, expressive eyes and readable silhouettes
- Clean topology and smooth deformation
- Separate skeleton and idle/walk/run/attack/hit/evolution animations
- Three distinct forms per creature; later forms visibly larger and more elaborate
- 2K textures for hero monsters where practical; 1K for common NPCs
- LODs, compressed textures and controlled polygon budgets for Android

The current prototype still uses a simple placeholder player mesh. No final character model files are included yet. The `assets/monsters/*.glb` paths in the evolution data are planned asset paths and must be populated with actual original 3D models before those models can be loaded.

## Controls
- PC testing: WASD/arrow keys, mouse look, Shift sprint, Space jump
- Touch: drag left side to move, drag right side to look, RUN/JUMP buttons

## Run
Import `project.godot` into Godot 4.3+ and run `scenes/Main.tscn`.

## Android APK
This ZIP is source code, not an APK. Android export needs Godot export templates and Android SDK/JDK. Use the Mobile renderer on supported Vulkan devices; a compatibility fallback may be needed for older devices.


## Cinematic Evolution Prototype (v0.3)
- `scenes/EvolutionShowcase.tscn` is a standalone evolution preview scene.
- `scripts/cinematic_evolution.gd` includes anticipation, energy aura, transformation flash, particle burst, new-form reveal and a completion signal.
- Supported prototype species IDs: `pyrokit`, `aquafin`, `mossling`.
- Level 16 triggers the second form; Level 36 triggers the third form.
- The current visuals are procedural placeholder meshes. Replace them with licensed/original GLB character models and authored animation clips for final production quality.
