# Realistic game assets

The game intentionally does not generate box-shaped buildings or toy-looking placeholder cars.

Place original or properly licensed Godot-compatible GLB/glTF assets in these folders:

- `world/golden_highway_district.glb` — road layout, verges, junctions, signs, surrounding streets and terrain.
- `world/evaton_mall_exterior.glb` — detailed mall exterior and car park.
- `vehicles/*.glb` — optimized vehicle meshes. Vehicle physics scenes need wheel collision/VehicleWheel3D setup.
- `characters/*.glb` — rigged human character with walk/run animations.
- `props/*.glb` — taxis, street furniture, trees, shops and other props.

Only use assets whose licence permits inclusion and redistribution in this game. Keep source/licence text alongside downloaded assets. Do not use Rockstar/GTA extracted assets.

Target Android first: use mobile PBR materials, baked lighting, LODs, compressed textures and low draw-call counts. The Samsung Galaxy A02s is a low-end target; high-end GTA-like fidelity cannot be guaranteed on it.
