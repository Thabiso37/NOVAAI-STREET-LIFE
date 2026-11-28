# NOVAAI STREET LIFE

An original South African street-life game project. The repository now contains two routes:

- **Browser prototype:** root `index.html` — a lightweight Three.js 3D demo intended for mobile Chrome.
- **Godot project:** `project.godot` and `scenes/main.tscn` — the separate Godot 4 prototype.

## Browser prototype

Open the GitHub Pages site if Pages is enabled for this repository:

`https://thabiso37.github.io/NOVAAI-STREET-LIFE/`

The browser build loads Three.js from a public CDN, so an internet connection is required. On Android, rotate the phone to landscape. Drag the lower-left joystick to move, hold RUN to sprint, and tap JUMP to jump. On a computer, use WASD or arrow keys, Shift to sprint, and Space to jump.

The current browser milestone includes a third-person follow camera, an articulated placeholder player with a basic walk cycle and jump, an R553-inspired road, South African-style house/shop blockouts, an Evaton Mall-inspired building, moving minibus taxi traffic, cars, and simple pedestrians.

## Important status

This is an early prototype, not a finished GTA-scale game and not a photorealistic or surveyed recreation of Evaton, Sebokeng, Sonderwater, or the Golden Highway. Human, vehicle, building, and town details are currently simplified placeholder models. Vehicle entry/driving, missions, police, detailed animation, accurate map data, and production-quality licensed assets are not implemented yet.

## Godot project

Open this repository folder in Godot 4. The main scene is `res://scenes/main.tscn`. The Godot build is separate from the browser prototype.
