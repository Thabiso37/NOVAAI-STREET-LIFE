# NOVAAI STREET LIFE — Unity starter

Unity project baseline: **Unity 6.3 LTS** (see ProjectSettings/ProjectVersion.txt).

## Create the first scene
1. Open the UnityProject folder in Unity Hub.
2. Wait for package import and script compilation.
3. In Unity, select **NOVAAI STREET LIFE → Build Starter Scene** from the top menu.
4. Open Assets/Scenes/Sonderwater_Starter.unity and press Play.

The menu command creates a starter scene with a third-person controller, follow camera, R553/Sonderwater street greybox, a taxi-shaped vehicle placeholder and a mission marker.

## Current status — honest scope
This repository contains gameplay foundations and an editor scene generator. It does **not** yet contain a finished open-world game, photorealistic character, production vehicle model, real Sebokeng map, final animations, mobile touch UI, or a tested Android build. The capsule, cubes and taxi block are temporary greybox assets.

## Next production work
- Import a properly licensed rigged human character and locomotion animations.
- Replace the taxi block with a licensed Quantum/minibus 3D model and wheel setup.
- Build a measured street layout from permitted map/reference data and create detailed local buildings.
- Wire touch controls, vehicle interaction, navigation, missions and police to a playable scene.
- Profile on target Android hardware and reduce draw calls, texture sizes and shader cost.

Do not describe the current greybox as realistic or as a GTA-scale game.
