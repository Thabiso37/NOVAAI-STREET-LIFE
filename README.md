# NOVAAI STREET LIFE

An original South African open-world action-driving game project. The target setting is Golden Highway and the Evaton Mall district in Gauteng.

## Current project direction

The Android game is being rebuilt in **Godot 4**. The previous browser Three.js demo remains in the repository for reference, but the Godot project is the intended Android application.

## Godot project

Open `godot/project.godot` with Godot 4. The current source foundation includes:

- Godot 4 project configuration using the mobile-friendly Compatibility renderer.
- Main scene and world asset loader.
- Third-person CharacterBody3D movement controller and follow camera.
- VehicleBody3D driving controller with four wheel physics nodes.
- Vehicle enter/exit interaction manager.
- Asset slots for a rigged player, detailed vehicle, Golden Highway district and Evaton Mall exterior.

## Important current limitation

**This is the engine and gameplay-code foundation, not a finished playable GTA-style game or an APK.** The realistic GLB character, vehicle and location assets have not yet been added. The asset loader deliberately reports missing assets rather than substituting toy cars or box-shaped buildings. The project has not yet been opened in Godot, exported, or tested on an Android device.

## Asset rules and Android target

See [godot/assets/README.md](godot/assets/README.md). Use only original or properly licensed assets. Optimise textures, geometry, lighting and level-of-detail for low-end Android devices. GTA V-level graphics cannot be promised on a Samsung Galaxy A02s.

## Android export

An APK still requires Godot 4, the matching Android export templates, Android SDK/JDK setup and a successful export/build test. No paid hosting is required for the source project.

Original project. Not affiliated with Rockstar Games.
