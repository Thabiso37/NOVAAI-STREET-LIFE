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

## Evaton map foundation
- Location anchor: Easton Road and Golden Highway, Evaton Mall, Evaton.
- Approximate map centre: -26.53143, 27.82680.
- Runtime source: OpenStreetMap Overpass API, querying mapped roads and building footprints within 650 metres.
- Data licence: OpenStreetMap data is available under the Open Database License (ODbL). Display attribution in the game: "© OpenStreetMap contributors".
- Map implementation: `godot/scripts/world.gd` downloads OSM vector geometry and creates road surfaces and building footprint extrusions.
- Limitations: this is a geographic layout foundation, not photorealistic Street View, a surveyed 3D scan, or a verified reconstruction of every building. It requires internet access for the initial map download. The Overpass request and generated scene have not yet been tested in Godot or on an Android device.

## Android target
Start with ARM64 and the Godot Compatibility renderer. Test on the Galaxy A02s before adding high-resolution textures, crowds or traffic density.
