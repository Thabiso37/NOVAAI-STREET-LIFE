# NOVAAI STREET LIFE — Unity rebuild

This is the new native 3D game track. The existing browser prototype on `main` is preserved and will not be overwritten.

## Engine
- Unity 6.3 LTS baseline (`6000.3.29f1`).
- Universal Render Pipeline (URP), targeting Android first.
- Input System, Cinemachine and AI Navigation packages.

## Game direction
An original South African open-world action game inspired by the broad genre conventions of third-person open-world games. First playable district: Sonderwater / Sebokeng, with a fictionalised R553 / Golden Highway corridor and an Evaton Mall-inspired landmark. We will build our own assets and map rather than copying GTA assets or map data.

## Build order
1. A small, walkable vertical slice with a third-person camera and a rigged human character.
2. A carefully modelled street block: road, pavements, houses, shop fronts and signage.
3. One drivable Quantum-style minibus and one passenger car.
4. Pedestrian and traffic navigation.
5. Missions, police response, map/minimap, audio and progression.

## Performance target
Android-first. Use URP, baked lighting where practical, LODs, occlusion, simple collision meshes and a limited active simulation radius. Visual quality will be increased only after stable frame rate is achieved on the target phone.

## Important
This repository scaffold is not yet a playable Unity build. Unity Editor is required to import, open, test and build the project. GitHub stores the project files; it does not run the Unity Editor or compile an Android APK by itself.
