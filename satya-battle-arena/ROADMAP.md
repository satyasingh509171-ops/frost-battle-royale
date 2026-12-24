# SATYA BATTLE ROYALE — Build Roadmap (Three.js, mobile browser)

A beginner-friendly plan to grow the Step 1 gameplay (now merged into
`satya-battle-arena/index.html`) into a full 3D third-person battle royale like Free Fire.

Engine choice: **Three.js** (plain HTML + JavaScript). It runs in any mobile browser,
needs no install, and you already use it in SATYA BATTLE ARENA. Later the same page can
be wrapped into an Android APK with Capacitor.

---

## How the code is organised right now (Step 1)

Everything lives in ONE file so it is easy to copy and run:

```
satya-battle-arena/index.html
├── <style>              HUD, joystick, buttons, overlays
├── <div id="game">      canvas goes here
├── <div id="hud">       health bar, ammo, minimap, crosshair
├── <div id="controls">  joystick + FIRE / JUMP / CROUCH / RELOAD / SPRINT
└── <script type="module">   numbered sections 1–13:
      1  CFG            all tunable numbers (speeds, damage, zone size)
      2  renderer, scene, camera, lights
      3  world          island, buildings, cover walls, loot crates
      4  createCharacterMesh()   player + bot model
      5  player state
      6  input          joystick, swipe look, buttons, keyboard
      7  player logic   movement, jump, gravity, collision, loot pickup
      8  camera         third-person orbit camera
      9  shooting       raycast gun, ammo, reload, tracer
      10 bots           AI: wander, chase, shoot, take damage
      11 zone           shrinking safe-zone circle
      12 HUD / minimap / win-lose overlay
      13 main loop      requestAnimationFrame
```

**Where to attach each script later** (when the file gets too big, split it like this):

```
index.html          ← only HTML + CSS + <script type="module" src="js/main.js">
js/config.js        ← the CFG object
js/world.js         ← section 3  (island, buildings, crates)
js/player.js        ← sections 5 + 7 (state + movement)
js/input.js         ← section 6  (joystick, swipe, buttons)
js/camera.js        ← section 8
js/weapons.js       ← section 9  (raycast, ammo, reload)
js/bots.js          ← section 10
js/zone.js          ← section 11
js/hud.js           ← section 12 (health bar, minimap, overlays)
js/main.js          ← section 13 (imports everything and runs the loop)
```

Each file ends with `export function ...` and `main.js` does
`import { updatePlayer } from './player.js';`.

---

## Step-by-step roadmap

### Step 1 — Core playable loop  ✅ (this file)
- Third-person character: joystick move, jump, crouch, sprint.
- Orbit camera that follows the player and turns on swipe.
- Raycast gun: 30-round magazine, reload, tracer, hit detection.
- 10 AI bots that wander, chase, shoot back, take damage and get eliminated.
- Island map with buildings, cover walls and loot crates.
- Shrinking safe zone, health bar, minimap, BOOYAH! victory screen.
- Test it: open the file on a phone (landscape) or in a desktop browser
  (WASD + Space + R also work).

### Step 2 — Real character model and animations
- Replace the capsule with a GLTF model (Mixamo free characters work well).
- Use `GLTFLoader` + `AnimationMixer`: idle / run / jump / shoot clips.
- Attach the gun to a hand bone, not to the body box.

### Step 3 — Weapon system
- Add 3–4 guns (pistol, SMG, rifle, shotgun) with different fire rate and damage.
- Add recoil (camera kick), muzzle flash light, hit marker sound, headshot multiplier.
- Spread pattern and crosshair that grows while firing.

### Step 4 — Loot and inventory
- Loot crates that open a small pick-up prompt instead of auto-pickup.
- Inventory slots: weapon, ammo, medkit, armour/helmet.
- Medkit healing with a timer; armour absorbs part of the damage.

### Step 5 — Safe zone phases
- Zone shrinks in 4–5 phases, each with a visible timer and a "zone closing" warning.
- Damage per second rises every phase.
- Add a white circle showing where the next zone will be.

### Step 6 — Smarter bots
- Patrol waypoints, take cover behind walls, flank when the player reloads.
- Bot difficulty levels (easy / normal / hard) changing aim and reaction time.
- Scale to 30–50 bots; update far bots every few frames to save CPU.

### Step 7 — Bigger map
- Heightmap terrain (`PlaneGeometry` with vertex displacement) for hills.
- Named areas (Frost Castle, Dock, Village), roads, bridges, a parachute drop start.
- Put buildings in a JSON list so you can edit the map without touching code.

### Step 8 — Lobby and UI
- Main menu, character select, mode select, settings (sensitivity, graphics).
- Kill feed, damage numbers, squad list, emote wheel.
- Loading screen with artwork (the art prompt you wrote goes here).

### Step 9 — Sound
- Footsteps, gunshots (2–3 variations), reload click, zone warning, victory music.
- Use the Web Audio API; start audio only after the first tap (mobile browsers block
  autoplay before that).

### Step 10 — Performance for phones
- Reuse geometry/material objects (object pooling) instead of creating new ones.
- Cap `devicePixelRatio` at 1.5–2, lower shadow map size, use LOD for far bots.
- Target 30–60 fps on a mid-range Android phone; measure with `renderer.info`.

### Step 11 — Online multiplayer (the big one)
- Real multiplayer needs a server that owns the game state (authoritative server).
- Start with Node + Socket.io (or Colyseus): rooms, room code, 4-player squad.
- Send player position/rotation 10–15 times a second, interpolate on the client.
- Matchmaking, rejoin, and anti-cheat come after the basic room works.

### Step 12 — Ship it
- Wrap the page with Capacitor into an Android APK, sign it, test on a real phone.
- Publish on GitHub Pages / Play Store (internal testing) and collect feedback.

---

## Quick tuning cheat-sheet

Open section **1. TUNABLES** in the file and change the numbers:

| Setting | Meaning |
|---|---|
| `PLAYER_HP` | player health |
| `WALK_SPEED` / `SPRINT_SPEED` / `CROUCH_SPEED` | movement speed in m/s |
| `JUMP_VELOCITY`, `GRAVITY` | jump height |
| `CAM_DISTANCE`, `LOOK_SENSITIVITY` | camera distance and swipe speed |
| `MAG_SIZE`, `RELOAD_TIME`, `FIRE_RATE`, `BULLET_DAMAGE` | gun feel |
| `BOT_COUNT`, `BOT_HP`, `BOT_DAMAGE`, `BOT_HIT_CHANCE` | bot difficulty |
| `ZONE_START`, `ZONE_END`, `ZONE_SHRINK_TIME`, `ZONE_DPS` | safe-zone behaviour |

Tip: keep a note of every change you like — a battle royale lives or dies on feel,
not on features.
