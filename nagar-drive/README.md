# NAGAR DRIVE — Open World Car Simulator

An original open-world driving game by SATYA GAMES. One self-contained HTML file
(Three.js r147 is inlined, so it runs fully offline).

## Play in a browser
Open `index.html` in Chrome / Edge / Firefox. No server or internet is needed.


## Gmail login (Google Sign-In) — setup
The game now opens with a **"Sign in with Google"** gate. A player must sign in
with a Gmail account once; after that the account stays saved on that device
(browser `localStorage`) and the login screen is skipped next time. There is a
**Logout** button on the start screen.

One-time setup (free, 3 minutes):
1. Go to https://console.cloud.google.com and create a project.
2. **APIs & Services -> OAuth consent screen**: choose *External*, fill app name
   (SATYA GAMES / Nagar Drive), save. Add your own Gmail under *Test users* if
   the app is in testing mode.
3. **APIs & Services -> Credentials -> Create credentials -> OAuth client ID**:
   application type **Web application**.
4. Under **Authorized JavaScript origins** add:
   `https://satyasingh509171-ops.github.io`
   (and `http://localhost:8000` if you test locally with a simple server).
5. Copy the Client ID and paste it in `index.html` (and `www/index.html`) in the
   line `var GOOGLE_CLIENT_ID = 'YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com';`
6. Commit and push. The login screen then shows the real Google button.

Until the Client ID is set, the login screen shows a note and a
"Bina login ke khelo (sirf testing)" button, so the game is not locked out.

Notes:
- Google Sign-In needs internet on the first login and an http/https origin
  (GitHub Pages is fine; opening the file directly with file:// will not work).
- The email is stored only in the browser's own storage. Nothing is sent
  anywhere — there is no server in this project.
- This is a client-side gate: it stops normal visitors, but it is not real
  security (someone who edits the page or clears site data can bypass it).


## Open world v2 — map, lobby and on-foot mode
**Lobby:** after the intro the car stands in the lobby with the camera orbiting it.
Use the ‹ › arrows to pick your car (Raptor GT, Crimson Z, Shadow SUV, Nagar Taxi —
each has its own colour, top speed, acceleration and grip) and the choice is saved
on the device. Then press **START DRIVING**.

**Map zones** (labels float over each one, and the minimap shows them too):
- City Center + skyscrapers (the original 7x7 grid)
- Beach, sea, a bridge and a small island
- Racing Track (oval, grandstand, floodlights, pit building)
- Airport (runway, apron, terminal, control tower, parked aircraft)
- Ship Port (pier, containers, cranes, cargo ship)
- Residential Area (two streets of houses, one house is enterable)
- Petrol Pump (canopy, pumps, shop, price sign)
- Car Store & Garage (showroom with display cars, garage, both enterable)
- Highways, ring road and bridges around the city
- Mountains / Hills on the west side

**On foot:** press **F** to get out of the car (car must be stopped), walk with
W A S D, press **F** again near the car to get back in. Walk to a door and press
**E** to enter the building (Car Store, Garage, House, Airport Terminal); press
**E** again inside to come back out. Touch devices get CAR / USE buttons.

Note: this is a lightweight Three.js open world — the zones are simple shapes
(no textures/physics detail like a AAA game), and interiors are small single
rooms. The city grid roads still work for the delivery job.


## v3 — lobby (reference style), character, easier "get back in car"
- **Lobby:** after the intro the camera shows the character standing in front of the
  CAR STORE with the selected car parked next to him. Top bar: SATYA GAMES profile,
  coins/gems, Shop / Reward / Settings. Left menu: Car Store (next car), Garage (car
  stats), Upgrade (top speed +4% per level, max 5), Paint (cycles 6 colours), Mods.
  Bottom: car picker with < > arrows + START DRIVING. Upgrade/paint/car choice are
  saved in localStorage.
- **Character:** black SATYA GAMES hoodie (crown + name print on the back), cargo
  pants, white sneakers, dark hair — the same character is used in the lobby and
  when walking around.
- **Getting back in the car:** when on foot and near the car (within 7 m) a big
  button appears — "F — Car me baitho" on desktop, "Tap — Car me baitho" on touch.
  Clicking it (or F) puts you back in the car. The same button handles doors (E).
- HUD is hidden while in the lobby, and the zone labels hide in the lobby too.


## Performance (v4) — lag fix
- Pixel ratio is capped (mobile 1.0, desktop 1.5) instead of 1.75.
- Shadow map is smaller (mobile 1024, desktop 1536) and the shadow area is tighter (±70).
- Shadows now refresh every 3rd frame instead of every frame (`shadowMap.autoUpdate = false`).
- HUD (speedo + minimap canvas) redraws at ~20 fps instead of every frame.
- The 16 houses use two InstancedMesh objects instead of 32 separate meshes.
- Auto quality: if the game runs under ~28 fps it drops a quality level and shows
  "Performance mode" — level 2 = high (shadows + 1.5x), 1 = medium (shadows, 1x),
  0 = low (no shadows, 0.75x). Phones start at level 1.


## 16:9 stage (v5)
The whole game (canvas, HUD, lobby, intro, login, pause screens) now always runs
inside a centered 16:9 frame. On a wide screen it fills the height and adds side
bars; on a tall phone screen it fills the width and adds black bars top/bottom.
The renderer and camera aspect follow the 16:9 box (`layoutStage()` on load and
on resize), so nothing is stretched.


## v6 — New City from the attached map + minimap arrow fix
- **Minimap arrow fixed:** the arrow now points the way the car is really facing
  (canvas rotate `Math.PI - yaw`); before it was 180 degrees off.
- **New City (from NewCity.fbx):** the attached map zip holds a Unity FBX city of
  104 MB / 3.09 million triangles / 12,092 meshes, which a browser game cannot
  load as-is. So the city was rebuilt from the FBX's real object layout: 7,452
  boxes (buildings, houses, walls, trees) taken from each object's world-space
  bounding box, scaled 0.33x and placed at the south-east of the map (x 370..820,
  z 328..783) with a link road from the ring highway. Drawn as one InstancedMesh
  (one draw call), with 666 collision boxes so the car cannot drive through
  buildings. The minimap shows a pre-rendered picture of the New City.
- World limit raised to 1000 and the sea shortened to z -300..300 to make room.

## Controls
- Accelerate: W / Arrow Up
- Brake / reverse: S / Arrow Down
- Steer: A D / Arrow Left, Right
- Handbrake (drift): Space
- Camera: C (Chase, Close, Hood, Top)
- Day / night: N
- Reset car: R
- Pause: P / Esc
- Sound on/off: M
- Exit / enter car: F
- Enter building: E
- Touch devices get on-screen buttons automatically.

## Gameplay
- Free roam a 7x7 block city: roads, footpaths, zebra crossings, towers, parks,
  parking lots, trees, street lamps and 26 AI traffic cars (left-hand traffic).
- Delivery jobs: drive to the yellow beam to pick up a parcel, then reach the
  green beam before the timer runs out to earn cash.
- Drift for style points; every 500 style points pays a bonus.


## Android app icon
The SATYA GAMES logo is the APK launcher icon. The icon files live in
`nagar-drive/android-res/` (mipmap-* folders with `ic_launcher.png`,
`ic_launcher_round.png`, `ic_launcher_foreground.png`, plus the adaptive-icon
XML for Android 8+). The APK workflow copies them into
`android/app/src/main/res/` right after `npx cap add android`, so every new APK
build gets the logo automatically. `nagar-drive/android-res/` is the only place
to change if you want a different icon later.

## Android APK
The `android/` wrapper is generated by Capacitor and built by GitHub Actions:
`Actions -> Build NAGAR DRIVE APK -> Run workflow`, then download the
`nagar-drive-debug-apk` artifact. The workflow also runs automatically on any
change inside `nagar-drive/`.
