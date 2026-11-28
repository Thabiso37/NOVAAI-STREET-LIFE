# 3D asset source and licence register

Only redistribute assets with a verified licence that permits redistribution inside a game.

## Starter vehicle candidate — realistic sedan
- Model: Silver Sedan Car
- Format: GLB, approximately 2 MB, 19,736 triangles, embedded textures.
- Licence: CC0 1.0 Universal (public domain dedication).
- Source page: https://mint.gg/free-3d-models/silver-sedan-car
- Direct GLB: https://cdn.mint.gg/owned-artifacts/f25096fa940b1ece067017b70fff6d9dff65aa610aabb08c3015b545d4a9c379
- Limitation: static mesh; its wheels are not documented as separate animated nodes. Godot VehicleWheel3D physics remains separate from the rendered body.

## Character candidate
- Model: Sam locomotion collection (idle, relaxed walk, brisk walk, jog, run, carry walk, sit/stand).
- Format: GLB, approximately 20.9 MB.
- Licence: CC0.
- Source page: https://www.innerscene.com/tools/library/3d-parts/locomotion-collection-sam-3d-person-animated-dc23800f
- Limitation: large for a low-memory Android phone. Do not bundle until texture/mesh optimisation and on-device memory testing are completed.

## Location
Golden Highway and Evaton Mall need a purpose-built, geographically referenced environment. No accurate 3D location model is included yet. Do not label generic geometry as a faithful Evaton Mall recreation.

## Android target
Start with ARM64 and the Godot Compatibility renderer. Test on the Galaxy A02s before adding high-resolution textures, crowds or traffic density.
