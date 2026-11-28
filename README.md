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
- A CC0 sedan GLB downloaded and cached on first launch.
- A CC0 rigged character with locomotion animations downloaded and cached on first launch.
- Asset slots for the Golden Highway district and Evaton Mall exterior.

## Important current limitation

**This is the engine and gameplay-code foundation, not a finished playable GTA-style game or an APK.** The realistic GLB character, vehicle and location assets have not yet been added. The asset loader deliberately reports missing assets rather than substituting toy cars or box-shaped buildings. The project has not yet been opened in Godot, exported, or tested on an Android device.

## Asset rules and Android target

See [godot/assets/README.md](godot/assets/README.md). Use only original or properly licensed assets. Optimise textures, geometry, lighting and level-of-detail for low-end Android devices. GTA V-level graphics cannot be promised on a Samsung Galaxy A02s.

## Android APK build

A manual GitHub Actions workflow is now included at `.github/workflows/android-apk.yml`. It uses the Godot CI container and exports a debug ARM64 APK from `godot/export_presets.cfg`. It is **manual only** and will not start on every commit.

To request a build, open the repository's **Actions** tab, choose **Build NOVAAI STREET LIFE Android APK**, then select **Run workflow**. If GitHub Actions is disabled or the account spending limit blocks runners, the job will not run. A successful job publishes a downloadable APK artifact for 7 days.

The first run must still be checked for Godot import/export errors. This is a debug APK for device testing, not a signed Play Store release. See the official [Godot Android export guide](https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_android.html).

No paid hosting is required for the source project.

Original project. Not affiliated with Rockstar Games.
