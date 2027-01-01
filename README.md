# Hödük Simulator

A mobile-first 3D neighborhood life simulator for Android, built with **Godot 4.8**.

## Current prototype

- Third-person 3D character with walk/run movement and follow camera.
- Procedurally built neighborhood street with houses, sidewalks, trees, streetlights and parked cars.
- Five named neighborhood residents with proximity-based conversations.
- Touch joystick, swipe camera, sprint and talk controls.
- Android debug APK export through GitHub Actions.

## Controls

| Action | Android | Keyboard |
|---|---|---|
| Move | Left virtual joystick | Arrow keys |
| Rotate camera | Swipe on right side | Mouse look (planned) |
| Run | KOŞ button | Shift |
| Talk to nearby resident | KONUŞ button | E |
| Jump | — | Enter / Space action |

## Build an Android APK

1. Open the **Actions** tab.
2. Select **Build Android APK**.
3. Choose **Run workflow** (or push a commit to `main`).
4. When the workflow succeeds, open its run and download the `hoduk-simulator-android-apk` artifact.

The APK is currently a debug build for testing. A release signing setup will be added before public distribution.

## Development roadmap

- [x] Initial Godot project and Android export preset
- [x] First 3D neighborhood blockout
- [x] Third-person movement and mobile controls
- [x] NPC proximity and dialogue interaction
- [ ] Character animations and improved 3D models
- [ ] Jobs, missions and money progression
- [ ] Houses, garages and drivable vehicles
- [ ] Save/load and player profile
- [ ] Performance tuning and release APK

## Project structure

- `scenes/` — game scenes
- `scripts/` — player, NPC, world and mobile controls
- `.github/workflows/` — Android APK build automation
