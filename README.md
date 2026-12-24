# FROST BATTLE ROYALE 3D — SATYA GAMES

A lightweight, mobile-friendly 3D battle-royale browser prototype. The repository also contains the separate Godot 4 starter project.

## Play in a browser
The browser game is in `index.html` and uses Three.js from a public CDN.

To publish it with GitHub Pages:
1. Open the repository's **Settings**.
2. Open **Pages** in the left menu.
3. Under **Build and deployment**, choose **Deploy from a branch**.
4. Select branch **main** and folder **/(root)**, then Save.
5. After deployment, open: https://satyasingh509171-ops.github.io/frost-battle-royale/

## Controls
- Desktop: WASD to move, Shift to sprint, Space to jump, Ctrl to crouch, left click / FIRE to shoot, Q / HEAL AURA to cast the healing aura (+5 HP per second for 5 seconds, 30 second cooldown).
- Mobile: left joystick to move, drag the play area to turn, FIRE to shoot, HEAL AURA button for the aura.

## Character controller
`scripts/battle_royale_character.gd` is the beginner-friendly 3D battle royale character controller (walk, sprint, jump, crouch, healing aura ability). `scripts/player.gd` extends it with the third-person camera and shooting for this game.

## Prototype notes
This is an early playable prototype, not a finished commercial battle-royale game. It currently includes a snowy arena, simple player and bot characters, bot pursuit, shooting, health, healing, eliminations and a shrinking safe zone. It does not yet include multiplayer, squads, inventory/loot, weapon selection, detailed character animations or production-ready assets.

## Godot project
The Godot 4 project files are in `project.godot`, `main.tscn` and `scripts/`. The browser build is independent and can be tested without opening Godot.


## Winterlands winter event
Both browser builds now carry the **Winterlands** winter event (SATYA's own branding, no third-party names):

- Lobby promo slides carousel: 8 event slides (frost fortress, festive wonderland, yeti ride, frost castle, snowy owl, collapsing ground, 50 competitors / 18 minutes, event card).
- Snow theme with falling snow (the arena island is now a frozen map).
- New winter features: **Frost Fortress** (place an ice wall), **Snowy Owl** (grab and fly), **collapsing ice ground**, **Yeti ride**, **Frost Castle** landmark, **50 competitors** and an **18:00 match timer**.

Buttons: arena has FORT and OWL in the action grid; the root game has FORT, OWL and YETI next to HEAL and FIRE. The promo slides open from the lobby (the arena shows them automatically once after the intro).

Made by **SATYA GAMES**.
